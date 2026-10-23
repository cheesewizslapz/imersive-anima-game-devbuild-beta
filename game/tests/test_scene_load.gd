extends SceneTree
## Main-scene load test (assembly, Oct 11, 2026).
##   godot --headless --debug --path <project> --script res://tests/test_scene_load.gd [-- --preview]
## 1) catches every engine error and warning (a Logger), 2) compiles every script under res://scripts,
## res://life, res://tests and res://tools, 3) loads and runs res://scenes/hub/hub_main.tscn for 4 seconds,
## 4) checks the wiring (player on Terrain3D at the clearing spawn; build-1-40 A1: no garage features left and the
## old garage pad has ground; flora, lights, night life), 5) prints TEST lines and
## exits 0 when there were no script errors or warnings and every check passed.

const SCENE := "res://scenes/hub/hub_main.tscn"


class Catcher extends Logger:
	var ours: PackedStringArray = PackedStringArray()
	var engine: PackedStringArray = PackedStringArray()

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		var kind := "WARNING" if error_type == ERROR_TYPE_WARNING else ("SCRIPT ERROR" if error_type == ERROR_TYPE_SCRIPT else "ERROR")
		var text := "%s %s:%d %s %s" % [kind, file, line, code, rationale]
		if file.begins_with("res://") or code.contains("res://") or rationale.contains("res://") or error_type == ERROR_TYPE_SCRIPT:
			ours.append(text)
		else:
			engine.append(text)

	func _log_message(_message: String, _error: bool) -> void:
		pass


var catcher: Catcher = Catcher.new()
var checks: Array[Array] = []


func _initialize() -> void:
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(name: String, ok: bool, note: String = "") -> void:
	checks.append([name, ok, note])


func _run() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	var fails := PackedStringArray()
	var scripts := PackedStringArray()
	for d: String in ["res://scripts", "res://life", "res://tests", "res://tools"]:
		scripts.append_array(_scripts_under(d))
	for path: String in scripts:
		var s: Script = load(path)
		if s == null:
			fails.append(path)
	_check("all %d scripts compile" % scripts.size(), fails.is_empty(), str(fails))
	var ps: PackedScene = load(SCENE)
	_check("main scene loads", ps != null)
	if ps == null:
		_finish(t0)
		return
	var hub := ps.instantiate()
	if "--preview" in OS.get_cmdline_user_args():
		hub.set_meta(&"flora_density", 0.25)
	var t_inst := Time.get_ticks_msec()
	root.add_child(hub)
	var t_ready := Time.get_ticks_msec() - t_inst
	for _i in 240:
		await physics_frame
	await process_frame
	var player := hub.get_node_or_null(^"Player") as CharacterBody3D
	_check("player exists, in group player, on layer 2", player != null and player.is_in_group(&"player") and player.collision_layer == 2,
		"layer %d" % (player.collision_layer if player else -1))
	var t3d_node := hub.get_node_or_null(^"Terrain/Terrain3D")
	if player:
		# build-1-40 A1: the default (non-campaign) spawn is the old clearing centre (0, 0, 26), on Terrain3D
		var pp := player.global_position
		var under := _ray_down(hub as Node3D, pp + Vector3.UP * 0.5, 3.0, [player.get_rid()])
		_check("player stands on Terrain3D at the clearing spawn after 2 s", player.is_on_floor() and absf(pp.y) < 0.2
			and Vector2(pp.x, pp.z).distance_to(Vector2(0.0, 26.0)) < 1.5 and _is_terrain(under, t3d_node),
			"at %s on_floor %s, ground under: %s" % [str(pp.snapped(Vector3.ONE * 0.01)), player.is_on_floor(),
			str(under.get("collider")) if not under.is_empty() else "nothing"])
	# build-1-40 A1 (2026-10-19, Tyler): the garage hub and its system features are gone from the world
	var left := PackedStringArray()
	if hub.get_node_or_null(^"Garage"):
		left.append("Garage")
	for nm: String in ["gazebo_holotable", "HolotableTravel", "sparring_grounds", "NightLights", "DoorTrigger", "Pets", "Bots"]:
		if hub.find_child(nm, true, false):
			left.append(nm)
	if not get_nodes_in_group(&"void_door").is_empty():
		left.append("void_door")
	if _has_script_node(root, "echo_follower.gd"):
		left.append("echo_follower")
	if not root.find_children("*", "NavigationRegion3D", true, false).is_empty():
		left.append("NavigationRegion3D")
	_check("no garage, gazebo, holotable travel, sparring grounds, void door, Echo follower or garage navmesh", left.is_empty(), str(left))
	var hole_filled := int(hub.get_meta(&"garage_hole_filled", -1))
	var data0: Object = t3d_node.get("data") if t3d_node else null
	var pad_hole := bool(data0.call("get_control_hole", Vector3(0.0, 0.0, 0.0))) if data0 else true
	var pad := _ray_down(hub as Node3D, Vector3(0.0, 6.0, 0.0), 12.0, [])
	var pad_ok := _is_terrain(pad, t3d_node) and absf((pad["position"] as Vector3).y) < 0.2
	_check("the old garage pad has ground (hole filled in memory, terrain collision at y 0)", not pad_hole and pad_ok,
		"filled %d vertices, hole at origin %s, ray hit %s" % [hole_filled, pad_hole, str(pad.get("position", "nothing"))])
	var ld := hub.get_node_or_null(^"Life/LifeDirector")
	_check("life director present", ld != null)
	var dn := get_first_node_in_group(&"day_night")
	_check("day/night controller", dn != null)
	var drivers := root.find_children("*", "ShaderGlobalsDriver", true, false)
	_check("one shader globals driver", drivers.size() == 1, "%d" % drivers.size())
	var chunks := root.find_children("*", "FloraChunk", true, false)
	var with_mesh := 0
	var with_rows := 0
	for c: Node in chunks:
		if (c as FloraChunk).plant_mesh != null:
			with_mesh += 1
		if (c as FloraChunk).instance_total > 0:
			with_rows += 1
	_check("flora chunks have meshes", chunks.size() > 100 and with_mesh == chunks.size(), "%d chunks, %d with mesh" % [chunks.size(), with_mesh])
	_check("flora chunks found their rows", with_rows > chunks.size() * 0.9, "%d of %d (plants built %d)" % [with_rows, chunks.size(), FloraChunk.built_count])
	var omni := root.find_children("*", "OmniLight3D", true, false)
	var shadowed := 0
	for o: Node in omni:
		if (o as OmniLight3D).shadow_enabled:
			shadowed += 1
	_check("shadowed omni lights <= 6", shadowed <= 6, "%d lights, %d shadowed" % [omni.size(), shadowed])
	var t3d := hub.get_node_or_null(^"Terrain/Terrain3D")
	if t3d:
		var data: Object = t3d.get("data")
		var h: float = data.call("get_height", Vector3(0, 0, 26)) if data else NAN
		_check("terrain loaded (clearing at 0 m)", absf(h) < 0.01, "h %.3f regions %d" % [h, int(data.call("get_region_count")) if data else 0])
	var sun := hub.get_node_or_null(^"Sky/Sun") as DirectionalLight3D
	_check("sun: shadows, 4 splits, ~150 m", sun != null and sun.shadow_enabled and sun.directional_shadow_mode == DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS and absf(sun.directional_shadow_max_distance - 150.0) < 1.0)
	_check("every node has a finite position (nothing placed on missing ground)", _bad_transforms(hub).is_empty(), str(_bad_transforms(hub).slice(0, 4)))
	# night: the crawlers come out at their spawn spots, all at real positions
	if dn and dn.has_method("snap_to"):
		dn.call("snap_to", 1.0)
	for _i in 600:
		await process_frame
	var nl := hub.get_node_or_null(^"Life/NightLife")
	var crawlers := int(nl.call("active_count")) if nl else 0
	_check("night: crawlers come out, all at finite positions", crawlers > 0 and _bad_transforms(hub).is_empty(),
		"%d crawlers out; bad %s" % [crawlers, str(_bad_transforms(hub).slice(0, 4))])
	if dn and dn.has_method("snap_to"):
		dn.call("snap_to", 0.0)
	print("TEST scene ready in %d ms, %d nodes" % [t_ready, _count(hub)])
	hub.queue_free()
	await process_frame
	_finish(t0)


