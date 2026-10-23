extends SceneTree
## Hub landing spots (build-1-40 C0b, Oct 20, 2026).
##   godot --headless --debug --fixed-fps 60 --path <project> --script res://tests/test_hub_landings.gd
## Every outdoor place in data/map/hub_places.json must sit on gentle ground: the steepest rise within 3 m of the
## spot, read from the Terrain3D height field, is under MAX_SLOPE degrees. A steep spot lets the fast-travel landing
## slide and wedge the player (the map job's old 'Demon home' failure). When a place fails, the test searches up to
## SEARCH_R m around it for gentle spots, lands the player on the best few through the map's own _arrive hold, and
## prints 'LANDING CANDIDATE' lines (drift, height above ground, on floor) so the data file can be corrected.
## No saves are written (the hub is loaded as the map job loads it). Last line: LANDING RESULT PASS|FAIL.

const SCENE := "res://scenes/hub/hub_main.tscn"
const PLACES := "res://data/map/hub_places.json"
const MAX_SLOPE := 25.0
const SEARCH_R := 400.0
const SEARCH_STEP := 6.0
const GOOD_SLOPE := 15.0


class Catcher extends Logger:
	var ours: PackedStringArray = PackedStringArray()

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if file.begins_with("res://tests/test_hub_landings") or rationale.contains("test_hub_landings") or (error_type == ERROR_TYPE_SCRIPT and file.contains("test_hub_landings")):
			ours.append("%s:%d %s %s" % [file, line, code, rationale])

	func _log_message(_message: String, _error: bool) -> void:
		pass


var catcher: Catcher = Catcher.new()
var hub: Node3D
var player: CharacterBody3D
var map: Node
var fails: int = 0
var checks: int = 0


func _initialize() -> void:
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	checks += 1
	if not ok:
		fails += 1
	print("LANDING %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _frames(n: int) -> void:
	for _i in n:
		await physics_frame


func _h(x: float, z: float) -> float:
	return float(map.call("_terrain_height", x, z))


## Steepest rise (degrees) from the spot to 16 points on rings of 1.5 m and 3 m.
func _slope(x: float, z: float) -> float:
	var h0 := _h(x, z)
	if is_nan(h0):
		return 90.0
	var worst := 0.0
	for r: float in [1.5, 3.0]:
		for k: int in 8:
			var a := TAU * float(k) / 8.0
			var h := _h(x + cos(a) * r, z + sin(a) * r)
			if is_nan(h):
				return 90.0
			worst = maxf(worst, rad_to_deg(atan(absf(h - h0) / r)))
	return worst


func _land(x: float, z: float) -> Dictionary:
	var target := Vector3(x, _h(x, z) + 0.1, z)
	map.call("_arrive", target, [])
	await _frames(20)
	var waited := 0
	while float(map.get("_hold_time")) >= 0.0 and waited < 400:
		await physics_frame
		waited += 1
	await _frames(60)
	var pos := player.global_position
	var ground := _h(x, z)
	return {"drift": Vector2(pos.x - x, pos.z - z).length(), "dy": pos.y - ground, "floor": player.is_on_floor()}


func _search(p: Dictionary) -> void:
	var x0 := float(p["x"])
	var z0 := float(p["z"])
	var found: Array = []
	var r := SEARCH_STEP
	while r <= SEARCH_R:
		var n := maxi(8, int(TAU * r / SEARCH_STEP))
		for k: int in n:
			var a := TAU * float(k) / float(n)
			var x := snappedf(x0 + cos(a) * r, 0.1)
			var z := snappedf(z0 + sin(a) * r, 0.1)
			var s := _slope(x, z)
			if s < GOOD_SLOPE:
				found.append([s + r * 0.02, s, x, z, r])
		r += SEARCH_STEP
	found.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	print("LANDING search around %s: %d gentle spots (< %.0f deg) within %.0f m" % [String(p.get("id", "?")), found.size(), GOOD_SLOPE, SEARCH_R])
	for c: Array in found.slice(0, 5):
		var res: Dictionary = await _land(float(c[2]), float(c[3]))
		print("LANDING CANDIDATE %s x %.1f z %.1f  %.1f m away, slope %.1f deg, ground %.2f -> drift %.2f m, dy %.2f m, on floor %s" % [String(p.get("id", "?")), float(c[2]), float(c[3]), float(c[4]), float(c[1]), _h(float(c[2]), float(c[3])), float(res["drift"]), float(res["dy"]), bool(res["floor"])])


func _run() -> void:
	await process_frame
	var ps: PackedScene = load(SCENE)
	hub = ps.instantiate() as Node3D
	hub.set_meta(&"flora_density", 0.25)
	root.add_child(hub)
	current_scene = hub
	player = hub.get_node("Player") as CharacterBody3D
	await _frames(90)
	for c: Node in hub.get_children():
		var s: Script = c.get_script()
		if s and s.resource_path.ends_with("world_map_ui.gd"):
			map = c
	_check(map != null and player != null, "found the map and the player")
	if map == null or player == null:
		_finish()
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(PLACES))
	var places: Array = []
	if typeof(data) == TYPE_DICTIONARY:
		places = (data as Dictionary).get("places", [])
	elif typeof(data) == TYPE_ARRAY:
		places = data
	_check(not places.is_empty(), "read the hub places", "%d" % places.size())
	var steep: Array = []
	for p: Dictionary in places:
		if bool(p.get("interior", false)):
			continue
		var s := _slope(float(p["x"]), float(p["z"]))
		var name_s := String(p.get("name", "?"))
		_check(s < MAX_SLOPE, "%s is on gentle ground" % name_s, "slope %.1f deg at (%.1f, %.1f), ground %.2f" % [s, float(p["x"]), float(p["z"]), _h(float(p["x"]), float(p["z"]))])
		var res: Dictionary = await _land(float(p["x"]), float(p["z"]))
		var landed := float(res["drift"]) < 1.5 and absf(float(res["dy"])) < 0.6 and bool(res["floor"])
		_check(landed, "%s: the map's landing stands the player on the floor" % name_s, "drift %.2f m, dy %.2f m, on floor %s" % [float(res["drift"]), float(res["dy"]), bool(res["floor"])])
		if s >= MAX_SLOPE or not landed:
			steep.append(p)
	for p: Dictionary in steep:
		await _search(p)
	_finish()


func _finish() -> void:
	_check(catcher.ours.is_empty(), "no script errors or warnings from this test", str(catcher.ours))
	print("LANDING %d/%d checks passed" % [checks - fails, checks])
	print("LANDING RESULT %s" % ("PASS" if fails == 0 else "FAIL"))
	quit(0 if fails == 0 else 1)
