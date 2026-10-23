extends SceneTree
const OUT := "C:/LocalStudio/GameEngine/_terrain_work/codex-tree-check/"
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	if not OS.get_user_data_dir().contains("codex-tree-check"): quit(1); return
	root.get_node("SaveManager").set("autosave_enabled", false)
	root.get_node("SettingsRegistry").call("set_value", "save_mirror", false)
	root.get_node("SaveMirror").set("folder_override", OUT + "mirror-test/")
	var hub: Node3D = load("res://scenes/hub/hub_main.tscn").instantiate()
	root.add_child(hub)
	current_scene = hub
	for i in 400: await physics_frame
	var prop: Node3D
	for n in hub.find_children("world_tree*", "Node3D", true, false):
		if n.get_script() == load("res://scripts/world/world_tree_v4_prop.gd"): prop = n
	var repairs: Array = JSON.parse_string(FileAccess.get_file_as_string("C:/LocalStudio/Assets/original/props/world_tree_v4/pass19/aerial_root_repairs.json"))
	var representative: Dictionary = repairs[0]
	for r: Variant in repairs:
		if r.old_drop > representative.old_drop: representative = r
	var top: Array = representative.top
	var origin := Vector3(top[0], top[2], -top[1])
	var camera := Camera3D.new()
	camera.far = 20000
	camera.fov = 65
	hub.add_child(camera)
	camera.current = true
	var player := hub.get_node("Player") as Node3D
	player.set_physics_process(false)
	var tag := "before" if OS.get_cmdline_user_args().has("--before") else "after"
	for light in get_nodes_in_group("day_night"): light.call("snap_to", 0.0)
	for view: Array in [["upper", origin + Vector3(260, -90, 380), origin - Vector3.UP * 150], ["column", origin + Vector3(260, -780, 380), origin - Vector3.UP * 780]]:
		camera.global_position = prop.to_global(view[1])
		camera.look_at(prop.to_global(view[2]))
		player.global_position = camera.global_position - Vector3.UP * 3
		for i in 45: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OUT + "aerial-" + tag + "-" + view[0] + ".png")
	hub.queue_free()
	for i in 3: await process_frame
	print("AERIAL captured ", tag)
	quit()
