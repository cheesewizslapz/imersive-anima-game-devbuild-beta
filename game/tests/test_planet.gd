extends SceneTree
## Planet view test (planet_map helper, Oct 11, 2026): the M map's planet view, in the real hub and in Sefarrun.
##   godot --headless --debug --fixed-fps 60 --path <project> --script res://tests/test_planet.gd
## Checks: a wheel notch out that only reaches the whole region stays on it, one more opens the planet view; the
## planet picture and planet.json load; a pin for every region of AnimaTravelPoints.list_regions() at its lat /
## long, the hub's pin is yours and pulses; a route from you to every other region with its distance; hovering and
## clicking pins calls the travel function (a stub: nothing travels); a wheel in on Sefarrun's pin gives a closer
## look at its map picture with a TRAVEL button (the stub again) and wheeling out goes back to the planet; wheeling
## in off the pins, clicking your own pin, PLANET VIEW and P all lead back to the whole region map; worlds still to
## come show but don't open; Esc closes the map from the planet and M reopens it on the region; closed, neither the
## map nor the planet view does work per frame; then one real trip from a planet pin (the portal) to Sefarrun,
## whose planet view puts you on Sefarrun's pin and looks closer at the hub's map; no script errors or warnings
## from the planet files. Mouse input goes through the viewport like a real mouse.
## Pictures instead: xvfb-run godot --rendering-driver vulkan --resolution 640x360 --path <project>
##   --script res://tests/test_planet.gd -- --shots <folder>   (the map on its own, laid out at 1280x720)

const SCENE := "res://scenes/hub/hub_main.tscn"


class Catcher extends Logger:
	const OURS := ["scripts/map/planet_view.gd", "scripts/world_map_ui.gd", "tests/test_planet.gd", "data/map/planet.json"]
	var ours: PackedStringArray = PackedStringArray()
	var others: int = 0

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if rationale.contains("will not work on export") or code.contains("will not work on export"):
			return   # Image.load_from_file on a res:// picture: fine when the game runs from its folder
		var text := "%s %s:%d %s %s" % ["WARNING" if error_type == ERROR_TYPE_WARNING else "ERROR", file, line, code, rationale]
		for f: String in OURS:
			if file.contains(f) or code.contains(f) or rationale.contains(f):
				ours.append(text)
				return
		if file.begins_with("res://") or error_type == ERROR_TYPE_SCRIPT:
			others += 1

	func _log_message(_message: String, _error: bool) -> void:
		pass


var catcher: Catcher = Catcher.new()
var hub: Node3D
var fails: int = 0
var checks: int = 0
var t0: int = 0
var stub_calls: PackedStringArray = PackedStringArray()