func _finish(t0: int) -> void:
	var passed := 0
	for c: Array in checks:
		if c[1]:
			passed += 1
		print("TEST %s  %s  %s" % ["PASS" if c[1] else "FAIL", c[0], c[2]])
	print("TEST script/engine problems from res:// (errors and warnings): %d" % catcher.ours.size())
	for p: String in catcher.ours:
		print("TEST   ", p)
	print("TEST other engine messages (not from our files): %d" % catcher.engine.size())
	for p: String in catcher.engine.slice(0, 12):
		print("TEST   (engine) ", p)
	var ok := passed == checks.size() and catcher.ours.is_empty()
	print("TEST %d/%d checks passed in %.1f s; RESULT %s" % [passed, checks.size(), float(Time.get_ticks_msec() - t0) / 1000.0, "PASS" if ok else "FAIL"])
	quit(0 if ok else 1)


func _scripts_under(dir_path: String) -> PackedStringArray:
	var out := PackedStringArray()
	var d := DirAccess.open(dir_path)
	if d == null:
		return out
	for f: String in d.get_files():
		if f.ends_with(".gd"):
			out.append(dir_path.path_join(f))
	for sub: String in d.get_directories():
		out.append_array(_scripts_under(dir_path.path_join(sub)))
	return out


## First physics hit straight down from `from` (world layer 1), or {} when there is none.
func _ray_down(hub: Node3D, from: Vector3, length: float, exclude: Array[RID]) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * length, 1, exclude)
	return hub.get_world_3d().direct_space_state.intersect_ray(q)


## True when a ray hit is the Terrain3D collision (the body carries the Terrain3D node, or a child of it).
func _is_terrain(hit: Dictionary, t3d: Node) -> bool:
	if hit.is_empty() or t3d == null:
		return false
	var c: Object = hit.get("collider")
	return c == t3d or (c is Node and t3d.is_ancestor_of(c as Node))


## True when any node under `n` runs a script whose file name is `file`.
func _has_script_node(n: Node, file: String) -> bool:
	var s: Script = n.get_script() as Script
	if s and s.resource_path.get_file() == file:
		return true
	for k: Node in n.get_children():
		if _has_script_node(k, file):
			return true
	return false


## Paths of 3D nodes whose global position is not a real number (NaN or infinite).
func _bad_transforms(n: Node) -> PackedStringArray:
	var out := PackedStringArray()
	if n is Node3D and not (n as Node3D).global_transform.is_finite():
		out.append(str(n.get_path()))
	for k: Node in n.get_children():
		out.append_array(_bad_transforms(k))
	return out


func _count(n: Node) -> int:
	var c := 1
	for k: Node in n.get_children():
		c += _count(k)
	return c
