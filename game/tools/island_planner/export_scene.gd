extends SceneTree
## Read-only snapshot of the active map for Tyler's island placement editor.
const OUT := "res://tools/island_planner/scene.json"
const GRID := 193
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	if not OS.get_user_data_dir().contains("codex-tree-check"):
		push_error("Planner export requires isolated APPDATA")
		quit(1)
		return
	root.get_node("SaveManager").set("autosave_enabled", false)
	root.get_node("SaveMirror").set("folder_override", "C:/LocalStudio/GameEngine/_terrain_work/codex-tree-check/mirror-test/")
	root.get_node("SettingsRegistry").call("set_value", "save_mirror", false)
	var hub: Node3D = load("res://scenes/hub/hub_main.tscn").instantiate()
	root.add_child(hub)
	current_scene = hub
	for i in 400: await physics_frame
	var terrain: Object
	var tree: Node3D
	for n in hub.find_children("*", "Terrain3D", true, false): terrain = n.get("data")
	for n in hub.find_children("world_tree*", "Node3D", true, false):
		if n.get_script() == load("res://scripts/world/world_tree_v4_prop.gd"): tree = n
	if terrain == null or tree == null:
		push_error("Active terrain or World Tree missing")
		quit(1)
		return
	var heights := []
	var missing := 0
	for row in GRID:
		for col in GRID:
			var p := Vector3(-4096.0 + col * 8192.0 / (GRID - 1), 0, -4096.0 + row * 8192.0 / (GRID - 1))
			var height := float(terrain.call("get_height", p))
			if is_finite(height): heights.append(snappedf(height, 0.1))
			else:
				heights.append(null)
				missing += 1
	var flora: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/world_tree_v4/island_flora_instances_lod1.json"))
	var collision: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/world_tree_v4/island_collision_lod1.json"))
	var islands := []
	var parent := tree.get_node("Islands") as Node3D
	var heads := {"ISLAND_28": "West tarn", "ISLAND_29": "Central tarn", "ISLAND_30": "East snowmelt"}
	for id: Variant in flora:
		var origin: Array = flora[id].origin
		var center := parent.to_global(Vector3(origin[0], origin[2], -origin[1]))
		var boulders := []
		for rock: Variant in collision[id]:
			var offset: Array = rock.center
			var p := parent.to_global(Vector3(origin[0] + offset[0], origin[2] + offset[2], -origin[1] - offset[1]))
			boulders.append({"dx": snappedf(p.x - center.x, 0.1), "dz": snappedf(p.z - center.z, 0.1), "radius": rock.radius})
		islands.append({"id": id, "x": snappedf(center.x, 0.1), "y": snappedf(center.y, 0.1), "z": snappedf(center.z, 0.1), "boulders": boulders, "headwater": heads.get(id, "")})
	var water: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/world8k/water_sources.json"))
	var features: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/world8k/features_8k.json"))
	var snapshot := {"version": 1, "coordinate_system": "Godot world metres: X east, Z south, Y up", "generated_at": Time.get_datetime_string_from_system(),
		"grid": {"size": GRID, "min": -4096, "max": 4096, "heights": heights, "missing": missing},
		"tree": {"x": tree.global_position.x, "y": tree.global_position.y, "z": tree.global_position.z, "yaw_degrees": rad_to_deg(tree.rotation.y)},
		"islands": islands, "water_sources": water.get("sources", []),
		"rivers": [features.get("river_centreline", []), features.get("stream_north", [])]}
	var file := FileAccess.open(OUT, FileAccess.WRITE)
	file.store_string(JSON.stringify(snapshot))
	file.close()
	print("PLANNER exported ", islands.size(), " islands; ", GRID * GRID, " terrain heights; missing=", missing)
	hub.queue_free()
	for i in 3: await process_frame
	quit()