func _initialize() -> void:
	t0 = Time.get_ticks_msec()
	var args := OS.get_cmdline_user_args()
	if args.has("--shots"):
		_shots.call_deferred(args[args.find("--shots") + 1] if args.find("--shots") + 1 < args.size() else "/tmp")
		return
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	checks += 1
	if not ok:
		fails += 1
	print("PLANET %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _frames(n: int) -> void:
	for _i in n:
		await process_frame


## Wait (frames, up to max_ms of real time) until cond is true. True if it came true.
func _until(cond: Callable, max_ms: int = 8000) -> bool:
	var start := Time.get_ticks_msec()
	while not bool(cond.call()):
		if Time.get_ticks_msec() - start > max_ms:
			return false
		await process_frame
	return true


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


func _move(at: Vector2) -> void:
	var ev := InputEventMouseMotion.new()
	ev.position = at
	ev.global_position = at
	root.push_input(ev)


func _button_event(at: Vector2, button: MouseButton, pressed: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	ev.pressed = pressed
	ev.position = at
	ev.global_position = at
	root.push_input(ev)


func _click(at: Vector2) -> void:
	_move(at)
	await process_frame
	_button_event(at, MOUSE_BUTTON_LEFT, true)
	await process_frame
	_button_event(at, MOUSE_BUTTON_LEFT, false)
	await process_frame


func _wheel(at: Vector2, up: bool) -> void:
	var b := MOUSE_BUTTON_WHEEL_UP if up else MOUSE_BUTTON_WHEEL_DOWN
	_move(at)
	await process_frame
	_button_event(at, b, true)
	await process_frame
	_button_event(at, b, false)
	await process_frame


## A pin's point in viewport coordinates (where a real mouse would click it).
func _pin_at(pv: Control, id: String) -> Vector2:
	var local: Vector2 = pv.call("pin_screen", id)
	return pv.get_global_transform_with_canvas() * local


func _map_in(scene: Node) -> Node:
	if scene == null:
		return null
	for c: Node in scene.get_children():
		var s: Script = c.get_script()
		if s and s.resource_path.ends_with("world_map_ui.gd"):
			return c
	return null


func _view_centre(map: Node) -> Vector2:
	return (map.get("_view") as Control).get_global_rect().get_center()


func _settled(pv: Control) -> bool:
	return not bool(pv.call("is_animating"))


func _run() -> void:
	root.size = Vector2i(1920, 1080)   # a headless window starts at 64 x 64: give the map a real screen to lay out on
	await process_frame
	var ps: PackedScene = load(SCENE)
	hub = ps.instantiate() as Node3D
	hub.set_meta(&"flora_density", 0.25)
	root.add_child(hub)
	current_scene = hub
	await _frames(90)
	var map: Node = _map_in(hub)
	_check(map != null, "the map is in the hub")
	if map == null:
		_finish()
		return
	await _until(func() -> bool: return bool(map.call("is_loaded")), 20000)
	_check(map.get("map_tex") != null and map.call("planet_view") == null, "hub map picture loaded; no planet view made until it is used")
	await _key(KEY_M)
	_check(bool(map.call("is_open")) and not bool(map.call("is_planet")), "M opens the map on the region")
	var btn: Button = map.get("_planet_btn")
	_check(btn != null and btn.is_visible_in_tree() and btn.text.contains("PLANET"), "the side panel has a PLANET VIEW button", btn.text if btn else "none")

	# --- zoom out: a notch that only reaches the whole region stays there, one more shows the planet
	var mz := float(map.call("_min_zoom"))
	map.set("_zoom", mz * 1.2)
	await _wheel(_view_centre(map), false)
	_check(not bool(map.call("is_planet")) and absf(float(map.get("_zoom")) - mz) < 0.0001, "a notch out to the whole region stays on the region map", "zoom %.4f, whole region %.4f" % [float(map.get("_zoom")), mz])
	await _wheel(_view_centre(map), false)
	var pv: Control = map.call("planet_view")
	_check(bool(map.call("is_planet")) and pv != null and pv.visible and not (map.get("_view") as Control).visible, "one more notch out opens the planet view (the region picture hides)")
	if pv == null:
		_finish()
		return
	_check(bool(pv.call("is_animating")) and str(pv.call("focus_id")) == "hub", "it opens by flying out of your pin (the hub)", "focus '%s'" % str(pv.call("focus_id")))
	var loaded: bool = await _until(func() -> bool: return bool(pv.call("texture_loaded")) and _settled(pv), 20000)
	var tex: Texture2D = pv.get("_tex")
	_check(loaded and tex != null and tex.get_width() == 4096 and tex.get_height() == 2048, "the planet picture loaded (the travel screen's 4096 x 2048 map)", str(tex.get_size()) if tex else "none")
	_check(str(pv.call("view_mode")) == "planet" and str(pv.call("focus_id")) == "", "settled on the whole planet")
	_check(btn.text.contains("REGION"), "the button now says back to the region map", btn.text)

	# --- data and pins
	var data: Dictionary = pv.get("data")
	var worlds: PackedStringArray = pv.call("world_ids")
	var future := 0
	for w: Dictionary in pv.get("worlds"):
		if not bool(w.get("enabled", false)):
			future += 1
	_check(data.has("planets") and worlds.size() >= 2 and worlds[0] == "anima" and future >= 1, "planet.json: the planet and the worlds still to come", "%s, %d not open yet" % [str(worlds), future])
	var want := PackedStringArray()
	for r: Dictionary in AnimaTravelPoints.list_regions():
		want.append(str(r["id"]))
	var got: PackedStringArray = pv.call("pin_ids")
	var same := got.size() == want.size()
	for id: String in want:
		same = same and got.has(id)
	_check(same and got.size() == 4, "a pin for every region in AnimaTravelPoints.list_regions()", "%s vs %s" % [str(got), str(want)])
	var rect: Rect2 = pv.call("_map_rect")
	var placed := true
	var worst := 0.0
	for r: Dictionary in AnimaTravelPoints.list_regions():
		var id := str(r["id"])
		var uv: Vector2 = pv.call("lat_lon_to_uv", float(r["planet"]["lat"]), float(r["planet"]["lon"]))
		var s: Vector2 = pv.call("pin_screen", id)
		var off := ((s - rect.position) / rect.size).distance_to(uv)
		worst = maxf(worst, off)
		placed = placed and rect.has_point(s) and off < 0.002 and uv.distance_to(r["planet"]["uv"] as Vector2) < 0.002
	_check(placed, "each pin stands at its region's lat / long (the same uv as travel_points)", "worst %.5f" % worst)
	var hx: float = (pv.call("pin_screen", "hub") as Vector2).x
	var nx: float = (pv.call("pin_screen", "nile") as Vector2).x
	var sx: float = (pv.call("pin_screen", "skyspine") as Vector2).x
	var gx: float = (pv.call("pin_screen", "hollowmaw") as Vector2).x
	_check(gx < hx and hx < nx and nx < sx, "west to east: the Hollowmaw, the hub, Sefarrun, Skyspine")
	var hp := int(pv.call("here_pin"))
	var pins: Array[Dictionary] = pv.get("pins")
	_check(hp >= 0 and str(pins[hp]["id"]) == "hub" and bool(pins[hp]["here"]), "the hub's pin is yours (you are here)")
	var p1 := float(pv.call("pulse"))
	await _frames(12)
	var p2 := float(pv.call("pulse"))
	_check(absf(p2 - p1) > 0.01, "your pin pulses", "%.3f -> %.3f" % [p1, p2])
	var arcs_ok := int(pv.call("arc_count")) == 3
	var kms := ""
	for id: String in ["nile", "skyspine", "hollowmaw"]:
		var km := float(pv.call("arc_km", id))
		arcs_ok = arcs_ok and absf(km - AnimaTravel.distance_km("hub", id)) < 1.0 and km > 1000.0
		kms += "%s %.0f km  " % [id, km]
	_check(arcs_ok, "a route from you to every other region, with the travel distance", kms)
	var places: Array[Dictionary] = pv.get("places")
	_check(places.size() >= 40, "the planet's other places as dots", "%d" % places.size())
	var tl: VBoxContainer = map.get("_travel_list")
	_check(tl != null and tl.get_child_count() == 4 and tl.is_visible_in_tree(), "the TRAVEL buttons are still there")
	_check(pv.is_processing(), "the planet view runs while it shows")

	# --- hover and click pins: the travel function gets the region (a stub, so nothing travels)
	pv.set("travel_func", func(id: String) -> bool:
		stub_calls.append(id)
		return true)
	_move(_pin_at(pv, "nile"))
	await _frames(2)
	_check(int(pv.get("_hover")) == int(pv.call("pin_index", "nile")), "the mouse over Sefarrun's pin hovers it")
	for id: String in ["nile", "skyspine", "hollowmaw"]:
		await _click(_pin_at(pv, id))
	_check(stub_calls == PackedStringArray(["nile", "skyspine", "hollowmaw"]) and AnimaTravel.portal == null and bool(map.call("is_open")),
		"clicking a pin calls the travel function with its region", str(stub_calls))

	# --- a closer look at Sefarrun, its TRAVEL button, then back out to the planet
	stub_calls.clear()
	await _wheel(_pin_at(pv, "nile"), true)
	var peeked: bool = await _until(func() -> bool: return str(pv.call("view_mode")) == "peek", 15000)
	var ptex: Texture2D = pv.call("peek_texture", "nile")
	_check(peeked and str(pv.call("focus_id")) == "nile" and ptex != null, "wheel in on Sefarrun's pin: a closer look at its map picture", str(ptex.get_size()) if ptex else "no picture")
	var go: Button = pv.get("_btn_travel")
	_check(go != null and go.visible and go.text.contains("SEFARRUN"), "the closer look has a TRAVEL button", go.text if go else "none")
	if go:
		await _click(go.get_global_rect().get_center())
	_check(stub_calls == PackedStringArray(["nile"]), "its TRAVEL button calls the travel function", str(stub_calls))
	await _wheel(_view_centre(map), false)
	await _until(func() -> bool: return _settled(pv), 5000)
	_check(str(pv.call("view_mode")) == "planet" and str(pv.call("focus_id")) == "" and not go.visible and bool(map.call("is_planet")), "wheel out: back to the whole planet")

	# --- back into the region map: wheel in off the pins
	var sea: Vector2 = pv.get_global_transform_with_canvas() * (rect.position + rect.size * Vector2(0.06, 0.6))
	await _wheel(sea, true)
	await _until(func() -> bool: return not bool(map.call("is_planet")), 5000)
	_check(not bool(map.call("is_planet")) and (map.get("_view") as Control).visible and not pv.visible, "wheel in off the pins flies back into the region map")
	_check(absf(float(map.get("_zoom")) - float(map.call("_min_zoom"))) < 0.0001 and int(map.call("zoom_tier")) == 0, "it lands on the whole region")
	await _frames(2)
	_check(not pv.is_processing(), "the hidden planet view does no work")

	# --- PLANET VIEW button, then clicking your own pin
	btn.pressed.emit()
	await _until(func() -> bool: return _settled(pv), 5000)
	_check(bool(map.call("is_planet")) and str(pv.call("view_mode")) == "planet", "PLANET VIEW opens it")
	# a region with no map picture (made so here: its picture is marked as failed, once its read has ended)
	await _until(func() -> bool: return pv.call("peek_texture", "skyspine") != null, 15000)
	var peeks: Dictionary = pv.get("_peeks")
	peeks["skyspine"] = {"failed": true}
	await _wheel(_pin_at(pv, "skyspine"), true)
	await _until(func() -> bool: return not bool(map.call("is_planet")), 5000)
	_check(not bool(map.call("is_planet")) and (map.get("_view") as Control).visible, "wheel in on a region with no map picture: back into this map (the hub's)")
	peeks.erase("skyspine")
	btn.pressed.emit()
	await _until(func() -> bool: return _settled(pv), 5000)
	await _click(_pin_at(pv, "hub"))
	await _until(func() -> bool: return not bool(map.call("is_planet")), 5000)
	_check(not bool(map.call("is_planet")), "clicking your own pin flies back into the region map")

	# --- P toggles; worlds to come don't open
	await _key(KEY_P)
	_check(bool(map.call("is_planet")), "P opens the planet view")
	await _until(func() -> bool: return _settled(pv), 5000)
	var wpos: Vector2 = pv.get_global_transform_with_canvas() * (pv.call("_world_pos", 1) as Vector2)
	await _click(wpos)
	_check(str(pv.get("planet_id")) == "anima" and str(pv.get("_note")).contains("not open"), "a world still to come shows but does not open", str(pv.get("_note")))
	await _key(KEY_P)
	_check(not bool(map.call("is_planet")), "P again: back to the region map")

	# --- Esc from the planet closes the map; M reopens it on the region; closed, no work
	await _key(KEY_P)
	await _key(KEY_ESCAPE)
	_check(not bool(map.call("is_open")) and not bool(map.call("is_planet")), "Esc on the planet closes the map")
	await _frames(2)
	_check(not map.is_processing() and not pv.is_processing(), "closed: neither the map nor the planet view does work per frame")
	await _key(KEY_M)
	_check(bool(map.call("is_open")) and not bool(map.call("is_planet")) and int(map.call("zoom_tier")) == 0, "M reopens the map on the whole region")

	# --- a real trip from a planet pin: the portal to Sefarrun
	await _wheel(_view_centre(map), false)
	await _until(func() -> bool: return _settled(pv), 5000)
	pv.set("travel_func", Callable(map, &"travel_to_region"))
	await _click(_pin_at(pv, "nile"))
	var portal: Node = AnimaTravel.portal
	_check(portal != null and not bool(map.call("is_open")), "a Sefarrun pin click starts the portal and closes the map")
	await _until(func() -> bool: return AnimaTravel.portal == null or not is_instance_valid(AnimaTravel.portal), 120000)
	await _frames(30)
	var shell: Node = current_scene
	_check(shell != null and str(shell.get_meta(&"region_id", "")) == "nile", "arrived in Sefarrun", shell.scene_file_path if shell else "none")
	var nmap: Node = _map_in(shell)
	if nmap:
		await _until(func() -> bool: return bool(nmap.call("is_loaded")), 20000)
		await _key(KEY_M)
		await _wheel(_view_centre(nmap), false)
		var npv: Control = nmap.call("planet_view")
		await _until(func() -> bool: return npv != null and _settled(npv), 5000)
		var npins: Array[Dictionary] = []
		var nh := -1
		var home := -1
		if npv:
			npins = npv.get("pins")
			nh = int(npv.call("here_pin"))
			home = int(npv.call("pin_index", "hub"))
		_check(nh >= 0 and str(npins[nh]["id"]) == "nile" and int(npv.call("arc_count")) == 3, "in Sefarrun the planet view puts you on Sefarrun's pin, routes from there")
		_check(home >= 0 and bool(npins[home]["home"]) and not bool(npins[home]["here"]), "the hub's pin is home, not here")
		if npv:
			npv.set("travel_func", func(id: String) -> bool:
				stub_calls.append(id)
				return true)
			await _wheel(_pin_at(npv, "hub"), true)
			var hp_ok: bool = await _until(func() -> bool: return str(npv.call("view_mode")) == "peek", 20000)
			var htex: Texture2D = npv.call("peek_texture", "hub")
			_check(hp_ok and htex != null and htex.get_width() <= 1024, "a closer look at the hub's map from Sefarrun (read small)", str(htex.get_size()) if htex else "none")
		await _key(KEY_ESCAPE)
	else:
		_check(false, "Sefarrun has its map")
	_check(catcher.ours.is_empty(), "no script errors or warnings from the planet files", "%d (other files: %d)" % [catcher.ours.size(), catcher.others])
	for e: String in catcher.ours.slice(0, 12):
		print("PLANET   ", e)
	_finish()


func _finish() -> void:
	print("PLANET %d/%d checks passed in %.1f s (real time); RESULT %s" % [checks - fails, checks, (Time.get_ticks_msec() - t0) / 1000.0, "PASS" if fails == 0 else "FAIL"])
	quit(0 if fails == 0 else 1)


# ----------------------------------------------------------------------------------------- pictures
## The map on its own (a stand-in player, no 3D world), laid out at 1280x720 and drawn into the window.
func _shots(dir: String) -> void:
	DirAccess.make_dir_recursive_absolute(dir)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	root.content_scale_size = Vector2i(1280, 720)
	await process_frame
	for region: String in ["hub", "skyspine"]:
		var world := Node3D.new()
		root.add_child(world)
		var s := GDScript.new()
		s.source_code = "extends Node3D\nvar controls_enabled: bool = true\n"
		s.reload()
		var pl := Node3D.new()
		pl.set_script(s)
		pl.add_to_group(&"player")
		world.add_child(pl)
		var cam := Camera3D.new()
		world.add_child(cam)
		cam.current = true
		var map: CanvasLayer = load("res://scripts/world_map_ui.gd").new()
		map.set("region_id", region)
		world.add_child(map)
		await _until(func() -> bool: return bool(map.call("is_loaded")), 30000)
		map.call("set_open", true)
		await _frames(3)
		if region == "hub":
			await _shot(dir + "/planet_0_region_map_hub.png")
		map.call("set_planet", true)
		var pv: Control = map.call("planet_view")
		pv.set("_t", 0.55)
		pv.set("_t_goal", 0.55)
		await _frames(2)
		if region == "hub":
			await _shot(dir + "/planet_1_fly_out_hub.png")
		pv.set("_t_goal", 0.0)
		await _until(func() -> bool: return bool(pv.call("texture_loaded")) and not bool(pv.call("is_animating")), 30000)
		pv.set("_hover", int(pv.call("pin_index", "nile" if region == "hub" else "hollowmaw")))
		await _frames(3)
		await _shot(dir + "/planet_2_planet_%s.png" % region)
		pv.set("_hover", -1)
		pv.call("zoom_into", int(pv.call("pin_index", "nile" if region == "hub" else "hub")))
		await _until(func() -> bool: return str(pv.call("view_mode")) == "peek", 30000)
		await _frames(3)
		await _shot(dir + "/planet_3_closer_look_%s.png" % ("nile" if region == "hub" else "hub"))
		world.queue_free()
		await _frames(3)
	print("SHOTS done in %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	quit()


func _shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
	print("SHOT ", path)
