# Living World build notes — October 16, 2026

Work was authorized in this chat after the Claude handoff arrived. This build implements the hunting repair and the first curved-terrain layer in `C:\LocalStudio\LivingWorldSim-herds-wip`. The complete Claude transcript and some Project research documents are still missing; the supplied handoff is not a verbatim replacement for them.

## What changed

**Hunting:** decisions and catches now use a shared local-biomass search/handling response. Scarce prey produces low expected returns; handling limits expected returns at high density. Small and large game share that budget. Whole catches are drawn from a dedicated random stream, capped by availability, and food is credited only after removing the corresponding stock. Each hunter reads current stocks, so successive hunters cannot collect the same carcass. Herd catches retain the actual herd death, fear, species kill, and hide bookkeeping. Remembered herds can motivate a fruitless search but cannot provide meat.

Small-game cells still hold fractional energy stocks. Catches represent whole local mean animals; equal-sized units are pooled across the catchment so low density does not make every cell permanently unhuntable. This is an interim bridge to the planned individual/flock model, not that model itself. The old forage yield of 3.4 person-days per worker-day is unchanged and now explicitly marked ASSUMPTION. Annual logs now include hunting workdays, herd kills, representative small-game catches, and recovered food.

**Terrain:** ordered curved fault traces with variable spacing and fanning now bend the complete fault blocks and basin floors before erosion and drainage. Fold-belt texture also follows a smooth curved field. Province transitions vary smoothly in breadth. Curves have their own seed stream; existing fault throw and relay draws retain their stream order. Crossing traces or uncovered terrain cells fail explicitly. The new terrain exposed an existing glacier hole-filling limitation: the fill now converges monotonically instead of stopping after eight passes.

The 35-degree bend limit, local bend amplitude, transition width, and curve sampling are labelled procedural assumptions. An initial 15-degree preview was replaced by the final 35-degree geometry to implement the requested visible curvature; neither is presented as a measured universal angle. No parameter was adjusted to achieve a population or kill-count target.

## Research corrections and limits

