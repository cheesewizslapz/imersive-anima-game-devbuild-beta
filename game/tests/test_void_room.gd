extends SceneTree
## Void room test (voidroom, Oct 12, 2026): the void hall, its glass door in the hub and the no-autosave rule.
##   godot --headless --debug --fixed-fps 60 --path <proj> --script res://tests/test_void_room.gd
## Part A (the hall on its own): loads with no script errors; the hall's surfaces share one room-space material (one seed, scale and vortex centre); the
##   budgets (triangles, glass draw calls); pull 0 by default and set_pull(1) reaches every surface (the big ones
##   directly, the pillars and doors through their VoidPull); the player stands on the fight floor.
## Part B (the hub): the glass door stands clear of the Sparring Grounds' ring, the gazebo, the garage, the trail and
##   plants; walking in carries the player to the hall's fight floor (the real portal), the hall's door brings them
##   back next to the outside door, with the same character and save data.
## Part C (saves): with autosave switched on, a test scene run on its own and the hall write no save file; the hub
##   still may (autosave_allowed is true there); a manual save in the hall is still allowed.

const HALL := "res://scenes/dungeon/void_room_test.tscn"
const GLASS_TEST := "res://scenes/tests/void_glass_test.tscn"
const HUB := "res://scenes/hub/hub_main.tscn"
const TRI_BUDGET := 60000
const DRAW_BUDGET := 12

class Catcher extends Logger:
	var ours: PackedStringArray = PackedStringArray()

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if file.begins_with("res://") or code.contains("res://") or rationale.contains("res://") or error_type == ERROR_TYPE_SCRIPT:
			ours.append("%s %s:%d %s %s" % ["WARNING" if error_type == ERROR_TYPE_WARNING else "ERROR", file, line, code, rationale])

	func _log_message(_message: String, _error: bool) -> void:
		pass

var fails := 0
var catcher: Catcher = Catcher.new()


