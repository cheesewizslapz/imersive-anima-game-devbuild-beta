extends SceneTree
## Map test (Oct 11, 2026; v2 by the map helper): M opens the hub map, and every fast-travel place puts the player
## on the ground; then the map's TRAVEL buttons go to Sefarrun, Skyspine and the Hollowmaw and home again, and in
## each region the map opens with its own picture and places and every place lands on the ground.
##   godot --headless --debug --fixed-fps 60 --path <project> --script res://tests/test_map.gd
## Checks: the map is in the hub with its picture and places; M opens it (walking off) and closes it (walking
## back on); each place lands the player within 1.5 m of the spot, standing on a floor, at the ground's height;
## no script errors or warnings from our files.

const SCENE := "res://scenes/hub/hub_main.tscn"


class Catcher extends Logger:
	var ours: PackedStringArray = PackedStringArray()

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if file.begins_with("res://") or code.contains("res://") or rationale.contains("res://") or error_type == ERROR_TYPE_SCRIPT:
			if rationale.contains("will not work on export") or code.contains("will not work on export"):
				return   # Image.load_from_file on a res:// picture: fine when the game runs from its folder
			var kind := "WARNING" if error_type == ERROR_TYPE_WARNING else "ERROR"
			ours.append("%s %s:%d %s %s" % [kind, file, line, code, rationale])

	func _log_message(_message: String, _error: bool) -> void:
		pass


var catcher: Catcher = Catcher.new()
var hub: Node3D
var player: CharacterBody3D
var fails: int = 0
var checks: int = 0
var t0: int = 0


