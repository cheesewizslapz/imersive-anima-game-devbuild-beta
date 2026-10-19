# Declutter around the garage (Oct 13, 2026)

Only plants were removed. Nothing moved, nothing added, map layout identical.

## Numbers (game chunk files, plants per ring from the garage)
| ring | before | after | per 100 m2 before -> after |
|---|---|---|---|
| 0-30 m | 1146 | 607 | 40.5 -> 21.5 |
| 30-60 m | 1332 | 595 | 15.7 -> 7.0 |
| 60-120 m | 2895 | 1980 | 8.5 -> 5.8 |
| 120-250 m | 11723 | 11681 | 7.76 -> 7.73 |
| 250-500 m | 24811 | 24811 | unchanged |
Within 30 m: giant ferns 51->5, shrubs 44->13, shroom clusters 11->2, boulders/rocks 46->12, grass 608->327, moss 239->143.
Run `python3 tools/flora_density.py` for the full per-kind table (add `--dir <backup>/data/flora` for the before).

## Rules (tools/flora_declutter.py, top of the file)
Distance = nearer of garage or clearing centre + 12 m. Keep share per kind up to 30 m, smooth ramp to 100% at 140 m.
Seeded hash, same result every run. Big/solid kinds always removed within 3 m of the stone path, 3.5 m of trails,
3 m round the garage + door apron, the gazebo, creature homes. 4 m minimum spacing between solid things near the garage.
Kept always: path stones, trail-mouth root arches, the tree spots on the garage mound. Flowers/moss near paths kept (80%+).

## Files changed
data/flora_near.json, flora_jungle.json, flora_polish.json (source lists) and 67 of 87 data/flora/*.json (game chunk rows).
New: tools/flora_density.py, tools/flora_declutter.py. Format unchanged.

## Roll back
Backups of all of them (including the 20 unchanged) are in C:\LocalStudio\GameEngine\_checkpoints_v41\declutter\data\ .
Copy that `data` folder's files back over v4.1\data (flora\*.json and the three flora_*.json).

## Not tested
Godot could not run the headless tests from this shell (only the editor MCP exists; a full game run was not done to avoid
freezing the PC). Checked statically: all files parse, row shape [x,y,z,turn,scale], same chunk keys, no new chunks,
only fewer rows; FloraChunk and ambient_flora read the same format. Suggested: tests/run_all.sh, then walk the garage.

## Other clutter seen (not changed)
* GrassPatch around the clearing (radius 36 m, up to 9000 clumps, set in the hub scene) is not in the data files.
* 7 mound tree spots (palms, lantern trees) stay inside the garage box on purpose (deliberate layout).
* 4 giant mushrooms remain within 30 m, all deliberate mound tree spots behind the garage.
* hub_layout.json props are all inside the building; nothing outside. Flyer/creature groups in life_layout were left alone.
* Extra flora layer (flora_v3.json) has nothing within 250 m.