func _initialize() -> void:
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("VROOM %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _frames(n: int) -> void:
	for _i in n:
		await physics_frame


## The material's space_mode (an unset parameter is the shader's default, 0 = object space).
func _mode(m: ShaderMaterial) -> int:
	var v: Variant = m.get_shader_parameter(&"space_mode")
	return int(v) if v != null else 0


func _inst(node: GeometryInstance3D, param: StringName) -> float:
	var v: Variant = node.get_instance_shader_parameter(param)
	return float(v) if v != null else 0.0


func _tris(mesh: Mesh) -> int:
	var n := 0
	for s in mesh.get_surface_count():
		var arr := mesh.surface_get_arrays(s)
		var idx: Variant = arr[Mesh.ARRAY_INDEX]
		if idx != null and (idx as PackedInt32Array).size() > 0:
			n += int((idx as PackedInt32Array).size() / 3.0)
		else:
			n += int((arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3.0)
	return n


## Share of triangles whose winding faces the way their normals say (Godot: clockwise from the front, so the
## geometric normal points against the stored one). 1.0 = every face is visible from the side it should be.
func _winding_share(mesh: Mesh) -> float:
	var good := 0
	var total := 0
	for sidx in mesh.get_surface_count():
		var arr := mesh.surface_get_arrays(sidx)
		var v := arr[Mesh.ARRAY_VERTEX] as PackedVector3Array
		var nrm := arr[Mesh.ARRAY_NORMAL] as PackedVector3Array
		for i in range(0, v.size() - 2, 3):
			var geo := (v[i + 1] - v[i]).cross(v[i + 2] - v[i])
			if geo.length() < 1e-6:
				continue
			total += 1
			if geo.dot(nrm[i] + nrm[i + 1] + nrm[i + 2]) < 0.0:
				good += 1
	return float(good) / float(maxi(total, 1))


func _wait_portal(limit_s: float) -> bool:
	var t0 := Time.get_ticks_msec()
	var trav: Script = load("res://scripts/travel/anima_travel.gd")
	await _frames(5)
	while float(Time.get_ticks_msec() - t0) / 1000.0 < limit_s:
		if not trav.call("is_busy"):
			return true
		await physics_frame
	return false


func _run() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	await _part_a()
	await _part_c()
	await _part_b()
	var ours := Array(catcher.ours).filter(func(l: String) -> bool:
		return l.contains("void_") or l.contains("dungeon") or l.contains("test_void_room") or l.contains("travel") or l.contains("save_manager") or l.contains("god_mode"))
	_check(ours.is_empty(), "no script errors or warnings from the room, door, travel, save or god-mode files", "%d: %s" % [ours.size(), str(ours.slice(0, 3))])
	print("VROOM %d failed, %.0f s" % [fails, float(Time.get_ticks_msec() - t0) / 1000.0])
	print("VROOM RESULT %s" % ("PASS" if fails == 0 else "FAIL"))
	quit(0 if fails == 0 else 1)


# --- A: the hall --------------------------------------------------------------------------------------------------

func _part_a() -> void:
	var points: Script = load("res://planet_view/travel_points.gd")
	var hall := (load(HALL) as PackedScene).instantiate() as Node3D
	root.add_child(hall)
	current_scene = hall
	await _frames(30)
	_check(str(hall.get_script().resource_path).ends_with("void_room.gd"), "the hall scene runs void_room.gd", hall.get_script().resource_path.get_file())
	var room: Node3D = hall
	var glass: Array = room.call("glass_meshes")
	_check(glass.size() == 12, "12 glass meshes: floor, 2 walls, ceiling, step, 6 pillars, the door", "%d" % glass.size())
	# one surface each: the draw calls are the meshes
	var draws := 0
	var tris := 0
	for g: MeshInstance3D in glass:
		draws += g.mesh.get_surface_count()
		tris += _tris(g.mesh)
	_check(draws <= DRAW_BUDGET, "glass draw calls within %d" % DRAW_BUDGET, "%d" % draws)
	for mi: Node in room.get_node("World").find_children("*", "MeshInstance3D", true, false):   # the room, not the player's model
		if not glass.has(mi):
			tris += _tris((mi as MeshInstance3D).mesh)
	_check(tris < TRI_BUDGET, "the hall is under %d triangles" % TRI_BUDGET, "%d" % tris)
	# round 2: ONE space. The hall's own surfaces (floor ring, 2 walls, ceiling, step) share one material in room mode;
	# pillars and the door stay object mode accents in their own colours
	var big: Array = room.get("_big")
	var shared: Material = room.call("room_material")
	var all_shared := big.size() == 5
	var same_mat := true
	for g: MeshInstance3D in big:
		if g.material_override != shared:
			same_mat = false
		if not (g.material_override is ShaderMaterial) or _mode(g.material_override as ShaderMaterial) != 1:
			all_shared = false
	_check(all_shared and same_mat, "floor, walls, ceiling and step wear ONE shared material, in room mode (space_mode 1)", "%d surfaces" % big.size())
	_check(shared.resource_path.ends_with("void_room.tres"), "that material is void_room.tres", shared.resource_path.get_file())
	var accent_ok := true
	for g: MeshInstance3D in glass:
		if big.has(g):
			continue
		var am := g.material_override as ShaderMaterial
		if am == null or am == shared or _mode(am) != 0:
			accent_ok = false
	_check(accent_ok and glass.size() - big.size() == 7, "pillars (6) and the door stay in object mode, in their own colours", "%d accents" % (glass.size() - big.size()))
	# one pattern scale and no per-surface seed or vortex for the room's surfaces
	var no_seed := true
	for g: MeshInstance3D in big:
		if _inst(g, &"seed") > 0.001:
			no_seed = false
	_check(no_seed, "the room's surfaces carry no per-mesh seed (one seed for the whole room)")
	# one vortex centre for the room, the boss step
	var vc: Vector3 = room.call("vortex_centre")
	_check((shared as ShaderMaterial).get_shader_parameter(&"room_vortex") == vc, "one vortex centre for the whole room, set on the shared material", str(vc))
	_check(vc.x > 13.0 and vc.x < 20.0 and absf(vc.z) < 1.0, "that centre is over the boss step", str(vc))
	# the shader keeps object space as its default (the test scene and every other use keep their look), and has the room switch
	var sh := (shared as ShaderMaterial).shader
	var code := sh.code
	_check(code.contains("uniform int space_mode") and code.contains("= 0;"), "the shader has space_mode with 0 (object space) as the default")
	var gt := (load(GLASS_TEST) as PackedScene).instantiate()
	var gt_mats := 0
	var gt_obj := true
	for n: Node in gt.find_children("*", "MeshInstance3D", true, false):
		var mi2 := n as MeshInstance3D
		for si in mi2.mesh.get_surface_count() if mi2.mesh else 0:
			var gm := mi2.get_active_material(si) as ShaderMaterial
			if gm != null and gm.shader != null and gm.shader.resource_path.ends_with("void_glass.gdshader"):
				gt_mats += 1
				if _mode(gm) != 0:
					gt_obj = false
	gt.free()
	_check(gt_mats > 0 and gt_obj, "void_glass_test.tscn still renders in object mode", "%d glass materials" % gt_mats)
	# the door edge is a soft gradient glow with a capped brightness, not a hard line
	var door0: Node3D = (room.get("doors") as Array)[0]
	var glow := door0.get_node_or_null(^"EdgeGlow") as MeshInstance3D
	var gmat := glow.material_override as ShaderMaterial if glow else null
	_check(gmat != null and gmat.shader.resource_path.ends_with("void_door_glow.gdshader") and float(gmat.get_shader_parameter(&"glow_cap")) <= 0.6,
		"the door edge is a soft gradient glow, brightness capped at 0.6 or less")
	var uv_ok := false
	if glow:
		var glow_arrays := glow.mesh.surface_get_arrays(0)
		var uvs: PackedVector2Array = glow_arrays[Mesh.ARRAY_TEX_UV]
		var lo := 9.0
		var hi := -9.0
		for u: Vector2 in uvs:
			lo = minf(lo, u.x)
			hi = maxf(hi, u.x)
		uv_ok = uvs.size() > 100 and lo < 0.01 and hi > 0.99
	_check(uv_ok, "the glow strip carries a 0..1 gradient across its width")
	# the eye is capped: no pure white
	_check(float((shared as ShaderMaterial).get_shader_parameter(&"room_eye_cap")) <= 0.7 and code.contains("room_eye_cap"), "the room's eye is a soft glow with a capped brightness")
	var worst_wind := 1.0
	for g: MeshInstance3D in glass:
		worst_wind = minf(worst_wind, _winding_share(g.mesh))
	_check(worst_wind > 0.999, "every glass face is built to be seen from the side its normal points to", "worst mesh %.3f" % worst_wind)
	# every glass surface wears a void-glass material and none draws an outline pass
	var all_void := true
	for g: MeshInstance3D in glass:
		var m := g.material_override as ShaderMaterial
		if m == null or m.shader == null or not m.shader.resource_path.ends_with("void_glass.gdshader") or m.next_pass != null:
			all_void = false
	_check(all_void, "all glass uses the void glass shader, no ink pass")
	# the three pillar colours
	var cols: Dictionary = {}
	var pillars: Array = room.get("pillars")
	for p: MeshInstance3D in pillars:
		cols[(p.material_override as ShaderMaterial).resource_name] = true
	_check(pillars.size() == 6 and cols.size() == 3, "6 pillars in 3 colours", str(cols.keys()))
	# one pattern scale for the whole room
	var scales: Dictionary = {}
	for g: MeshInstance3D in big:
		scales[float((g.material_override as ShaderMaterial).get_shader_parameter(&"pattern_scale"))] = true
	_check(scales.size() == 1, "one pattern scale for the whole room", str(scales.keys()))
	# size of the hall
	var box := AABB()
	for g: Node in room.find_children("Glass*", "MeshInstance3D", true, false):
		box = box.merge((g as MeshInstance3D).get_aabb())
	_check(absf(box.size.x - 40.0) < 0.3 and absf(box.size.z - 28.0) < 0.3 and box.size.y > 15.0 and box.size.y < 20.0,
		"the hall is about 40 x 28 m and 15 m at the walls", "%.1f x %.1f x %.1f" % [box.size.x, box.size.z, box.size.y])
	# pull is off by default, then set_pull(1) reaches the room (the shared material) and the accents
	var rm := shared as ShaderMaterial
	var zero := float(rm.get_shader_parameter(&"room_pull")) < 0.001
	for g: MeshInstance3D in glass:
		if not big.has(g) and _inst(g, &"pull") > 0.001:
			zero = false
	_check(zero, "pull is 0 on every surface by default")
	room.call("set_pull", 1.0, true)
	await _frames(90)
	var worst := 1.0
	for g: MeshInstance3D in glass:
		if not big.has(g):
			worst = minf(worst, _inst(g, &"pull"))
	var room_pull := float(rm.get_shader_parameter(&"room_pull"))
	_check(room_pull > 0.99 and worst > 0.99, "set_pull(1) reaches the room's one swirl and the accents (pillars, door)", "room %.2f, accents lowest %.2f" % [room_pull, worst])
	_check(float(rm.get_shader_parameter(&"room_spin")) > 0.0, "the swirl turns while pulled (spin angle grows)", "%.3f" % float(rm.get_shader_parameter(&"room_spin")))
	room.call("set_pull", 0.0, true)
	await _frames(90)
	worst = float(rm.get_shader_parameter(&"room_pull"))
	for g: MeshInstance3D in glass:
		if not big.has(g):
			worst = maxf(worst, _inst(g, &"pull"))
	_check(worst < 0.01, "set_pull(0) lets every surface go again", "highest %.3f" % worst)
	# god mode's V switch
	var player := room.get_node("Player") as CharacterBody3D
	var god := player.get_node_or_null(^"god_mode")
	_check(god != null and god.has_method("_cycle_room_pull"), "god mode has the room pull switch")
	if god:
		god.call("_cycle_room_pull")
		_check(is_equal_approx(float(room.get("pull_goal")), 0.5), "V once: room pull 0.5", "%.2f" % float(room.get("pull_goal")))
		god.call("_cycle_room_pull")
		god.call("_cycle_room_pull")
		_check(is_equal_approx(float(room.get("pull_goal")), 0.0), "V three times: back to 0", "%.2f" % float(room.get("pull_goal")))
		god.call("_cycle_room_pull")
		god.call("_cycle_room_pull")
		_check(is_equal_approx(float(room.get("pull_goal")), 1.0), "V twice from 0: room pull 1", "%.2f" % float(room.get("pull_goal")))
		room.call("set_pull", 0.0, true)
	_check(god != null and god.has_method("_cycle_floor_lattice"), "god mode has the floor lattice switch (L)")
	if god:
		var seq: Array[float] = []
		for _i in 4:
			god.call("_cycle_floor_lattice")
			seq.append(snappedf(float(room.get("floor_lattice")), 0.01))
		_check(str(seq) == str([0.7, 1.0, 0.0, 0.35]), "L steps the lattice 0.7, 1, 0, back to 0.35", str(seq))
	# the soft contact glow follows the player's feet
	var cg := room.find_child("ContactGlow", true, false) as Node3D
	player.global_position = Vector3(-5.0, 0.02, 4.0)
	await _frames(3)
	_check(cg != null and cg.visible and Vector2(cg.global_position.x - (-5.0), cg.global_position.z - 4.0).length() < 0.05 and absf(cg.global_position.y - 0.05) < 0.05,
		"a soft contact glow sits under the player's feet and follows them", str(cg.global_position) if cg else "missing")
	player.global_position = Vector3(-6.0, 0.02, 0.0)
	# the player stands on the fight floor, at the arrival
	var arr: Transform3D = points.call("arrival_transform", "voidroom")
	var flat := Vector2(player.global_position.x, player.global_position.z).distance_to(Vector2(arr.origin.x, arr.origin.z))
	_check(flat < 1.0 and absf(player.global_position.y) < 0.5, "the player stands on the fight floor at the arrival",
		"at %s, arrival %s" % [str(player.global_position), str(arr.origin)])
	_check(Vector2(player.global_position.x, player.global_position.z).length() < 12.0, "that spot is inside the 24 m fight area")
	# the floor is part of the void (Tyler, 9:35 pm): no stone disc, the fight area is marked with light
	_check(room.find_child("FightFloor", true, false) == null and room.find_child("FightFloorEdge", true, false) == null, "no stone disc: the fight floor is not a different material")
	var gfloor := room.find_child("GlassFloor", true, false) as MeshInstance3D
	var fmat := gfloor.material_override as ShaderMaterial if gfloor else null
	_check(fmat != null and fmat == room.call("room_material") and _mode(fmat) == 1, "the fight floor is void glass in room mode, the same shared material as the walls")
	var tm := gfloor.mesh.generate_triangle_mesh() if gfloor else null
	var covered := 0
	var spots: Array[Vector2] = [Vector2(0, 0), Vector2(6, 3), Vector2(-9, -5), Vector2(11.5, 0), Vector2(0, -11.5), Vector2(-3, 8)]
	for sp: Vector2 in spots:
		if tm and not tm.intersect_ray(Vector3(sp.x, 2.0, sp.y), Vector3.DOWN).is_empty():
			covered += 1
	_check(covered == spots.size(), "that one floor mesh runs unbroken under the whole fight area, middle included", "%d of %d spots" % [covered, spots.size()])
	var lat := float((fmat as ShaderMaterial).get_shader_parameter(&"floor_lattice")) if fmat else -1.0
	_check(absf(lat - 0.35) < 0.001 and absf(float(room.get("floor_lattice")) - 0.35) < 0.001, "the floor_lattice uniform exists and defaults to 0.35", "%.3f" % lat)
	var shader_code := (fmat.shader as Shader).code if fmat else ""
	_check(shader_code.contains("uniform float floor_lattice") and shader_code.contains("= 0.35;"), "the shader declares floor_lattice with a 0.35 default")
	room.call("set_floor_lattice", 0.8)
	_check(absf(float(fmat.get_shader_parameter(&"floor_lattice")) - 0.8) < 0.001, "set_floor_lattice reaches the shared material")
	room.call("set_floor_lattice", 0.35)
	var ring := room.find_child("FightRing", true, false) as MeshInstance3D
	var rmat := ring.material_override as ShaderMaterial if ring else null
	var rbox := ring.get_aabb() if ring else AABB()
	_check(rmat != null and rmat.shader.resource_path.ends_with("void_door_glow.gdshader") and float(rmat.get_shader_parameter(&"glow_cap")) <= 0.6 and absf(rbox.size.x - 25.0) < 0.2,
		"the fight area's edge is a soft ring of light (capped brightness, no hard white) where the stone disc ended", "cap %s, width %.1f" % [str(rmat.get_shader_parameter(&"glow_cap")) if rmat else "-", rbox.size.x])
	var edges := 0
	for nm: String in ["StepEdge1", "StepEdge2"]:
		var se := room.find_child(nm, true, false) as MeshInstance3D
		if se and se.material_override is ShaderMaterial and float((se.material_override as ShaderMaterial).get_shader_parameter(&"glow_cap")) <= 0.6:
			edges += 1
	_check(edges == 2, "both boss-step tiers are edged with the same soft ring light")
	var floor_hit := player.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(5, 4, 5), Vector3(5, -4, 5), 1))
	_check(not floor_hit.is_empty() and absf((floor_hit["position"] as Vector3).y) < 0.05, "the floor is solid at height 0")
	# walls hold: a ray from the middle reaches a wall at the right distance on both axes
	var space := player.get_world_3d().direct_space_state
	var east := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(0, 1.5, 0.5), Vector3(40, 1.5, 0.5), 1))
	var north := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(3, 1.5, 0), Vector3(3, 1.5, 40), 1))
	_check(not east.is_empty() and not north.is_empty(), "the walls are solid east and north",
		"east at x=%.1f, north at z=%.1f" % [(east["position"] as Vector3).x if not east.is_empty() else -1.0, (north["position"] as Vector3).z if not north.is_empty() else -1.0])
	# the door
	var doors: Array = room.get("doors")
	_check(doors.size() == 1 and doors[0].target == "hub" and doors[0].spawn == "void_door", "the hall's door leads to the hub's glass door", "")
	var meta_ok: bool = room.has_meta(&"no_autosave") and str(room.get_meta(&"region_id")) == "voidroom"
	_check(meta_ok, "the hall carries no_autosave and its region id")
	var world_ids: PackedStringArray = points.call("region_ids")
	_check(not world_ids.has("voidroom") and bool(points.call("has_region", "voidroom")), "the hall answers the travel API but is not a region on the planet map")
	room.queue_free()
	current_scene = null
	await _frames(5)


