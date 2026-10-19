extends SceneTree
## Main-scene load test (assembly, Oct 11, 2026).
##   godot --headless --debug --path <project> --script res://tests/test_scene_load.gd [-- --preview]
## 1) catches every engine error and warning (a Logger), 2) compiles every script under res://scripts,
## res://life, res://tests and res://tools, 3) loads and runs res://scenes/hub/hub_main.tscn for 4 seconds,
## 4) checks the wiring (player, life director, triggers, animators, flora, lights), 5) prints TEST lines and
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
	if player:
		_check("player stands on the floor after 2 s", player.is_on_floor() and absf(player.global_position.y) < 0.2,
			"y %.3f on_floor %s" % [player.global_position.y, player.is_on_floor()])
	var ld := hub.get_node_or_null(^"Life/LifeDirector")
	_check("life director wired triggers", ld != null and int(ld.get("triggers_made")) >= 8, "triggers %s" % (ld.get("triggers_made") if ld else "-"))
	_check("station animators", ld != null and int(ld.get("animators_made")) >= 4, "animators %s" % (ld.get("animators_made") if ld else "-"))
	_check("terminal heartbeat", ld != null and int(ld.get("heartbeats_made")) >= 1)
	var zones := get_nodes_in_group(&"reactors")
	_check("react zones present", zones.size() >= 9, "%d zones" % zones.size())
	var pets := hub.get_node_or_null(^"Life/Pets")
	_check("three pets", pets != null and pets.get_child_count() == 3)
	var beds := root.find_children("prop_pet_bed*", "Node3D", true, false)
	_check("pet beds", beds.size() >= 2, "%d" % beds.size())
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
	var map: RID = (hub as Node3D).get_world_3d().navigation_map
	var path := NavigationServer3D.map_get_path(map, Vector3(-4.0, 0.0, 3.0), Vector3(-8.0, 4.0, -10.0), true)
	var end_ok := path.size() > 1 and path[path.size() - 1].distance_to(Vector3(-8.0, 4.0, -10.0)) < 0.8
	var into_pit := NavigationServer3D.map_get_path(map, Vector3(-4.0, 0.0, 9.0), Vector3(2.5, -0.9, 3.5), true)
	var pit_ok := into_pit.size() > 1 and into_pit[into_pit.size() - 1].distance_to(Vector3(2.5, -0.9, 3.5)) < 0.8
	_check("navigation: ground floor -> loft (pets can follow you up) and into the pit", end_ok and pit_ok,
		"loft path %d points ends %s; pit path ends %s" % [path.size(), str(path[path.size() - 1].snapped(Vector3.ONE * 0.01)) if path.size() > 0 else "-",
		str(into_pit[into_pit.size() - 1].snapped(Vector3.ONE * 0.01)) if into_pit.size() > 0 else "-"])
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
