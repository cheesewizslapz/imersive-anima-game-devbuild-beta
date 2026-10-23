extends SceneTree
## Travel test (travel helper, Oct 11, 2026): hub -> region 2 (Sefarrun) -> hub, the way a player does it.
##   godot --headless --debug --path <project> --script res://tests/test_travel.gd
## 1) loads the hub (25 % plants), stands the player at the holotable and presses E through the real input path
##    (holo, Oct 12: E enters holo mode; L there opens the travel list this test drives)
## 2) the travel panel lists every region (the hub says YOU ARE HERE) and is driven with keys, a controller and the
##    mouse: D-pad up + A on the hub (refused: you are here), S down, a mouse click on Sefarrun (confirm box), Esc
##    (back, and the Esc menu stays shut), Enter, B, E, E (travel); the hologram globe turns to the chosen place
## 3) the portal plays (swirl, loading card while the scene loads in the background, untwist) and region 2 starts on
##    the region shell; the player stands on solid ground at the Traveller's Landing, facing the plateau
## 4) at the beacon the hint says "E: travel home"; E plays the portal again and the hub comes back with the player
##    on the ground at the clearing centre, facing the garage door
## Also: both scene changes really happened, no script errors or warnings from our files, the portal's timings.
## Scripts are reached through load() (this file compiles before the autoloads exist).

const HUB := "res://scenes/hub/hub_main.tscn"
const NILE_ARRIVAL := Vector3(-575.0, 14.0, -48.0)
const HUB_ARRIVAL := Vector3(0.0, 0.0, 26.0)


class Catcher extends Logger:
	var ours: PackedStringArray = PackedStringArray()

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if file.begins_with("res://") or code.contains("res://") or rationale.contains("res://") or error_type == ERROR_TYPE_SCRIPT:
			var kind := "WARNING" if error_type == ERROR_TYPE_WARNING else "ERROR"
			ours.append("%s %s:%d %s %s" % [kind, file, line, code, rationale])

	func _log_message(_message: String, _error: bool) -> void:
		pass


var catcher: Catcher = Catcher.new()
var results: Array[Array] = []
var travel: Script
var points: Script


func _initialize() -> void:
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(what: String, ok: bool, detail: String = "") -> void:
	results.append([what, ok, detail])