# --- C: saves -----------------------------------------------------------------------------------------------------

func _part_c() -> void:
	var sm := root.get_node("SaveManager")
	var wp := root.get_node("Waypoints")
	var scratch := "user://vroom_test_saves/"
	DirAccess.make_dir_recursive_absolute(scratch)
	sm.set("save_dir", scratch)
	sm.set("autosave_enabled", true)
	sm.set("_last_auto_ms", -1000000)
	# 1) the void glass test scene, whose stand-in "player" glides past the garage's saved location
	var vg := (load(GLASS_TEST) as PackedScene).instantiate() as Node3D
	vg.set("auto_tour", false)
	root.add_child(vg)
	current_scene = vg
	(vg.get_node("PlayerProbe") as Node3D).global_position = Vector3(0.0, 1.0, 10.6)   # inside the garage's 8 m touch radius
	await _frames(40)
	wp.call("check_touch", "hub", Vector3(0.0, 1.0, 10.6))   # the same call the touch timer makes
	var touched := not (wp.get("_inside") as Dictionary).is_empty()
	sm.call("autosave_soon", "touched a saved location")
	await _frames(5)
	var files := DirAccess.get_files_at(scratch)
	_check(files.is_empty() and not bool(sm.call("autosave_allowed")), "the void glass test scene alone writes no save", "files %s, a touch happened: %s" % [str(files), str(touched)])
	vg.queue_free()
	current_scene = null
	await _frames(5)
	# 2) the hall
	var hall := (load(HALL) as PackedScene).instantiate() as Node3D
	root.add_child(hall)
	current_scene = hall
	await _frames(20)
	sm.set("_last_auto_ms", -1000000)
	sm.call("autosave_soon", "entered")
	sm.call("autosave_soon", "touched a saved location")
	sm.set("_since_auto", 99999.0)
	await _frames(5)
	files = DirAccess.get_files_at(scratch)
	_check(files.is_empty() and not bool(sm.call("autosave_allowed")), "the hall writes no autosave (timer, touch, arrival)", "files %s" % str(files))
	# control: the folder and the write path work (a direct autosave does write), so "no files" above means something
	sm.call("autosave", "control")
	files = DirAccess.get_files_at(scratch)
	_check(not files.is_empty(), "control: a direct autosave does write into the test folder", str(files))
	for f in files:
		DirAccess.remove_absolute(scratch + f)
	# a manual save is still allowed there
	var ok: bool = bool(sm.call("save_slot", "slot_1", "manual"))
	files = DirAccess.get_files_at(scratch)
	_check(ok and files.has("slot_1.json"), "a manual save in the hall still works", str(files))
	var info: Dictionary = sm.call("read_save", "slot_1")
	var saved_region := str(((info.get("data", {}) as Dictionary).get("player", {}) as Dictionary).get("region_id", ""))
	_check(saved_region == "voidroom", "that save says it was made in the void hall", saved_region)
	hall.queue_free()
	current_scene = null
	await _frames(5)
	for f in DirAccess.get_files_at(scratch):
		DirAccess.remove_absolute(scratch + f)
	sm.set("autosave_enabled", false)


