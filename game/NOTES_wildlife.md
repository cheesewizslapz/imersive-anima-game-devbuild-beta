# Wildlife (8 km) notes - checked Oct 13, 2026 (wildlife2 pass)

The first wildlife helper never wrote notes. This is what a second helper found by reading the files and running a script. No Godot was available, so NOTHING here was run in the game.

## What is real (checked with scripts/by reading)
- All JSON parses: monsters.json (37 kinds), zones_8k.json, habitat_8k.json, ambient_budget.json.
- Every model path of every kind points to a file that exists (creatures, creatures_v3, creatures_v4). 0 missing.
- Every kind's rings are 1-4 and biome ids are in 0-18; every zone has a valid biome, ring 1-4, only kinds that exist, and each zone's ring/biome fits each kind it lists. 0 problems (run `python3 tools/coverage_8k.py`).
- habitat_8k.json biome codes are all <= 18 (grid code minus 10).
- Model sizes were measured from the .glb files (bounding boxes): health-bar heights (bar_y) are 0.5 m over the model top for all kinds. Bosses were 0.2 m and 1.6 m too low (inside the head); fixed: dragon 19.7, demon 20.1 (top 19.2 / 19.6 m).
- None of the 20 creatures_v4 models has animation clips; ambient_monster.gd has a made-up gait for that case (not seen running).

## Changes made this pass (data only; originals in C:\LocalStudio\GameEngine\_checkpoints_v41\wildlife2\)
- Checkpoints: zones_8k.json, monsters.json, ambient_budget.json, ambient_life.gd.
- The two bosses were in NO zone, so they could never spawn. Now each has its own zone with only that boss in it (slots 1, ring 4, radius 100):
  - world_boss_dragon: zone w8_boss_dragon at x -3380, z -760 (west plateau mistwood, biome 14, 3.5 km from the garage, 377 spawnable points).
  - world_boss_demon: zone w8_boss_demon at x 2700, z -3092 (NE foothill hill-crest, biome 7, beside the range cliffs, 4.1 km out, 366 spawnable points).
  - Each boss is in exactly one zone, one slot, respawn 3600 s, so at most one alive each. Neither is in a cliff-face (cliffs are marked steep, no spawns there); the nearest cliffs/hills are around them. Normal ring-4 zones sit 66-100 m from both boss zones, so the arena is not empty of other monsters.
- 7 gap-fill zones (w8_gap_<col>_<row>, 1 slot each) where a 500 m cell had < 2 kinds: (-3108,2412) SW lake corner, (2540,-2056), (2540,-1300), (3040,-3088), (3376,-2428) NE range, (3876,-3656) NE corner, (3992,700) east edge strip. Created by tools/wildlife/add_boss_and_gap_zones_8k.py.
- tools/coverage_8k.py (new, read-only) and tools/coverage_8k_cells.csv (its per-cell output).

## Coverage numbers (500 m cells, 17 x 17 = 289; the last row/column is only 192 m wide)
A kind counts for a cell when a zone lists it AND the zone has a real spawn point (dry, not steep, >= 130 m from the garage, inside 0.85 x radius) in that cell.
- Before: 7 cells with < 2 kinds (all 0): 5 in the NE mountain range (4-8% spawnable ground), 1 east edge strip (47% ground, no zone reached it), 1 SW lake corner.
- After: 0 cells with < 2 kinds. Kinds per cell: min 8, median 17, max 29. Every cell has at least one small and one large/very-large kind. Every kind appears somewhere. Zones per cell: min 1, median 6, max 26 (16 cells rely on a single zone, 29 on <= 2).
- Thinnest cells now: the 6 gap-fill ones (73-377 spawnable points, 1 slot). Their kind lists are long on paper, but 1 slot means one monster at a time and it needs the player within 300 m.
- Rarest kinds by cells: clatter_crab 21, sunbake_spider 22, shardfang 45, twintail_biter 45, crystalhorn_charger 46 (their biome/ring lists are narrow, that is by design).
- "Kinds listed" is not "will be seen": time of day is not used for monsters; tier caps (small 10, medium 10, large 6, very large 3, total 22) and the 300 m spawn radius limit what is alive at once.
- Remaining cells with little to nothing: cell x -3596..-3097, z 2404..2903 (SW basin lake) has only the one small corner zone (8 kinds, 202 points); most of the NE range cells have only a patch of walkable rock (73-122 points per gap zone). Peaks/snow/cliffs are steep and stay empty on purpose.

