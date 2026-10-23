extends Node
## Real-world roam check (world-build, Oct 14 2026): loads the real hub, puts the player 110 m from each boss home,
## waits for the boss, ends its home wander, then logs where it walks for 30 s (and its clip). Also logs one ordinary
## monster's movement smoothness near the player. Prints ROAM lines and quits.
const Hab := preload("res://scripts/ambient/habitat_map.gd")

func _ready() -> void:
	_run()

func _find_boss(life: Node3D, zid: String) -> Node3D:
	for k: Variant in (life.get("monsters") as Dictionary).keys():
		if str(k).begins_with(zid):
			return (life.get("monsters") as Dictionary)[k]
	return null

func _run() -> void:
	await get_tree().process_frame
	var hub: Node3D = (load("res://scenes/hub/hub_main.tscn") as PackedScene).instantiate()
	hub.set_meta(&"flora_density", 0.1)
	add_child(hub)
	for _i in 90:
		await get_tree().physics_frame
	var life := hub.get_node_or_null(^"AmbientLife") as Node3D
	var hab: RefCounted = life.get("hab")
	var player: Node3D = hub.get_node("Player")
	var lw := hub.get_node_or_null(^"Terrain/LayoutWorld")
	for _i in 120:
		await get_tree().process_frame
	if lw:
		print("ROAM layout props=", lw.get("placed_props"), " blocks=", lw.get("placed_blocks"), " missing=", (lw.get("missing_models") as Array).size())
	for zid: String in ["w8_boss_dragon", "w8_boss_demon"]:
		var z: Dictionary = hab.call("find_zone", zid)
		var zc := Hab.v3(z["centre"])
		var spot := zc + Vector3(110.0, 0.0, 0.0)
		var y: float = hab.call("ground_y", spot.x, spot.z)
		life.set("use_focus", true)
		life.set("focus", Vector3(spot.x, y, spot.z))
		var boss: Node3D = null
		for f in 900:
			await get_tree().process_frame
			player.global_position = Vector3(spot.x, y + 1.0, spot.z)
			if f % 20 == 0:
				boss = _find_boss(life, zid)
				if boss:
					break
		if boss == null:
			print("ROAM NO BOSS for ", zid)
			continue
		var bc: Dictionary = boss.get("cfg")
		print("ROAM DBG kind=", boss.get("kind"), " name=", boss.name, " cfgkeys=", bc.keys().size(), " is_boss=", boss.get("is_boss"), " cfg world_boss=", bc.get("world_boss"), " walk_steep=", bc.get("walk_steep"), " roam=", bc.get("roam"), " script=", boss.get_script().resource_path, " has_load_roam=", boss.has_method("_load_roam"))
		boss.set("_home_t", 0.0)
		var route: Array = boss.get("_route")
		print("ROAM ", zid, " spawned at ", boss.global_position, " route ", route.size(), " first ", route[0] if route.size() > 0 else "-", " walk_steep ", boss.get("_walk_steep"))
		var p0 := boss.global_position
		for t in (15 if zid == "w8_boss_demon" else 3):
			for _j in 120:
				await get_tree().process_frame
				player.global_position = Vector3(spot.x, y + 1.0, spot.z)
			var ap: AnimationPlayer = boss.get("ap")
			print("ROAM ", zid, " t=", (t + 1) * 2, "s pos ", boss.global_position.snapped(Vector3(0.1, 0.1, 0.1)), " moved ", snappedf(boss.global_position.distance_to(p0), 0.1), " state ", boss.get("state"), " leg ", boss.get("_route_i"), " clip ", str(ap.current_animation) if ap else "none", " playing ", ap.is_playing() if ap else false)
	get_tree().quit()
