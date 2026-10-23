extends SceneTree
const OUT := "C:/LocalStudio/GameEngine/_terrain_work/codex-tree-check/"
var failures := 0
class ErrorLog extends Logger:
	var errors: Array[String] = []
	func _log_error(_function: String, file: String, _line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if error_type != ERROR_TYPE_WARNING:
			errors.append(file + ": " + code + " " + rationale)
var error_log := ErrorLog.new()

func _initialize() -> void:
	OS.add_logger(error_log)
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("TREEWORLD %s %s" % ["PASS" if ok else "FAIL", label])
	if not ok: failures += 1

func run() -> void:
	check(OS.get_user_data_dir().contains("codex-tree-check"), "isolated test saves")
	if failures > 0:
		quit(1)
		return
	root.get_node("SaveManager").set("autosave_enabled", false)
	root.get_node("SaveMirror").set("folder_override", OUT + "mirror-test/")
	root.get_node("SettingsRegistry").call("set_value", "save_mirror", false)
	var hub: Node3D = load("res://scenes/hub/hub_main.tscn").instantiate()
	root.add_child(hub)
	current_scene = hub
	for i in 400: await physics_frame
	var prop: Node3D
	for n in hub.find_children("world_tree*", "Node3D", true, false):
		if n.get_script() == load("res://scripts/world/world_tree_v4_prop.gd"):
			prop = n
			break
	check(prop != null, "live layout instantiates v4 prop")
	if prop == null:
		quit(1)
		return
	check(prop.find_children("WalkingCollision", "StaticBody3D", true, false).size() == 6, "live tree has trunk, branches, roots, connecting vines, interior and entrance collision")
	check(prop.get("island_nodes").size() == 31, "all 31 floating islands remain")
	check(prop.find_children("IslandLandingCollision", "StaticBody3D", true, false).size() == 31, "all islands have stable landing bodies")
	var water_data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://assets/world_tree_v4/waterfalls_lod1.json"))
	var plan: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/world_tree_v4/island_layout_plan.json"))
	var heads := {}
	for entry: Variant in plan.islands:
		if entry.fall == null: continue
		var receiver: Dictionary = entry.fall
		heads[entry.id] = Vector3(receiver.x, receiver.y, receiver.z)
	check(water_data is Array and water_data.size() == heads.size(), "all planned anima receivers are exported")
	if water_data is Array:
		for fall: Variant in water_data:
			var id := str(fall.get("island", ""))
			if not heads.has(id):
				check(false, "known waterfall island " + id)
				continue
			var pool: Array = fall.get("pool", [])
			var islands := prop.get_node("Islands") as Node3D
			var landing := islands.to_global(Vector3(float(pool[0]), float(fall.get("terrain_y", 0.0)) - 322.72, -float(pool[1])))
			check(landing.distance_to(heads[id]) < 1.0, "%s fall lands at mapped headwater" % id)
	var terrain: Object
	for n in hub.find_children("*", "Terrain3D", true, false): terrain = n.get("data")
	if terrain:
		for radius: int in [0, 250, 500, 720, 900, 1200, 1600]:
			for direction: Vector3 in [Vector3.FORWARD, Vector3.BACK, Vector3.LEFT, Vector3.RIGHT]:
				var sample: Vector3 = prop.global_position + direction * radius
				print("TREEWORLD radial radius=", radius, " direction=", direction, " terrain=", terrain.call("get_height", sample))
		for id: Variant in heads:
			var source: Vector3 = heads[id]
			var ground := float(terrain.call("get_height", source))
			print("TREEWORLD source terrain ", id, " ground=", ground, " water=", source.y)
			check(is_finite(ground) and absf(ground - source.y) < 1.0, "%s source meets high terrain" % id)
	var space := root.world_3d.direct_space_state
	var island_collision: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://assets/world_tree_v4/island_collision_lod1.json"))
	for id: String in ["ISLAND_00", "ISLAND_28", "ISLAND_29", "ISLAND_30"]:
		var piece: Dictionary = island_collision[id][0]
		var xyz: Array = piece.center
		var radius := float(piece.radius)
		var island := prop.get("island_nodes")[id] as Node3D
		var center := island.to_global(Vector3(float(xyz[0]), float(xyz[2]), -float(xyz[1])))
		var probe := PhysicsRayQueryParameters3D.create(center + Vector3.UP * radius * 2.0, center - Vector3.UP * radius * 2.0)
		var landing := space.intersect_ray(probe)
		print("TREEWORLD island landing ", id, " visual center=", center, " hit=", landing.get("position", Vector3.ZERO))
		check(landing.has("collider") and island.is_ancestor_of(landing.collider), id + " supports a landing ray")
		if landing.has("position") and id in ["ISLAND_00", "ISLAND_29"]:
			var lander := CharacterBody3D.new()
			var capsule_shape := CapsuleShape3D.new()
			capsule_shape.radius = 0.4
			capsule_shape.height = 1.8
			var landing_shape := CollisionShape3D.new()
			landing_shape.shape = capsule_shape
			lander.add_child(landing_shape)
			hub.add_child(lander)
			lander.global_position = landing.position + Vector3.UP * 4.0
			for frame in Engine.physics_ticks_per_second * 2:
				await physics_frame
				lander.velocity.y -= 9.8 / float(Engine.physics_ticks_per_second)
				lander.move_and_slide()
			check(lander.is_on_floor(), id + " supports a falling character capsule")
			lander.queue_free()
	var live_player := hub.get_node("Player") as Node3D
	live_player.set_physics_process(false)
	for u: int in [800, 720, 640, 550, 400, 300, 250, 150, 0]:
		var p := prop.to_global(Vector3(0, 0, u))
		live_player.global_position = p + Vector3(0, 4, 0)
		for i in 20: await physics_frame
		var ground := float(terrain.call("get_height", p)) if terrain else NAN
		var query := PhysicsRayQueryParameters3D.create(p + Vector3(0, 15, 0), p - Vector3(0, 100, 0))
		query.exclude = [(live_player as CollisionObject3D).get_rid()]
		var hit := space.intersect_ray(query)
		print("TREEWORLD floor u=", u, " terrain=", ground, " hit=", hit.get("position", Vector3.ZERO), " collider=", hit.get("collider"))
		if u <= 640:
			check(hit.has("collider") and hit.collider is Node and prop.is_ancestor_of(hit.collider), "tree floor support at u=" + str(u))
	var walker := CharacterBody3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.4
	capsule.height = 1.8
	var shape := CollisionShape3D.new()
	shape.shape = capsule
	walker.add_child(shape)
	hub.add_child(walker)
	walker.global_position = prop.to_global(Vector3(0, 1.0, 640))
	live_player.global_position = prop.to_global(Vector3(100, 10, 400))
	var physics_rate := Engine.physics_ticks_per_second
	for i in 6 * physics_rate:
		await physics_frame
		var direction := prop.global_basis * Vector3(0, 0, -60)
		walker.velocity.x = direction.x
		walker.velocity.z = direction.z
		walker.velocity.y -= 9.8 / float(physics_rate)
		walker.move_and_slide()
	var end := prop.to_local(walker.global_position)
	print("TREEWORLD walk finish ", end, " on_floor=", walker.is_on_floor())
	for collision_index in walker.get_slide_collision_count():
		var collision := walker.get_slide_collision(collision_index)
		print("TREEWORLD walk collision ", collision.get_collider(), " at=", prop.to_local(collision.get_position()), " normal=", prop.global_basis.inverse() * collision.get_normal())
	check(end.z < 330 and end.y > 0.3 and walker.is_on_floor(), "character crosses entrance ramp into chamber")
	walker.queue_free()
	if OS.get_cmdline_user_args().has("--shots"):
		var cam := Camera3D.new()
		cam.far = 30000
		cam.fov = 75
		hub.add_child(cam)
		cam.current = true
		var player := hub.get_node("Player") as Node3D
		player.set_physics_process(false)
		# Inspect rooted under-island spirals at a representative island, rather
		# than relying on a distant tree view or Blender preview.
		var first: Node3D = prop.get("island_nodes")["ISLAND_30"]
		var rock_bounds := AABB()
		var found_rock := false
		for mesh_node: Variant in prop.call("_meshes", first):
			for surface: int in mesh_node.mesh.get_surface_count():
				var material: Material = mesh_node.mesh.surface_get_material(surface)
				if material == null or material.resource_name != "M_Rock": continue
				var vertices: PackedVector3Array = mesh_node.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
				for vertex in vertices:
					var world: Vector3 = mesh_node.to_global(vertex)
					if not found_rock:
						rock_bounds = AABB(world, Vector3.ZERO)
						found_rock = true
					else: rock_bounds = rock_bounds.expand(world)
		check(found_rock, "island spiral view locates actual rock geometry")
		var rock_center := rock_bounds.get_center()
		var rock_radius := maxf(rock_bounds.size.x, rock_bounds.size.z) * 0.5
		cam.global_position = rock_center + Vector3(1.8, -0.55, 2.4) * rock_radius
		cam.look_at(rock_center - Vector3.UP * rock_radius * 0.65)
		player.global_position = cam.global_position - Vector3.UP * 3
		for i in 30: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OUT + "tree-island-vine-spirals.png")
		for view: Array in [["tree-live-entrance", Vector3(0, 35, 850), Vector3(0, 100, 400)], ["tree-live-chamber", Vector3(0, 12, 250), Vector3(0, 120, -150)], ["tree-live-roots", Vector3(700, 80, 800), Vector3(0, 180, 0)], ["tree-live-overview", Vector3(0, 3100, 5800), Vector3(0, 2100, 0)], ["tree-live-canopy", Vector3(2500, 4800, 3800), Vector3(0, 4700, 0)], ["tree-live-islandface", Vector3(-950, 1200, -1400), Vector3(-769, 1402, -515)]]:
			cam.global_position = prop.to_global(view[1])
			cam.look_at(prop.to_global(view[2]))
			player.global_position = cam.global_position - Vector3(0, 3, 0)
			for i in 30: await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OUT + view[0] + ".png")
		cam.global_position = prop.to_global(Vector3(200, 100, 1600))
		cam.look_at(prop.to_global(Vector3(0, 50, 200)))
		player.global_position = cam.global_position - Vector3(0, 3, 0)
		for i in 30: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OUT + "tree-ground-profile.png")
		for id: Variant in heads:
			var source: Vector3 = heads[id]
			cam.global_position = source + Vector3(540, 420, 600)
			cam.look_at(source + Vector3(0, 370, 0))
			player.global_position = cam.global_position - Vector3(0, 3, 0)
			for i in 30: await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OUT + "tree-headwater-" + id + ".png")
	hub.queue_free()
	for i in 3: await process_frame
	check(error_log.errors.is_empty(), "no runtime, shader or scene-cleanup errors")
	for message in error_log.errors: print("TREEWORLD ERROR ", message)
	print("TREEWORLD RESULT ", "PASS" if failures == 0 else "FAIL", " failures=", failures)
	quit(0 if failures == 0 else 1)