func _run() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	travel = load("res://scripts/travel/anima_travel.gd")
	points = load("res://planet_view/travel_points.gd")
	var hub := (load(HUB) as PackedScene).instantiate() as Node3D
	hub.set_meta(&"flora_density", 0.25)
	root.add_child(hub)
	current_scene = hub
	for _i: int in 120:
		await physics_frame

	# --- 1) the holotable ---------------------------------------------------------------------------------------
	var ht: Node3D = hub.find_child("HolotableTravel", true, false) as Node3D
	var player := hub.get_node("Player") as CharacterBody3D
	_check("the hub's holotable has travel", ht != null, str(ht.get_path()).replace("/root/HubMain/", "") if ht else "missing")
	if ht == null:
		_finish(t0)
		return
	player.global_position = Vector3(-14.24, 0.6, 36.68)   # gazebo v2 (Oct 12): on the deck, by the floor projector
	player.rotation.y = deg_to_rad(126.87)
	for _i: int in 40:
		await physics_frame
	var hud: Node = hub.get_node("Hud")
	var near: Object = player.call("_find_usable")
	_check("E at the holo projector reaches travel, not the old map/globe swap", near == ht,
		"use target %s, hint '%s'" % [str((near as Node).name) if near else "none", str(hud.get("hint").text)])
	_key(KEY_E)
	await _frames(4)
	# holo (Oct 12): E enters holo mode at the table now; L there opens this travel list
	_check("E enters holo mode at the table", ht.get("holo_mode") != null and bool(ht.get("holo_mode").get("active")), "")
	_key(KEY_L)
	await _frames(4)
	var panel: Node = ht.get("panel")
	_check("E opens the travel panel and freezes the player", panel != null and bool(ht.get("is_open")) and not bool(player.get("controls_enabled")),
		"open %s, controls %s" % [ht.get("is_open"), player.get("controls_enabled")])
	if panel == null:
		_finish(t0)
		return
	var regions: Array = panel.get("regions")
	var ids := PackedStringArray()
	for r: Dictionary in regions:
		ids.append(str(r["id"]))
	var listed: Array = points.call("list_regions")
	_check("the panel lists every region from travel_points (name, alien name, Earth match)", regions.size() == listed.size() and ids.has("hub") and ids.has("nile")
		and str(panel.get("current_region")) == "hub" and str(panel.call("selected_id")) == "nile",
		"regions %s, here '%s', first choice '%s'" % [str(ids), panel.get("current_region"), panel.call("selected_id")])
	_check("the travel camera took over", get_root().get_camera_3d() != null and get_root().get_camera_3d().name == "TravelCamera",
		str(get_root().get_camera_3d().name) if get_root().get_camera_3d() else "none")
	await _seconds(1.6)
	_check("the hologram globe turned Sefarrun toward the camera", _faces_camera(ht, "sefarrun") > 0.97,
		"facing %.3f" % _faces_camera(ht, "sefarrun"))

	# controller: D-pad up to the hub, A on it (refused), keyboard S back down
	_joy(JOY_BUTTON_DPAD_UP)
	await _frames(2)
	var on_hub := str(panel.call("selected_id")) == "hub"
	_joy(JOY_BUTTON_A)
	await _frames(2)
	_check("controller: D-pad chooses, A on the region you are in is refused", on_hub and str(panel.get("state")) == "list",
		"chose '%s', state %s" % ["hub" if on_hub else "?", panel.get("state")])
	await _seconds(1.6)
	var hub_facing := _faces_camera(ht, "hub")
	_key(KEY_S)
	await _frames(2)
	_check("keyboard: S chooses the next region", str(panel.call("selected_id")) == "nile", str(panel.call("selected_id")))
	# mouse: click the Sefarrun card
	var cards: Array = panel.get("_cards")
	var clicked := false
	for c: Variant in cards:
		var card := c as Control
		if card.name == "Card_nile":
			_click(card.get_global_rect().get_center())
			clicked = true
	await _frames(3)
	_check("mouse: a click on the Sefarrun card opens the confirm box", clicked and bool(panel.call("is_confirming")), "state %s" % panel.get("state"))
	_key(KEY_ESCAPE)
	await _frames(3)
	_check("Esc backs out of the confirm box (and the Esc menu stays shut)", str(panel.get("state")) == "list" and not bool(hud.call("is_menu_open")) and not paused,
		"state %s, menu %s" % [panel.get("state"), hud.call("is_menu_open")])
	_key(KEY_ENTER)
	await _frames(2)
	var enter_ok := bool(panel.call("is_confirming"))
	_joy(JOY_BUTTON_B)
	await _frames(2)
	var b_ok := str(panel.get("state")) == "list"
	_check("Enter picks, controller B backs out", enter_ok and b_ok, "enter %s, B %s" % [enter_ok, b_ok])
	_check("the globe turned to the hub when it was chosen", hub_facing > 0.97, "facing %.3f" % hub_facing)

	# pick and confirm with E: the portal opens
	_key(KEY_E)
	await _frames(2)
	_key(KEY_E)
	await _frames(2)
	var portal: Node = travel.get("portal")
	_check("E picks, E confirms: the portal opens toward Sefarrun", portal != null and str(portal.get("region_id")) == "nile",
		"portal %s" % [str(portal.get("region_id")) if portal else "none"])
	if portal == null:
		_finish(t0)
		return

	# --- 2) the trip out ----------------------------------------------------------------------------------------
	var trip := await _ride(portal)
	var shell := current_scene
	_check("the scene changed to region 2 on the region shell", shell != null and str(shell.scene_file_path) == "res://scenes/regions/nile_main.tscn"
		and str(shell.get_meta(&"region_id", "")) == "nile" and not is_instance_valid(hub),
		"%s (hub freed: %s)" % [shell.scene_file_path if shell else "none", not is_instance_valid(hub)])
	_check("portal out: swirl, loading card, untwist, no failure", bool(trip["ok"]), "stages %s, timings %s" % [str(trip["stages"]), str(trip["timings"])])
	if shell == null or not shell.has_node(^"Player"):
		_finish(t0)
		return
	player = shell.get_node("Player") as CharacterBody3D
	await _frames(60)
	var arr: Node = shell.get("arrival")
	var p := player.global_position
	var fwd := -player.global_basis.z
	var want: Transform3D = points.call("arrival_transform", "nile")
	_check("arrives on solid ground at the Traveller's Landing", arr != null and bool(arr.get("on_ground")) and player.is_on_floor()
		and Vector2(p.x - NILE_ARRIVAL.x, p.z - NILE_ARRIVAL.z).length() < 1.6 and absf(p.y - NILE_ARRIVAL.y) < 0.3,
		"at %s on %s (moved %.2f m, %s)" % [str(p.snapped(Vector3.ONE * 0.01)), str(arr.get("ground_name")) if arr else "?", float(arr.get("moved_by")) if arr else -1.0, str(arr.get("info")) if arr else ""])
	_check("faces the plateau like the arrival point says", fwd.dot(-want.basis.z) > 0.98, "forward %s" % str(fwd.snapped(Vector3.ONE * 0.001)))
	_check("the shell put the player down itself (from the portal's pending arrival)", str(shell.get("arrival_source")) == "travel" and str(shell.get("arrived_from")) == "hub",
		"source %s, from %s" % [shell.get("arrival_source"), shell.get("arrived_from")])
	await _frames(120)
	_check("still standing a second later (did not sink or slide)", player.is_on_floor() and absf(player.global_position.y - p.y) < 0.1,
		"y %.3f" % player.global_position.y)
	var terrain := shell.find_child("Terrain3D", true, false)
	_check("Terrain3D follows the player's camera", terrain != null and terrain.call("get_camera") == player.call("active_camera"), "")

	# --- 3) the beacon home -------------------------------------------------------------------------------------
	var beacons: Array = shell.get("beacons")
	_check("the region has a usable travel beacon", beacons.size() >= 1, "%d beacon(s)" % beacons.size())
	if beacons.is_empty():
		_finish(t0)
		return
	var beacon := beacons[0] as Node3D
	var to_arrival := Vector3(NILE_ARRIVAL.x - beacon.global_position.x, 0.0, NILE_ARRIVAL.z - beacon.global_position.z).normalized()
	player.global_position = beacon.global_position + to_arrival * 2.0 + Vector3.UP * 0.1
	player.look_at(Vector3(beacon.global_position.x, player.global_position.y, beacon.global_position.z), Vector3.UP)
	await _frames(40)
	var shell_hud: Node = shell.get_node("Hud")
	var hint := str(shell_hud.get("hint").text)
	near = player.call("_find_usable")
	_check("at the beacon the hint says 'E: travel home'", near == beacon and hint == "E: travel home", "target %s, hint '%s', player %s, beacon use point %s, range %.1f" % [str((near as Node).name) if near else "none", hint, str(player.global_position.snapped(Vector3.ONE * 0.01)), str((beacon.call("interact_position") if beacon.has_method("interact_position") else beacon.global_position)), float(player.get("USE_RANGE")) if player.get("USE_RANGE") != null else -1.0])
	_key(KEY_E)
	await _frames(2)
	portal = travel.get("portal")
	_check("E at the beacon opens the portal home", portal != null and str(portal.get("region_id")) == "hub", "")
	if portal == null:
		_finish(t0)
		return
	trip = await _ride(portal)
	var home := current_scene
	_check("the scene changed back to the hub", home != null and str(home.scene_file_path) == HUB and not is_instance_valid(shell),
		"%s (region freed: %s)" % [home.scene_file_path if home else "none", not is_instance_valid(shell)])
	_check("portal home: swirl, loading card, untwist, no failure", bool(trip["ok"]), "stages %s, timings %s" % [str(trip["stages"]), str(trip["timings"])])
	if home == null or not home.has_node(^"Player"):
		_finish(t0)
		return
	player = home.get_node("Player") as CharacterBody3D
	await _frames(60)
	p = player.global_position
	fwd = -player.global_basis.z
	var ground: float = home.get_node("Terrain/Terrain3D").get("data").call("get_height", Vector3(p.x, 0.0, p.z))
	_check("home: on the ground at the clearing centre", player.is_on_floor() and Vector2(p.x - HUB_ARRIVAL.x, p.z - HUB_ARRIVAL.z).length() < 1.6 and absf(p.y - ground) < 0.3,
		"at %s (ground %.2f)" % [str(p.snapped(Vector3.ONE * 0.01)), ground])
	_check("home: facing the garage's big door", fwd.dot(Vector3(0.0, 0.0, -1.0)) > 0.98, "forward %s" % str(fwd.snapped(Vector3.ONE * 0.001)))
	_check("home: the holotable offers travel again", home.find_child("HolotableTravel", true, false) != null and bool(player.get("controls_enabled")), "")
	_finish(t0)


