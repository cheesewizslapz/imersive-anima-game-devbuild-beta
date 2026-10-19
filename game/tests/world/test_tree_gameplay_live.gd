extends SceneTree
const OUT := "C:/LocalStudio/GameEngine/_terrain_work/codex-tree-check/"
var fails := 0
func _initialize() -> void:
	run.call_deferred()
func check(ok: bool, text: String) -> void:
	print("TREEPLAYLIVE %s %s" % ["PASS" if ok else "FAIL", text])
	if not ok: fails += 1
func run() -> void:
	check(OS.get_user_data_dir().contains("codex-tree-check"), "isolated user data")
	if fails: quit(1); return
	var saves: Variant = root.get_node("SaveManager")
	var construction: Variant = root.get_node("TreeConstruction")
	saves.autosave_enabled = false
	saves.save_dir = OUT + "tree-live-saves/"
	root.get_node("SaveMirror").set("folder_override", OUT + "mirror-test/")
	root.get_node("SettingsRegistry").call("set_value", "save_mirror", false)
	construction.load_state({})
	var hub := load("res://scenes/hub/hub_main.tscn").instantiate() as Node3D
	root.add_child(hub)
	current_scene = hub
	for i in 400: await physics_frame
	var player := hub.get_node("Player") as CharacterBody3D
	var prop: Node3D
	for candidate in hub.find_children("world_tree*", "Node3D", true, false):
		if candidate.get_script() == load("res://scripts/world/world_tree_v4_prop.gd"):
			prop = candidate
			break
	check(prop != null, "live World Tree exists")
	if prop == null: quit(1); return
	var space := root.world_3d.direct_space_state
	var grip := {}
	for i in 24:
		var angle := TAU * float(i) / 24.0
		var center := prop.global_position + Vector3.UP * 700.0
		var origin := center + Vector3(cos(angle), 0, sin(angle)) * 1100.0
		var ray := PhysicsRayQueryParameters3D.create(origin, center, 1)
		ray.exclude = [player.get_rid()]
		var hit := space.intersect_ray(ray)
		if not hit.is_empty() and hit.collider is Node and hit.collider.is_in_group("tree_climbable") and absf(hit.normal.y) < 0.3:
			grip = hit
			break
	check(not grip.is_empty(), "found a real vertical wood surface")
	if grip.is_empty(): quit(1); return
	var capsule := player.get_node("capsule") as CollisionShape3D
	var height: float = capsule.shape.height
	var radius: float = capsule.shape.radius
	var normal: Vector3 = grip.normal
	player.global_position = Vector3(grip.position) + normal * (radius + 0.05) - Vector3.UP * height * 0.6
	player.rotation.y = atan2(normal.x, normal.z)
	player.velocity = Vector3.ZERO
	player.set("controls_enabled", true)
	var start_y := player.global_position.y
	Input.action_press("tree_climb")
	Input.action_press("move_forward")
	for i in Engine.physics_ticks_per_second:
		await physics_frame
	check(player.global_position.y > start_y + 1.0 and bool(player.get_meta("tree_climbing", false)), "real player climbs the live tree with the mapped controls")
	var avatar: Variant = player.get_node("combat").get("avatar")
	check(avatar != null and avatar.state == "climb" and avatar.anim.current_animation == "tree/climb", "avatar uses the climbing animation with weapons stowed")
	if OS.get_cmdline_user_args().has("--shots"):
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OUT + "tree-player-climbing.png")
	Input.action_release("tree_climb")
	Input.action_release("move_forward")
	# physics_frame fires before node physics callbacks. Observe the completed tick,
	# with a bounded allowance for GPU frame scheduling.
	for i in 5:
		await physics_frame
		if not bool(player.get_meta("tree_climbing", true)): break
	check(not bool(player.get_meta("tree_climbing", true)), "releasing the control lets go in the live world")
	player.set_physics_process(false)
	var branch_anchor: Node3D
	for anchor in get_nodes_in_group("tree_build_surface"):
		if str(anchor.get_meta("tree_anchor_id", "")) == "world_tree:wood:WT4_Branches": branch_anchor = anchor
	check(branch_anchor != null, "branches expose a stable construction anchor")
	var site := {}
	if branch_anchor:
		var mesh_node := branch_anchor.get_parent() as MeshInstance3D
		var faces := mesh_node.mesh.get_faces()
		for i in range(0, faces.size() - 2, 93):
			var a := mesh_node.to_global(faces[i])
			var b := mesh_node.to_global(faces[i + 1])
			var c := mesh_node.to_global(faces[i + 2])
			var n := (b - a).cross(c - a).normalized()
			var center := (a + b + c) / 3.0
			if absf(n.y) < 0.95 or center.y < prop.global_position.y + 650 or center.y > prop.global_position.y + 2600: continue
			var ray := PhysicsRayQueryParameters3D.create(center + Vector3.UP * 4, center - Vector3.UP * 4, 1)
			var hit := space.intersect_ray(ray)
			if hit.is_empty() or hit.collider != branch_anchor: continue
			var position: Vector3 = hit.position
			player.global_position = position + Vector3(0, 0.1, 6)
			var valid: Dictionary = construction.validate(hit, 0.0, player.global_position)
			if valid.ok:
				site = hit
				break
	check(not site.is_empty(), "found a supported platform site on an actual branch")
	if not site.is_empty():
		var placed: Dictionary = construction.try_place(site, 0.0, player.global_position)
		check(placed.ok, "places a platform on the live branch")
		for i in 3: await physics_frame
		var position: Vector3 = site.position
		player.global_position = position + Vector3.UP * 0.35
		player.velocity = Vector3.ZERO
		check(saves.save_slot("slot_5"), "normal save writes the branch platform to an isolated slot")
		var saved: Dictionary = saves.read_save("slot_5")
		check(not saved.is_empty() and saved.data.building.pieces.size() == 1, "saved game contains the platform record")
		construction.load_state({})
		for i in 3: await physics_frame
		construction.load_state(saved.data.building)
		for i in 3: await physics_frame
		var ray := PhysicsRayQueryParameters3D.create(position + Vector3.UP * 4, position, 1)
		var floor_hit := space.intersect_ray(ray)
		check(not floor_hit.is_empty() and not str(floor_hit.collider.get_meta("tree_piece_id", "")).is_empty(), "reloaded live branch platform restores its walking collision")
		if OS.get_cmdline_user_args().has("--shots"):
			var camera := Camera3D.new()
			camera.far = 12000
			hub.add_child(camera)
			camera.global_position = position + Vector3(6, 4, 8)
			camera.look_at(position + Vector3.UP)
			camera.current = true
			for i in 20: await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OUT + "tree-player-platform.png")
		var builder: Variant = player.get_node("tree_builder")
		var toggle := InputEventAction.new()
		toggle.action = "tree_build"
		toggle.pressed = true
		Input.parse_input_event(toggle)
		for i in 3: await process_frame
		check(bool(builder.active) and bool(player.get_meta("tree_building", false)), "mapped building control opens the placement tools")
		if OS.get_cmdline_user_args().has("--shots"):
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OUT + "tree-player-building-ui.png")
		toggle = InputEventAction.new()
		toggle.action = "tree_build"
		toggle.pressed = true
		Input.parse_input_event(toggle)
		for i in 3: await process_frame
		check(not bool(builder.active) and not bool(player.get_meta("tree_building", true)), "mapped building control closes the placement tools")
	construction.load_state({})
	hub.queue_free()
	for i in 3: await process_frame
	print("TREEPLAYLIVE RESULT ", "PASS" if fails == 0 else "FAIL", " failures=", fails)
	quit(0 if fails == 0 else 1)
