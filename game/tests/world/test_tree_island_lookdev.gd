extends SceneTree
const OUT := "C:/LocalStudio/GameEngine/_terrain_work/codex-tree-check/"
var failures := 0
class ErrorLog extends Logger:
	var errors: Array[String] = []
	func _log_error(_function: String, file: String, _line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if error_type != ERROR_TYPE_WARNING: errors.append(file + ": " + code + " " + rationale)
var error_log := ErrorLog.new()
func _initialize() -> void:
	OS.add_logger(error_log)
	run.call_deferred()
func check(ok: bool, label: String) -> void:
	print("LOOK22 %s %s" % ["PASS" if ok else "FAIL", label])
	if not ok: failures += 1
func run() -> void:
	check(OS.get_user_data_dir().contains("codex-tree-check"), "isolated user data")
	if failures: quit(1); return
	root.get_node("SaveManager").set("autosave_enabled", false)
	root.get_node("SettingsRegistry").call("set_value", "save_mirror", false)
	root.get_node("SaveMirror").set("folder_override", OUT + "mirror-test/")
	var plan: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/world_tree_v4/island_layout_plan.json"))
	var flora: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/world_tree_v4/island_flora_instances_lod1.json"))
	var falls: Array = JSON.parse_string(FileAccess.get_file_as_string("res://assets/world_tree_v4/waterfalls_lod1.json"))
	var collision_data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/world_tree_v4/island_collision_lod1.json"))
	var hub: Node3D = load("res://scenes/hub/hub_main.tscn").instantiate()
	root.add_child(hub)
	current_scene = hub
	for i in 400: await physics_frame
	var prop: Node3D
	var terrain: Object
	for n in hub.find_children("world_tree*", "Node3D", true, false):
		if n.get_script() == load("res://scripts/world/world_tree_v4_prop.gd"): prop = n
	for n in hub.find_children("*", "Terrain3D", true, false): terrain = n.get("data")
	check(prop != null and terrain != null, "live world and terrain loaded")
	if prop == null or terrain == null: quit(1); return
	var islands := prop.get_node("Islands") as Node3D
	check(prop.get("island_nodes").size() == 31, "all 31 islands load")
	var centers := {}
	var by_id := {}
	var rock_min := INF
	var island_triangles := 0
	for entry: Variant in plan.islands:
		by_id[entry.id] = entry
		var xyz: Array = flora[entry.id].origin
		var world := islands.to_global(Vector3(xyz[0], xyz[2], -xyz[1]))
		centers[entry.id] = world
		check(Vector2(world.x - entry.x, world.z - entry.z).length() < 0.2 and absf(world.y - entry.y) < 0.2, entry.id + " preserves saved X/Z and planned altitude")
		var island: Node3D = prop.get("island_nodes")[entry.id]
		for mesh_node: Variant in prop.call("_meshes", island):
			for surface: int in mesh_node.mesh.get_surface_count():
				var arrays: Array = mesh_node.mesh.surface_get_arrays(surface)
				var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
				var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
				island_triangles += int(indices.size() / 3.0) if not indices.is_empty() else int(vertices.size() / 3.0)
				var mat: Material = mesh_node.mesh.surface_get_material(surface)
				if mat != null and mat.resource_name in ["M_Rock", "M_RockDark"]:
					for vertex in vertices: rock_min = minf(rock_min, mesh_node.to_global(vertex).y)
	check(rock_min > float(plan.peak_y) + 100, "actual island rock undersides clear exact terrain peak")
	print("LOOK22 rock minimum ", rock_min, " peak ", plan.peak_y, " base triangles ", island_triangles)
	var space := root.world_3d.direct_space_state
	for id: Variant in centers:
		var center: Vector3 = centers[id]
		var radius := float(collision_data[id][0].radius)
		var ray := PhysicsRayQueryParameters3D.create(center + Vector3.UP * radius * 0.9, center - Vector3.UP * radius * 0.9, 1)
		var hit := space.intersect_ray(ray)
		var island: Node3D = prop.get("island_nodes")[id]
		check(not hit.is_empty() and island.is_ancestor_of(hit.collider), id + " has collision at new location")
	var wanted_falls := 0
	for entry: Variant in plan.islands:
		if entry.fall != null: wanted_falls += 1
	check(falls.size() == wanted_falls and falls.size() > 3, "terrain-selected anima falls replace the old three destinations")
	for fall: Variant in falls:
		var target: Dictionary = by_id[fall.island].fall
		var p := islands.to_global(Vector3(fall.pool[0], fall.terrain_y - 322.72, -fall.pool[1]))
		var ground := float(terrain.call("get_height", p))
		check(Vector2(p.x - target.x, p.z - target.z).length() < 0.2 and absf(p.y - ground) < 1.0, str(fall.island) + " anima terminates on measured terrain")
	var connected := {"ISLAND_00": true}
	for repeat in 31:
		for edge: Variant in plan.connections:
			if connected.has(edge.from): connected[edge.to] = true
			if connected.has(edge.to): connected[edge.from] = true
	check(connected.size() == 31, "saved vine network connects all 31 islands")
	var canopy_nodes := prop.get_node("WorldTree").find_children("CANOPY_*", "Node3D", false, false)
	check(canopy_nodes.size() == 16, "spatial crown foliage chunks load on the tree")
	var planted_checks := 0
	var planted_failures := 0
	var largest_gap := 0.0
	for id: Variant in flora:
		var host: Node3D = prop.get("island_nodes")[id]
		# Connecting vines belong to their originating island and can reach this
		# island. Test its planting surface without those other bodies masking it.
		var other_bodies: Array[RID] = []
		for other_id: Variant in flora:
			if other_id != id:
				var other: Node3D = prop.get("island_nodes")[other_id]
				other_bodies.append((other.get_node("IslandLandingCollision") as StaticBody3D).get_rid())
		var plants: Array = flora[id].plants
		for j in range(0, plants.size(), maxi(1, int(plants.size() / 14.0))):
			var p: Array = plants[j]
			var point := host.to_global(Vector3(p[1], p[3], -p[2]))
			var axis := host.global_basis * Vector3(p[4], p[6], -p[5]).normalized()
			var query := PhysicsRayQueryParameters3D.create(point + axis * 1.5, point - axis * 1.5, 1)
			query.exclude = other_bodies
			var hit := space.intersect_ray(query)
			planted_checks += 1
			if hit.is_empty() or not host.is_ancestor_of(hit.collider):
				planted_failures += 1
				print("ROOT MISS ", id, " ", p, " hit=", hit)
			else:
				largest_gap = maxf(largest_gap, point.distance_to(hit.position))
				if point.distance_to(hit.position) > 1.0: print("ROOT GAP ", id, " ", p, " ", point.distance_to(hit.position))
	print("LOOK22 plant root samples ", planted_checks, " missed ", planted_failures, " max gap ", largest_gap)
	check(planted_failures == 0 and largest_gap < 1.0, "sampled plant roots follow actual island collision")
	if OS.get_cmdline_user_args().has("--shots"):
		for controller in get_nodes_in_group("day_night"): controller.call("snap_to", 0.0)
		var player := hub.get_node("Player") as Node3D
		player.set_physics_process(false)
		var cam := Camera3D.new()
		cam.far = 30000
		cam.fov = 68
		hub.add_child(cam)
		cam.current = true
		var views := [["pass22-map-overview", Vector3(6400, 6800, 8200), Vector3(0, 2600, 0)],
			["pass22-island-face", centers.ISLAND_01 + Vector3(650, -60, 800), centers.ISLAND_01 - Vector3.UP * 170],
			["pass22-island-growth", centers.ISLAND_01 + Vector3(240, 220, 340), centers.ISLAND_01 + Vector3.UP * 90],
			["pass22-island-close", centers.ISLAND_01 + Vector3(60, 190, 90), centers.ISLAND_01 + Vector3(0, 150, 0)],
			["pass22-tree-crown", prop.global_position + Vector3(3200, 4800, 3500), prop.global_position + Vector3.UP * 4200],
			["pass22-tree-branch", prop.global_position + Vector3(1100, 1700, 1200), prop.global_position + Vector3(300, 1550, 250)]]
		if not falls.is_empty():
			var f: Dictionary = by_id[falls[0].island].fall
			views.append(["pass22-anima-contact", Vector3(f.x + 150, f.y + 95, f.z + 180), Vector3(f.x, f.y + 35, f.z)])
		for view: Variant in views:
			cam.global_position = view[1]
			cam.look_at(view[2])
			player.global_position = cam.global_position - Vector3.UP * 3
			for i in 45: await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OUT + view[0] + ".png")
		for controller in get_nodes_in_group("day_night"): controller.call("snap_to", 1.0)
		cam.global_position = centers.ISLAND_01 + Vector3(650, -60, 800)
		cam.look_at(centers.ISLAND_01 - Vector3.UP * 170)
		player.global_position = cam.global_position - Vector3.UP * 3
		for i in 60: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OUT + "pass22-island-night.png")
		if OS.get_cmdline_user_args().has("--leaf-motion"):
			DirAccess.make_dir_recursive_absolute(OUT + "pass22-leaf-motion/")
			for controller in get_nodes_in_group("day_night"): controller.call("snap_to", 0.0)
			cam.global_position = centers.ISLAND_01 + Vector3(240, 220, 340)
			cam.look_at(centers.ISLAND_01 + Vector3.UP * 90)
			player.global_position = cam.global_position - Vector3.UP * 3
			for frame in 36:
				await create_timer(1.0 / 12.0).timeout
				await RenderingServer.frame_post_draw
				var shot := root.get_texture().get_image()
				shot.resize(640, 360, Image.INTERPOLATE_LANCZOS)
				shot.save_png(OUT + "pass22-leaf-motion/%03d.png" % frame)
		if OS.get_cmdline_user_args().has("--motion"):
			DirAccess.make_dir_recursive_absolute(OUT + "pass22-motion/")
			var f: Dictionary = by_id[falls[0].island].fall
			var contact := Vector3(f.x, f.y + 22, f.z)
			var began := Time.get_ticks_msec()
			for frame in 60:
				var t := (Time.get_ticks_msec() - began) / 1000.0
				cam.global_position = contact + Vector3(cos(t * 0.07) * 75, 12, sin(t * 0.07) * 75 + 80)
				cam.look_at(contact)
				player.global_position = cam.global_position - Vector3.UP * 3
				await create_timer(1.0 / 12.0).timeout
				await RenderingServer.frame_post_draw
				var shot := root.get_texture().get_image()
				shot.resize(640, 360, Image.INTERPOLATE_LANCZOS)
				shot.save_png(OUT + "pass22-motion/%03d.png" % frame)
		var started := Time.get_ticks_msec()
		for i in 120: await process_frame
		print("LOOK22 last-view 120-frame wall average ms ", (Time.get_ticks_msec() - started) / 120.0, " (single test view, not map budget)")
	hub.queue_free()
	for i in 8:
		await physics_frame
		await process_frame
	check(error_log.errors.is_empty(), "no runtime, shader or scene-cleanup errors")
	for error in error_log.errors: print("LOOK22 ERROR ", error)
	print("LOOK22 RESULT ", "PASS" if failures == 0 else "FAIL", " failures=", failures)
	quit(0 if failures == 0 else 1)