func _initialize() -> void:
	OS.add_logger(catcher)
	t0 = Time.get_ticks_msec()
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	checks += 1
	if not ok:
		fails += 1
	print("MAP %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _frames(n: int) -> void:
	for _i in n:
		await physics_frame


func _key(k: Key) -> void:
	var ev := InputEventKey.new()
	ev.keycode = k
	ev.physical_keycode = k
	ev.pressed = true
	root.push_input(ev)
	await process_frame
	var up := InputEventKey.new()
	up.keycode = k
	up.physical_keycode = k
	up.pressed = false
	root.push_input(up)
	await process_frame


func _run() -> void:
	await process_frame
	var ps: PackedScene = load(SCENE)
	hub = ps.instantiate() as Node3D
	hub.set_meta(&"flora_density", 0.25)
	root.add_child(hub)
	current_scene = hub
	player = hub.get_node("Player") as CharacterBody3D
	await _frames(90)
	var map: Node = null
	for c: Node in hub.get_children():
		var s: Script = c.get_script()
		if s and s.resource_path.ends_with("world_map_ui.gd"):
			map = c
	_check(map != null, "the map is in the hub")
	if map == null:
		_finish()
		return
	var places: Array = map.get("places")
	var waited_load := 0
	while not bool(map.call("is_loaded")) and waited_load < 600:
		await process_frame
		waited_load += 1
	var tex: Texture2D = map.get("map_tex")
	_check(places.size() >= 8, "places loaded", "%d places, %d names" % [places.size(), (map.get("labels") as Array).size()])
	_check(tex != null and tex.get_width() == int(map.get("map_px")) and tex.get_width() >= 4096, "map picture loaded (off the main thread)", "%s after %d frames" % [str(tex.get_size()) if tex else "none", waited_load])
	_check(map.get("near_tex") != null, "the close-up picture of the garage loaded")
	_check(map.get("hud") != null and map.get("terrain") != null, "found the hud and the terrain")
	_check(not map.is_processing() and not map.is_physics_processing(), "the closed map does no work per frame")
	await _key(KEY_M)
	_check(bool(map.call("is_open")), "M opens the map")
	_check(not bool(player.get("controls_enabled")), "walking is off while the map is open")
	await _key(KEY_M)
	_check(not bool(map.call("is_open")), "M closes it again")
	_check(bool(player.get("controls_enabled")), "walking is back on")
	await _key(KEY_T)
	_check(bool(map.call("is_open")), "T opens it too")
	_check(int(map.call("live_dot_count")) > 0, "live dots for the giant, beasts, herds and people", "%d" % int(map.call("live_dot_count")))
	_check(int(map.call("zoom_tier")) == 0, "opens zoomed out (tier 0)")
	map.set("_zoom", float(map.call("_min_zoom")) * 8.0)
	_check(int(map.call("zoom_tier")) == 2, "zoomed in shows the small places (tier 2)")
	var tl: VBoxContainer = map.get("_travel_list")
	_check(tl != null and tl.get_child_count() == 4 and (tl.get_child(0) as Button).disabled, "TRAVEL lists the hub and the 3 regions, the hub marked as here", "%d" % (tl.get_child_count() if tl else 0))
	await _key(KEY_ESCAPE)
	_check(not bool(map.call("is_open")), "Esc closes it")
	for i in places.size():
		var p: Dictionary = places[i]
		var name_s := String(p.get("name", "?"))
		var x := float(p["x"])
		var z := float(p["z"])
		var interior := bool(p.get("interior", false))
		var start := Time.get_ticks_msec()
		map.call("_travel", i)
		await _frames(20)
		var waited := 0
		while float(map.get("_hold_time")) >= 0.0 and waited < 400:
			await physics_frame
			waited += 1
		var held_ms := Time.get_ticks_msec() - start
		await _frames(60)   # one second of normal walking physics after the hold lets go
		var pos := player.global_position
		var dxz := Vector2(pos.x - x, pos.z - z).length()
		var ground := float(p.get("y", 0.0)) if interior else float(map.call("_terrain_height", x, z))
		var dy := pos.y - ground
		var ok := dxz < 1.5 and player.is_on_floor() and absf(dy) < 0.6 and bool(player.get("controls_enabled"))
		var map_y := "" if interior else "  (map file said %.2f)" % float(p.get("ground_y", NAN))
		_check(ok, "fast travel %d: %s" % [i + 1, name_s], "at (%.1f, %.2f, %.1f), %.2f m off the spot, %.2f m above ground %.2f%s, on floor %s, hold %d ms" % [pos.x, pos.y, pos.z, dxz, dy, ground, map_y, player.is_on_floor(), held_ms])
	await _regions()
	_check(catcher.ours.is_empty(), "no script errors or warnings from our files", "%d" % catcher.ours.size())
	for e: String in catcher.ours.slice(0, 12):
		print("MAP   ", e)
	_finish()


## The map in a scene: the CanvasLayer running world_map_ui.gd among its children.
func _map_in(scene: Node) -> Node:
	if scene == null:
		return null
	for c: Node in scene.get_children():
		var s: Script = c.get_script()
		if s and s.resource_path.ends_with("world_map_ui.gd"):
			return c
	return null


## Press the map's TRAVEL button for a region and follow the portal; returns the new scene (null on failure).
func _travel_button(map: Node, region: String) -> Node:
	await _key(KEY_M)
	var tl: VBoxContainer = map.get("_travel_list")
	var btn: Button = null
	for b: Node in tl.get_children():
		if str(b.get_meta(&"region_id", "")) == region:
			btn = b as Button
	if btn == null or btn.disabled:
		return null
	btn.pressed.emit()
	await process_frame
	var portal: Node = AnimaTravel.portal
	_check(portal != null and not bool(map.call("is_open")), "TRAVEL %s: the button starts the portal and closes the map" % region)
	var waited := 0
	while portal != null and is_instance_valid(portal) and waited < 3000:
		await process_frame
		waited += 1
	await _frames(30)
	return current_scene


func _regions() -> void:
	var map: Node = _map_in(hub)
	for region: String in ["nile", "skyspine", "hollowmaw"]:
		var shell: Node = await _travel_button(map, region)
		_check(shell != null and str(shell.get_meta(&"region_id", "")) == region, "TRAVEL %s: arrived" % region, shell.scene_file_path if shell else "none")
		if shell == null:
			return
		map = _map_in(shell)
		_check(map != null and str(map.get("region_id")) == region, "%s: the region has its map" % region)
		if map == null:
			return
		var w := 0
		while not bool(map.call("is_loaded")) and w < 600:
			await process_frame
			w += 1
		player = shell.get_node("Player") as CharacterBody3D
		var settle := 0
		while float(map.call("_terrain_height", player.global_position.x, player.global_position.z)) != float(map.call("_terrain_height", player.global_position.x, player.global_position.z)) and settle < 300:
			await physics_frame
			settle += 1
		await _frames(60)
		var places: Array = map.get("places")
		var tex: Texture2D = map.get("map_tex")
		_check(places.size() >= 6 and tex != null and (map.get("labels") as Array).size() >= 6, "%s: picture, places and names loaded" % region, "%d places, %s" % [places.size(), str(tex.get_size()) if tex else "no picture"])
		await _key(KEY_M)
		_check(bool(map.call("is_open")) and not bool(player.get("controls_enabled")), "%s: M opens the map" % region)
		var tl: VBoxContainer = map.get("_travel_list")
		var here_ok := false
		for b: Node in tl.get_children():
			if str(b.get_meta(&"region_id", "")) == region:
				here_ok = (b as Button).disabled
		_check(here_ok, "%s: TRAVEL marks this region as here" % region)
		await _key(KEY_M)
		for i in places.size():
			await _jump(map, i, region)
	var home: Node = await _travel_button(map, "hub")
	_check(home != null and str(home.scene_file_path) == SCENE, "TRAVEL hub: home again", home.scene_file_path if home else "none")


func _jump(map: Node, i: int, tag: String) -> void:
	var p: Dictionary = (map.get("places") as Array)[i]
	var x := float(p["x"])
	var z := float(p["z"])
	var start := Time.get_ticks_msec()
	map.call("_travel", i)
	await _frames(20)
	var waited := 0
	while float(map.get("_hold_time")) >= 0.0 and waited < 400:
		await physics_frame
		waited += 1
	await _frames(60)
	var pos := player.global_position
	var dxz := Vector2(pos.x - x, pos.z - z).length()
	var ground := float(p.get("y", 0.0)) if bool(p.get("interior", false)) else float(map.call("_terrain_height", x, z))
	var dy := pos.y - ground
	var ok := dxz < 1.5 and player.is_on_floor() and absf(dy) < 0.6 and bool(player.get("controls_enabled"))
	_check(ok, "%s fast travel %d: %s" % [tag, i + 1, String(p.get("name", "?"))], "at (%.1f, %.2f, %.1f), %.2f m off, %.2f m above ground %.2f, on floor %s, hold %d ms" % [pos.x, pos.y, pos.z, dxz, dy, ground, player.is_on_floor(), Time.get_ticks_msec() - start])


func _finish() -> void:
	print("MAP %d/%d checks passed in %.1f s (real time); RESULT %s" % [checks - fails, checks, (Time.get_ticks_msec() - t0) / 1000.0, "PASS" if fails == 0 else "FAIL"])
	quit(0 if fails == 0 else 1)
