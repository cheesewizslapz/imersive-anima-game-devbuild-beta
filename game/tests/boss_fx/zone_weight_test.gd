extends Node
## Checks the per-zone kind_weights picker in ambient_life.gd (Oct 13, 2026): home kinds at full weight, away kinds at 0.15.

func _ready() -> void:
	var al: Node3D = load("res://scripts/ambient/ambient_life.gd").new()
	al.set("monster_cfg", JSON.parse_string(FileAccess.get_file_as_string("res://data/life/monsters.json")).get("kinds", {}))
	var zones: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/life/zones_8k.json")).get("zones", [])
	var z: Dictionary = {}
	for q: Dictionary in zones:
		if q.has("kind_weights") and q.get("biome") == 7 and q.get("ring") == 4:
			z = q
			break
	var counts := {}
	for i in 2000:
		var k: String = al.call("_pick_monster_kind", z.get("kinds", []), z.get("kind_weights", {}))
		counts[k] = int(counts.get(k, 0)) + 1
	var hb := 0
	for k: String in counts:
		if k != "" and bool((al.get("monster_cfg")[k] as Dictionary).get("head_beast", false)):
			hb += int(counts[k])
	var f := FileAccess.open("res://tests/boss_fx/zone_weight_result.txt", FileAccess.WRITE)
	f.store_line("zone %s biome %s head-beast share %.1f%%" % [z.get("id"), z.get("biome"), 100.0 * hb / 2000.0])
	f.store_line("razor_raptor (home) %d  mask_wisp (away) %d" % [counts.get("razor_raptor", 0), counts.get("mask_wisp", 0)])
	f.store_line("no-weights call ok: %s" % str(al.call("_pick_monster_kind", z.get("kinds", [])) != ""))
	f.store_line(JSON.stringify(counts))
	f.close()
	print("ZW zone ", z.get("id"), " biome ", z.get("biome"), " head-beast share ", snappedf(100.0 * hb / 2000.0, 0.1), "%")
	print("ZW razor_raptor (home here) ", counts.get("razor_raptor", 0), "  mask_wisp (away) ", counts.get("mask_wisp", 0))
	print("ZW old-only call works: ", al.call("_pick_monster_kind", z.get("kinds", [])) != "")
	al.free()
	get_tree().quit()