## Follows a portal to the end; returns {ok, stages, timings}.
func _ride(portal: Node) -> Dictionary:
	var seen: Array[String] = []
	portal.connect("stage_changed", func(s: String) -> void: seen.append(s))
	seen.append(str(portal.get("stage")))
	var t := Time.get_ticks_msec()
	var timings: Dictionary = {}
	while is_instance_valid(portal):
		timings = portal.get("timings")
		if Time.get_ticks_msec() - t > 120000:
			break
		await process_frame
	await _frames(2)
	var need := ["swirl_in", "card", "change", "arrive", "reveal"]
	var all := true
	for s: String in need:
		if not seen.has(s):
			all = false
	var rounded := {}
	for k: Variant in timings:
		rounded[k] = snappedf(float(timings[k]), 0.01)
	return {"ok": all and not seen.has("failed"), "stages": seen, "timings": rounded}


## How squarely a place's marker on the hologram faces the travel camera (1 = dead centre).
func _faces_camera(ht: Node3D, place_id: String) -> float:
	var globe: Node3D = ht.get("globe")
	var cam := get_root().get_camera_3d()
	if globe == null or cam == null:
		return -1.0
	var mk := globe.find_child("Place_" + place_id, true, false) as Node3D
	if mk == null:
		return -1.0
	var c := (ht.get("pivot") as Node3D).global_position
	var out := (mk.global_position - c).normalized()
	var to_cam := cam.global_position - c
	to_cam.y = 0.0
	# the camera looks from a little above and to the side: compare on the flat, like the pivot does
	var flat := Vector3(out.x, 0.0, out.z)
	return flat.normalized().dot(to_cam.normalized()) * (1.0 - absf(out.y) * 0.5)


