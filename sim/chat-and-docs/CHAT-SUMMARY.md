# Chat summary (Oct 14-16, 2026): Living World sim

## Decisions Tyler made
- Era/world: end of last ice age (~12,000 years ago), anatomically modern humans; one realistic region built as a generated world 220 km across (WorldSpec seed, size_m=220000, cell_m=128, N=1719), 30-40 people per band, spread out. Long runs on his PC.
- Next build after test v1: moving herds, Route A (big game first).
- Seed picks the start day of year. Viewer background is a clean map; viewer draws one key/scale.
- Mountain-front step marks moved to later. Keep founding-mother (16-44 yrs older) and woodland_shrub-borrows-savanna as ASSUMPTIONS.
- Loners = local population per home range. Predators = sourced predation until wolves are built.
- Mixed regions per world (1 + Poisson(1.49) regions, max 4). Snowline from each mountain's own climate.
- Archive old Project docs to PC (done: 103 docs).
- Hunting fix FIRST, then curvy mountains.
- Model usage: Opus 5.5 only, 2 agents at a time during the overnight build.

## What got built (all checked; 129 tests pass)
Land v2 generator: terrain (Nye/Vialov ice, kettles via Thomas process, rift/basin-and-range with segmented faults + linked-fault minima, Voronoi mixed regions), hydro (lake crossings, dry-season flow, perennial flag, dashed seasonal streams), climate, geology, ecology (TWI, solar slope, treeline), snowline via Ohmura rule (fixed seed 9: 45% ice -> 0.2%), renderer with clean map + legend sidecar.
People sim on Land v2: land_adapter.py, body-fat store, no teleports, water walking/kin carrying, firewood vs cold, seed-picked start day. Herds: herds.py (structure-of-arrays), herders as herds, loners as home-range populations, fear/vigilance, sourced predation (moose calf 0.62 Larsen 1987), caribou year-1 crash fixed, hunting real herds (but too weak, see next step). Viewer: phone layout, herd toggle, land key.

## Results (nothing tuned)
5-year runs 220 km: seed 1: 296->343; seed 5: 280->311; seed 9 (48N, midwinter start) after regions: 304->323, 9 bands, one band lost in year 1.

## Bugs found and fixed (lessons)
Snowline fixed-1000mm assumption made seed 9 uninhabitable; straight rift gutters were zero-throw V-notches at range junctions; tests hard-coded seeds; herd feeding from one cell crashed caribou; moose overshoot; phone layout squashed; PC unzip needs python zipfile because deletes are blocked.

## Helpers
Many helper agents (Opus/Sonnet/Fable) ran research, builds, reviews; their final reports are in helper-reports/ (INDEX.md). Helper claims were re-verified by the coordinator several times; treat helper summaries as leads.

## Still open
See START-HERE-for-ChatGPT.md next-step list. Also: Observatory logging (Tyler asked Claude to log work to the "Immersive Anima Observatory" artifact) was NOT done; do it when Claude returns.