# --- B: the hub and the doors --------------------------------------------------------------------------------------

func _part_b() -> void:
	var points: Script = load("res://planet_view/travel_points.gd")
	var hub := (load(HUB) as PackedScene).instantiate() as Node3D
	hub.set_meta(&"flora_density", 0.25)
	root.add_child(hub)
	current_scene = hub
	await _frames(150)
	var sm := root.get_node("SaveManager")
	_check(bool(sm.call("autosave_allowed")), "the hub still allows autosave (the guard is not a blanket off)")
	if OS.get_cmdline_user_args().has("--probe"):
		_probe_hub(hub)
	var door: VoidDoor = null
	for d in get_nodes_in_group(&"void_door"):
		door = d as VoidDoor
	_check(door != null and door.target == "voidroom" and door.is_inside_tree(), "the hub has the glass door", str(door.global_position) if door else "missing")
	if door == null:
		return
	var pos := door.global_position
	# clear of the Sparring Grounds' ring (and its cleared area), the gazebo, the garage, the clearing
	var sp := hub.get_node_or_null(^"sparring_grounds")
	var sp_c: Vector3 = sp.get("arena_centre") if sp else Vector3(9999, 0, 9999)
	var ring_d := Vector2(pos.x - sp_c.x, pos.z - sp_c.z).length()
	_check(ring_d > 15.6 + 4.0, "the door is clear of the sparring ring (ring 14.5, cleared area 15.6) by at least 4 m", "%.1f m from its centre" % ring_d)
	_check(ring_d < 40.0, "…and still close to the Sparring Grounds", "%.1f m" % ring_d)
	var gz := hub.find_child("gazebo_holotable", true, false) as Node3D
	var gz_d := Vector2(pos.x - gz.global_position.x, pos.z - gz.global_position.z).length() if gz else 999.0
	_check(gz_d > 20.0, "the door is clear of the gazebo", "%.1f m" % gz_d)
	var garage_d := Vector2(pos.x, pos.z).length()
	_check(garage_d > 30.0, "the door is clear of the garage", "%.1f m" % garage_d)
	# on the ground, and no standing plant within 3 m
	var spot_in_front := pos + door.global_transform.basis.z * 3.0
	var q := PhysicsRayQueryParameters3D.create(spot_in_front + Vector3.UP * 6.0, spot_in_front + Vector3.DOWN * 6.0, 1)
	var hit := door.get_world_3d().direct_space_state.intersect_ray(q)
	_check(not hit.is_empty() and absf((hit["position"] as Vector3).y - pos.y) < 0.6, "the door stands on the ground (its foot sinks 0.3 m; ground 3 m in front is within 0.6 m)", "door y %.2f, ground %s" % [pos.y, str((hit["position"] as Vector3).y) if not hit.is_empty() else "none"])
	var plants := 0
	for n: Node in hub.find_children("*", "MultiMeshInstance3D", true, false):
		if not ("data_file" in n):
			continue
		var mmi := n as MultiMeshInstance3D
		var mm := mmi.multimesh
		if mm == null or mm.instance_count == 0 or (mmi.global_transform.origin - pos).length() > 400.0:
			continue
		for i in mm.instance_count:
			var it := mm.get_instance_transform(i)
			var w := mmi.global_transform * it.origin
			if Vector2(w.x - pos.x, w.z - pos.z).length() < 3.5 and it.basis.get_scale().x > 0.01:
				plants += 1
	_check(plants == 0, "no plant stands within 3.5 m of the door", "%d" % plants)
	# the landing by the door is clear of the door's trigger
	var land: Transform3D = points.call("arrival_transform", "hub", "void_door")
	var land_d := Vector2(land.origin.x - pos.x, land.origin.z - pos.z).length()
	_check(land_d > 3.0 and land_d < 8.0, "the hub landing is 3 to 8 m from the door", "%.1f m" % land_d)

	# walk in: the player steps into the opening (the real trigger), the portal runs, the hall starts
	var player := hub.get_node("Player") as CharacterBody3D
	var ros: Node = root.get_node("CharacterRoster")
	var who_before := str(ros.get("active_uid")) if ros.get("active_uid") != null else ""
	var front := door.global_transform.basis.z   # the opening faces +Z
	player.global_position = pos + front * 3.0 + Vector3.UP * 0.4
	await _frames(40)
	var d_before := door.used
	player.global_position = pos + front * 0.1 + Vector3.UP * 0.1
	await _frames(20)
	var went := door.used > d_before or bool(load("res://scripts/travel/anima_travel.gd").call("is_busy"))
	_check(went, "stepping into the door starts the portal", "used %d" % door.used)
	var done := await _wait_portal(90.0)
	_check(done, "the portal finished")
	await _frames(60)
	var hall := current_scene
	var is_hall := false
	if hall and hall.get_script():
		is_hall = str(hall.get_script().resource_path).ends_with("void_room.gd")
	_check(is_hall, "the scene is now the void hall", str(hall.name) if hall else "none")
	if not is_hall:
		return
	var pl2 := hall.get_node("Player") as CharacterBody3D
	var arr: Transform3D = points.call("arrival_transform", "voidroom")
	var flat := Vector2(pl2.global_position.x, pl2.global_position.z).distance_to(Vector2(arr.origin.x, arr.origin.z))
	_check(flat < 1.5 and absf(pl2.global_position.y) < 0.4, "the player landed on the fight floor", "at %s" % str(pl2.global_position))
	var who_after := str(ros.get("active_uid")) if ros.get("active_uid") != null else ""
	_check(who_before == who_after, "same character after the trip", who_after)
	_check(not sm.call("autosave_allowed"), "no autosave in the hall after arriving by the portal")
	# back out: the hall's door
	var back: VoidDoor = (hall.get("doors") as Array)[0]
	await _frames(80)   # the door arms itself after a moment
	var out_front := back.global_transform.basis.z
	pl2.global_position = back.global_position + out_front * 0.1 + Vector3.UP * 0.1
	await _frames(20)
	done = await _wait_portal(90.0)
	_check(done, "the return portal finished")
	await _frames(90)
	var hub2 := current_scene
	_check(hub2 != null and hub2.scene_file_path == HUB, "the scene is the hub again", hub2.scene_file_path if hub2 else "none")
	if hub2 == null:
		return
	var pl3 := hub2.get_node("Player") as CharacterBody3D
	var door2: VoidDoor = null
	for d in get_nodes_in_group(&"void_door"):
		door2 = d as VoidDoor
	var near := Vector2(pl3.global_position.x - door2.global_position.x, pl3.global_position.z - door2.global_position.z).length() if door2 else 999.0
	_check(near > 3.0 and near < 8.0, "the player is back by the outside door, not inside its trigger", "%.1f m from it" % near)
	_check(door2 != null and door2.used == 0, "the outside door did not fire again on return")
	var who_back := str(ros.get("active_uid")) if ros.get("active_uid") != null else ""
	_check(who_before == who_back, "same character after coming back", who_back)