func _seconds(t: float) -> void:
	await create_timer(t).timeout


func _frames(n: int) -> void:
	for _i: int in n:
		await process_frame


func _key(k: Key) -> void:
	for down: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = k
		ev.physical_keycode = k
		ev.pressed = down
		get_root().push_input(ev)


func _joy(b: JoyButton) -> void:
	for down: bool in [true, false]:
		var ev := InputEventJoypadButton.new()
		ev.button_index = b
		ev.pressed = down
		get_root().push_input(ev)


func _click(at: Vector2) -> void:
	var mv := InputEventMouseMotion.new()
	mv.position = at
	mv.global_position = at
	get_root().push_input(mv)
	for down: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.position = at
		ev.global_position = at
		ev.pressed = down
		get_root().push_input(ev)


func _finish(t0: int) -> void:
	_check("no script errors or warnings from our files", catcher.ours.is_empty(), "%d" % catcher.ours.size())
	var passed := 0
	for r: Array in results:
		if r[1]:
			passed += 1
		print("TRAVEL %s  %s  %s" % ["PASS" if r[1] else "FAIL", r[0], r[2]])
	for line: String in catcher.ours:
		print("TRAVEL   ", line)
	var all_ok := passed == results.size()
	print("TRAVEL %d/%d checks passed in %.1f s (real time); RESULT %s" % [passed, results.size(), float(Time.get_ticks_msec() - t0) / 1000.0, "PASS" if all_ok else "FAIL"])
	quit(0 if all_ok else 1)
