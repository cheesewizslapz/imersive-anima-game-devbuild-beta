# Living World sim: herds + regions work-in-progress (Oct 15)

## Where things live
- STABLE (pre-herds, playable): C:\LocalStudio\LivingWorldSim.
- WORK IN PROGRESS (not yet accepted by Tyler as the main version): C:\LocalStudio\LivingWorldSim-herds-wip (full code, tests, logs, viewers, backups\pre-herds-2026-10-15). Patches applied in order: herds-wip-2.zip, herds-wip-3.zip (terrain.py md5 811a5057..., matches cloud). No code changed after herds-wip-3.
- Project archive: C:\LocalStudio\ProjectArchive, index archive/2026-10-15-archive-index.md. Decisions: decisions/2026-10-15-sim-test-v1-followup-decisions.md.

## Done today (checked by coordinator; 129 tests pass at 15:40)
- Start day from seed; clean viewer map + land key; phone layout; 2048 px map.
- Snowline from each place's own climate (Ohmura).
- Herds (route A): herds.py; loners as home-range populations; sourced predation; caribou crash fixed; moose calf predation 0.62 from Larsen 1987 (moose ~4%/yr growth on seed 9).
- MIXED REGIONS: terrain rolls 1 + Poisson(1.49) regions (max 4) per world as a warped Voronoi patchwork. Mean 2.49 = ESTIMATE from USGS 937 world geologic provinces (Klett et al. 1997) + Miles' formula. Seed 9 now: forested plain + big river system, lake country, rift ranges NE and SE.
- Terrain tests that hard-coded a rift or ice seed now look one up.

## Seed 9 full size after regions (5 years)
- One band lost in year 1 (21 cold, 14 hunger; start day 23 = midwinter). People 304 -> 323, 9 bands. Herds at start: moose 35,373, woodland caribou 2,643, bison 2,486, mule deer 302, caribou 227, pronghorn 108.

## HUNTING FIX: findings so far (in progress when weekly usage ran out, Oct 15 ~15:50)
- Source read: Hill, Kaplan, Hawkes & Hurtado 1987 "Foraging decisions among Ache hunter-gatherers" (https://content.csbs.utah.edu/~hawkes/Hill_al87ForagingAcheOFT.pdf). Table 1: overall foraging return men 1,339 cal/hr, women 1,221 cal/hr (before processing). Men hunt about 7 h/day. Table 2 post-encounter returns (cal/hr): white-lipped peccary 5,323, collared peccary 6,120, deer (Mazama) 15,398, paca 4,705, armadillo 13,782 surface / 2,662 dug, coati 7,547, capuchin 1,370; honey 8,666-22,411; fruits 2,500-10,000; palm starch ~2,200-3,200. NOTE: Ache used bows (not spears).
- Diagnosis: Ache hunter-day = 1,339 x 7 = about 9,400 kcal = 3.8 person-days. Old small-game rule pays ~5 person-days (only ~30% high, not absurd). The BIG-GAME route pays only ~540 kcal/hunter-day (kill rate 0.0335 ASSUMPTION x small tropical animals), about 17x below the Ache. That is why people never hunt herds.
- Planned fix (not started in code): one hunting rule for big and small game. Expected kcal per hunter-day = Ache overall rate (1,339 kcal/h x 7 h, SOURCED) x local game biomass / Ache-area game biomass (search-limited returns scale with density), then kills drawn per item in proportion to the kcal each herd/stock offers (Poisson); kills remove real animals. Needs one more number: game biomass (kg/km2) in the Ache hunting area (Mbaracayu, Paraguay). Candidate source: Hill et al. 2003 Conservation Biology, "Hunting-related changes in game encounter rates" (https://biodiversity.tamu.edu/files/2013/05/Hill-et-al-2003HuntingAcheParaguayConBio.pdf), not yet read. Alternative: full prey-choice (Holling/Charnov) model needs detection width and search speed (unsourced), so the density-scaled anchor is preferred. Bow vs spear difference stays ASSUMPTION (flag it).
- Forage rule 3.4 person-days/day (~8,300 kcal) is also untagged; Ache women 1,221 cal/hr gives a check.

## Open (next, in order)
1. Finish the hunting fix above (Tyler said: hunting fix first, then mountains).
2. Mountains not straight (Tyler asked Oct 15): faults curve and fan, range direction and spacing vary, fronts eroded to measured mountain-front sinuosity (Bull & McFadden 1977: active ~1.0-1.6, inactive ~3+); softer region borders. Tyler: do AFTER hunting.
3. Biome colours too similar in cold worlds; herd dots too dense on phone.
4. Other species borrow moose adult predation; young dispersal; snow depth.
5. Tyler to decide whether the WIP replaces the stable version.
6. Later: map size 440 km, route B (hares, flocks), route C (wolves), map-maker app.