## Diagnostics only (run with -- --probe): terrain heights and standing plants around the Sparring Grounds, to pick the door spot.
func _probe_hub(hub: Node) -> void:
	var t := hub.find_child("Terrain3D", true, false)
	var data: Object = t.get("data")
	for x in range(-8, 44, 4):
		var row := ""
		for z in range(46, 98, 4):
			row += "%6.1f" % float(data.call("get_height", Vector3(x, 0, z)))
		print("PROBE heights x=%d (z 46..94 step 4): %s" % [x, row])
	var pts: Array[Vector3] = []
	for x in range(6, 36, 4):
		for z in range(52, 92, 4):
			pts.append(Vector3(x, 0, z))
	var counts: Dictionary = {}
	for c in pts:
		counts[c] = 0
	for n: Node in hub.find_children("*", "MultiMeshInstance3D", true, false):
		if not ("data_file" in n):
			continue
		var mmi := n as MultiMeshInstance3D
		var mm := mmi.multimesh
		if mm == null or mm.instance_count == 0 or (mmi.global_transform.origin - Vector3(15, 0, 70)).length() > 400.0:
			continue
		for i in mm.instance_count:
			var it := mm.get_instance_transform(i)
			var w := mmi.global_transform * it.origin
			if it.basis.get_scale().x < 0.01:
				continue
			for c in pts:
				if Vector2(w.x - c.x, w.z - c.z).length() < 6.0:
					counts[c] += 1
	for x in range(6, 36, 4):
		var row := ""
		for z in range(52, 92, 4):
			row += "%5d" % int(counts[Vector3(x, 0, z)])
		print("PROBE plants within 6 m, x=%d (z 52..88 step 4): %s" % [x, row])