## Review of ambient_life.gd / habitat_map.gd / ambient_critter.gd (read, not run)
Looks right:
- One spawn per call: _process runs one spawn job per frame in turn (pack, school, monster, npc), each returns after its first spawn, so a monster spawn is at most every 4th frame. Caps (max_monsters 22, tier_caps, max_animated 48) are checked before each spawn; the camera-frustum check is used under 95 m.
- yaw: ambient_monster sets model.rotation.y = yaw_deg (0 for every kind); heading uses atan2(dir.x, dir.z) = model faces +Z. By bounding boxes no hound/boar/stag/bear/serpent lies sideways (long axis is Z). Which end is the head is NOT checked: look at them in game.
- bar_y: child of the monster (not scaled), read per model path; fine now.
- habitat_map: hub grid first, then 8 km grid; zones appended and indexed in 400 m buckets; patch merges kinds/ring/slots into the hub zones.
Problems / risks found:
1. creatures_v4 models are NOT imported (20 .glb, none has a .glb.import; 463 of 483 glb in assets do). ResourceLoader.exists() in U.first_model() is then very likely false, so every kind whose only model is a v4 file (most of the 37, including both bosses) will not spawn, and load() would fail, until Godot imports them. Opening the project in the editor does this; or PC window: `godot --headless --path C:\LocalStudio\GameEngine\immersive-anima-v4.1 --import` (adjust the godot.exe path). NOT done by me (it writes .import files and .godot/imported).
2. ambient_critter.gd is dead code. Nothing creates it (ambient_pack.gd does not wrap members; there is no pack.revive), so ambient creatures are NOT combat targets, despite the comments in ambient_life.gd line 15 and ambient_critter.gd. Also its _revive() would reset the model scale to 1 (wrong for scaled models). Wire it before trusting it.
3. max_alive (bosses) is not read anywhere in the scripts. Today "one boss" holds only because each boss kind sits in one zone with one slot. Safe small fix (not applied, no way to test GDScript here): in _pick_monster_kind, skip a kind when `int(c.get("max_alive", 0)) > 0` and the number of living monsters with that kind is >= max_alive.
4. A boss that is freed (player walks > 390 m away) comes back with full health at a new random spot when the player returns; killing it starts the 3600 s rest only if it dies. Fine for now, probably wanted: tell the game designer.
5. The invisible corpse of a dead monster stays as a processing node until its respawn time (boss: one hour). Small cost, one node.
6. U.first_model() (ResourceLoader.exists per model of every candidate kind) runs for every candidate kind on each of the 6 tries per spawn call, up to ~170 lookups; cheap but could be cached. Dragon/demon (about 20 m tall, 35-56 m wide) pop in with a 1.2 s grow from 95 m out; they will look odd; needs eyes.
7. tools/wildlife/build_wildlife_data.py does not contain the bosses or the new zones. Re-running it rewrites monsters.json and zones_8k.json and DROPS them; re-add the boss entries to its KINDS table or re-run add_boss_and_gap_zones_8k.py afterwards (that script restores zones and bar_y, but not the boss kinds in monsters.json; the pre-boss copy is _checkpoints_v41\monsters_before_bosses.json, the with-boss copy is in wildlife2).

## Not tested in game
Spawning at all, the model import (item 1), boss fights (hp 12000, reach 16 m, leash about 112 m from the spawn spot while it notices at 60 m / loses at 120 m), model facing, the procedural gait of clip-less models, frame time with 22 monsters, and whether Terrain3D has height data out to the 8 km edge (ground_y falls back to 0 when it does not).
