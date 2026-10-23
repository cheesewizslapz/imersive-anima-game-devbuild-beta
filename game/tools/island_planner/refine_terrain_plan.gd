extends SceneTree
const PLAN := "C:/LocalStudio/Assets/original/props/world_tree_v4/pass18/placement_plan.json"
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	if not OS.get_user_data_dir().contains("codex-tree-check"):
		push_error("Use isolated APPDATA")
		quit(1)
		return
	root.get_node("SaveManager").set("autosave_enabled", false)
	root.get_node("SettingsRegistry").call("set_value", "save_mirror", false)
	root.get_node("SaveMirror").set("folder_override", "C:/LocalStudio/GameEngine/_terrain_work/codex-tree-check/mirror-test/")
	var hub: Node3D = load("res://scenes/hub/hub_main.tscn").instantiate()
	root.add_child(hub)
	current_scene = hub
	for i in 400: await physics_frame
	var terrain: Object
	for n in hub.find_children("*", "Terrain3D", true, false): terrain = n.get("data")
	if terrain == null:
		quit(1)
		return
	var plan: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PLAN))
	var falls := 0
	for island: Variant in plan.islands:
		var center := Vector3(island.x, 0, island.z)
		var ground := float(terrain.call("get_height", center))
		if is_finite(ground):
			island.ground_below = ground
		else:
			island.ground_below = null
		if island.fall == null: continue
		var f: Dictionary = island.fall
		var p := Vector3(f.x, 0, f.z)
		var h := float(terrain.call("get_height", p))
		if not is_finite(h):
			island.fall = null
			island["fall_rejected"] = "No actual receiving terrain"
			continue
		f.y = h + 0.4
		var lowest := h
		var downhill := Vector2.ZERO
		for i in 16:
			var direction := Vector2(cos(TAU * i / 16.0), sin(TAU * i / 16.0))
			var sample := p + Vector3(direction.x, 0, direction.y) * 160
			var height := float(terrain.call("get_height", sample))
			if is_finite(height) and height < lowest:
				lowest = height
				downhill = direction
		f["downhill_xz"] = [downhill.x, downhill.y]
		f["drop_over_160m"] = h - lowest
		falls += 1
	var file := FileAccess.open(PLAN, FileAccess.WRITE)
	file.store_string(JSON.stringify(plan, "  "))
	file.close()
	print("PLAN refined actual terrain for 31 centres; anima receivers=", falls)
	hub.queue_free()
	for i in 3: await process_frame
	quit()