[Hill et al. (1987), Table 1](https://content.csbs.utah.edu/~hawkes/Hill_al87ForagingAcheOFT.pdf) reports men's forest **foraging**, including gathered foods: 1,339 kcal/hour before processing and 1,253 including processing. It is not a universal meat-only or spear-hunting rate. This build uses the latter as an explicitly provisional hunting proxy. Seven hours per day and the 5,323 kcal/hour handling ceiling are also ASSUMPTIONS; the ceiling retains the handoff's peccary stand-in rather than claiming a directly verified species-wide measurement.

The handoff's PDF URL labelled “2003” actually contained the 1997 paper. The reference biomass now uses the actual [Hill, McMillan & Farina (2003) paper](https://doi.org/10.1046/j.1523-1739.2003.01135.x), Tables 1 and 3: sum each taxon's estimated stock / 600 km² × harvested kg / harvested individuals. The ledger preserves the ten input rows. This arithmetic gives **791.876856 kg/km²**. The stocks already incorporate group sizes; they must not be treated as group densities and multiplied again. Using harvested mean mass for living mass, combining dates, and transferring the result between diets, ecosystems, and weapons remain limitations.

The response is `kcal/hour = 1 / (search time per kcal + handling time per kcal)`, with search time inversely proportional to local density. This is an assumed response shape anchored algebraically to the proxy, not a fitted population model. Skill, weapons, and approach/fear factors remain model assumptions. Whole carcasses can exceed one day's expected return: explicit party size, multi-day handling, and carrying capacity still need the planned hourly budget. Successful kills affect herd vigilance; this repair does not add a separate failed-stalk alarm process.

Curve diagnostics report **underlying fault-trace sinuosity before erosion**. They do not measure eroded mountain-front sinuosity or validate a Bull–McFadden class. The requested mountain-front analysis and seed 5 step-mark cleanup remain open. Structural range alignment is still visible; this is a terrain-generation change, not final cinematic approval.

## Verification

The complete current-source suite passed **142 tests**, with **1 skipped** and two warnings. The skipped test is the opt-in full-size timing-budget check (`LAND_FULL=1`). Separate 220 km runs exercise full-size generation and simulation. Warnings concern a scikit-image/NumPy deprecation and an existing all-NaN slice in a terrain calculation; neither produced a test failure.

New tests cover vanishing/saturating hunting returns, density and effort scaling, invalid inputs, food/stock conservation, scarce pooled prey, independent deterministic catch streams, and a statistical check of the shared big/small hunting budget. Terrain checks cover finite and ordered geometry, varying spacing, bending/fanning, and seed repeatability. Existing simulation, herd, hydrology, geology, ecology, climate, and render tests also passed.

Test evidence: [JUnit results](out/build-2026-10-16/test-results.xml). Final-run evidence: [validation record](out/build-2026-10-16/validation.json), including Python/library versions and source SHA-256 hashes. The validation script checks nonnegative herd populations, complete animal accounting, and aligned exported frame offsets. Generated terrain images were inspected; interactive viewer playback has not been manually browser-tested in this build.

### Matched hunting comparison

Fresh baseline and hunting-only runs used seed 9, five years, the same original terrain, 304 initial people, and identical initial herd stock. They were run from frozen copies of the original and hunting-only source, not from older historical output files.

| Version | Population at end of years 1–5 | Herd animals killed in five years |
|---|---|---:|
| Backed-up original | 321, 334, 339, 355, 357 | 94 |
| Hunting repair, original terrain | 321, 323, 323, 328, 333 | 994 |

This demonstrates that the mechanical bottleneck changed. It does not establish realistic hunting rates or favor either population outcome. Files are in `out/build-2026-10-16/baseline/` and `hunting-only/`; frozen runnable sources are in `baseline-source/` and `hunting-source/`.

### Final terrain and hunting runs

<!-- RUN_RESULTS_START -->
| Seed | Population at end of years 1–5 | Herd kills, five years | Runtime including export | Animal balance |
|---|---|---:|---:|---|
| 9 | 281, 281, 287, 297, 299 | 1,351 | 103.4 s | passed |
| 5 | 282, 288, 296, 303, 299 | 74,278 | 139.7 s | passed |
| 1 | 302, 313, 317, 330, 333 | 586,192 | 193.5 s | passed |
<!-- RUN_RESULTS_END -->

These runs change terrain as well as hunting, so their populations are not a controlled hunting-only comparison. Large differences between climates require ecological investigation, not retuning to a preferred outcome.

**Open realism issue:** seed 1 starts with 5,318,516 animals in the existing dry/wet forest proxy populations. Hunters kill 586,192 over five years and recover about 3.91 million person-days of meat, far beyond the population's consumption over that interval. Stock accounting passes, but that does not justify these prey densities, sustained hunting decisions, or returns. Audit the inherited tropical stock/species proxies, food-demand decisions, and transferred handling costs before treating the tropical ecology as validated. No population or kill-count target was imposed to hide this result.

- [Seed 9 viewer](out/build-2026-10-16/verified/run_9_220000.html) · [terrain](out/build-2026-10-16/seed9-after.jpg)
- [Seed 5 viewer](out/build-2026-10-16/verified/run_5_220000.html) · [terrain](out/build-2026-10-16/seed5-after.jpg)
- [Seed 1 viewer](out/build-2026-10-16/verified/run_1_220000.html) · [terrain](out/build-2026-10-16/seed1-after.jpg)
- [Seed 9 original terrain](out/build-2026-10-16/seed9-before.jpg)

Use `verified/` for this build. Folders named `final/` and `terrain-15deg-preview/` contain earlier intermediate geometry, despite the former's name.

## Files, recovery, and next work

Implementation: `hunting.py`, `sim.py`, `sim_ledger.py`, `land_adapter.py`, `run_sim.py`, `land/terrain.py`, and `land/ledger_terrain.py`. New regression tests: `tests/test_hunting.py` and `land/tests/test_fault_curves.py`. [README-run.md](README-run.md) now describes the actual WIP instead of the older pre-herd build.

Before editing, 110 source/design files were saved in [source.zip](backups/pre-codex-2026-10-16/source.zip), with [original hashes](backups/pre-codex-2026-10-16/sha256.json). Review the [implementation diff](out/build-2026-10-16/implementation.diff). This directory is not a Git repository. The separate stable folder, master build plan, and historical handoff documents were not edited.

Next in the handoff order: clearer cold-biome colours, smaller phone herd dots, species-specific predation, young dispersal, and snow depth. Before treating hunting as empirically established, review the transferred rates against appropriate species/technology evidence and implement explicit time/carry costs. The terrain still needs eroded-front diagnostics and visual refinement. Later items include small-game groups, wolves, daily weather, gatherings, dogs, 440 km worlds, and the remaining legacy-number audit. The map-maker remains planned only. Observatory logging was assigned to Claude in the supplied handoff and is not implemented here.
