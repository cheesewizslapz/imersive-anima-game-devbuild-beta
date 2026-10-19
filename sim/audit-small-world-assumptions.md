# Audit: leftover small-world assumptions

STATUS Oct 14 (later): distances, wiring to world_big, viewer and exporter FIXED (see plan section 11). Still open: cell size, ECO food dial and multipliers, N as an input, climate and regrowth sourcing.


Date 2026-10-14. Asked by Tyler (voice). Method: searched sim.py, world.py, world_big.py, knowledge.py, export.py, viewer_template.html, run.py and the plan for map-size, distance and tuning numbers, then timed the grid cost. Flagged only; nothing changed.

## Biggest finding: the size target is not what the world generator makes
- world_big.py makes 512 x 512 cells of 64 m = 32.8 km a side (1,075 km2). Target is about 220 km a side (48,000 km2). At the same 64 m cells that is 3,437 x 3,437 = 11.8 million cells, 45 times more.
- Measured: daily plant/animal regrowth costs 2.6 ms now, so about 0.12 s per day at target size = 0.7 min per simulated year = about 3.5 hours for 300 years from that one step alone, before any people. Land generation (3.5 s now) will be at least 160 s and probably much worse (the pour-fill step is not linear). Memory is 47 MB per layer; 15 layers is about 700 MB. All workable on a PC, but cell size is the lock-in choice. Options: keep 64 m (most detail, slowest), 128 m (4x cheaper), 256 m (16x cheaper, bands still cover many cells). Recommendation for Tyler to decide: simulate fully only near bands (level of detail) and use coarser cells far away. Cost now: a design choice. Cost later: a rewrite.

## Distances hard-coded for the old 8 km world (sim.py)
| Where | Value | Real size | Problem at 220 km |
|---|---|---|---|
| band placement spacing (line 203) | 19 cells | 1.2 km | Bands would start 1 km apart; real bands need hundreds of km2 each (about 15 to 20 km apart) |
| gathering radius (line 23) | 23 cells | 1.5 km | Fine as a daily walk, but a real catchment is much bigger; the band will starve on a ring that small |
| scout range (lines 571-572) | +/-60 cells | 3.8 km | Scouts never reach another band or new country |
| move-site search (lines 1162-1164) | +/-40 cells | 2.6 km | Bands can only relocate within sight of where they are |
| meeting distance (line 1277) | 48 cells | 3 km | Bands this far apart meet; at real spacing they never would, so contact, barter and language would all be zero |
| travel cost per km (line 1182) | 0.05 per km | | Written for 1 to 3 km hops; long moves of 15+ km get cut off almost at once |
| haul cover (line 657) | 14 / 8 with distance 1200 m | | Water-carry limits tied to a small camp ring |
| water bands (lines 240, 875) | 500 m, 1,500 m, 2,000 m | | Fine physically, check against the new rivers |
These should come from walking physics (people walk about 4 to 5 km/h; a day range is a few tens of km), not from the old grid. Mark each ESTIMATE with the arithmetic.

## Tuning left over from the 67 km2 map
- sim.py still imports the OLD world.py (the v8 terrain, 8.2 km square, reads a cloud file path). It does not use world_big.py at all. Anything seen in the sim runs so far, including the collapse to 19 people, comes from that tiny map.
- world_big.py ECO = 0.17 is a single scale number chosen to make food look right. It is a dial and is to be removed (already in the plan, S2). The zone multipliers plantz, gamez, woodz and soil are also hand-picked.
- Fixed constants in world.py tuned on the old map: season amplitude 19 C, 3 C base temperature, volcano position and heat, swamp level. world_big has its own set. Neither is checked against the starting-era climate (colder, drier at the ice-age end).
- Regrowth rates in both files (0.035 / 0.045 / 0.02 per day, game 0.006, wood 0.0008) were tuned to the old density problem, not sourced.

## Tools and pictures
- viewer_template.html: map size 8192 m is typed in four places (fit, draw, zoom). It will draw nothing sensible for 220 km. export.py makes a 1,024 px picture of a 8 km world.
- run.py prints bands by name only and assumes a handful of bands. At dozens of bands over 220 km it needs per-region summaries.
- Names: the unique-name fix is still open (affects any larger population).

## Bugs of the same kind in the plan itself
- Plan section 4 says "New 1,075 km2 world built" and section 6 now says about 48,000 km2: S2 must say clearly that the 1,075 km2 map is a throwaway prototype and not the starting point.
- S10 says ten bands in five biomes; with the locked rule of 30 to 40 people each and real territory, that fits in 48,000 km2 only if bands are 15+ km apart. Confirm after the land is rebuilt.
- S4's density yardstick (0.01 to 0.09 per km2) is for checking after the run, not for sizing the world. Keep it that way.
- The sim has no "people per km2 over the whole map" print; add one as a yardstick report.

## Do not draw conclusions from
The 5-year and 3-year test runs (collapse to about 19 people) and any timing taken from them. They ran on the old tiny map.
