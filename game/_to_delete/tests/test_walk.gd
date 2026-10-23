extends SceneTree
## Walk test (assembly, Oct 11, 2026): drives the real Player through the hub with the real collision.
##   godot --headless --debug --fixed-fps 120 --path <project> --script res://tests/test_walk.gd
## Route: inside the door -> down into the pit (terminal) -> back up -> along the left side to the spiral
## stair -> up the stair -> across the loft to the skill tree -> back down the stair -> out of the door ->
## along the stone path to the clearing centre -> to the gazebo's front stair -> up onto the deck to the holo projector.
## Checks: every waypoint is reached in time, the player never drops below the floor under it (pit steps,
## loft, terrain), and the ReactZones on the way fire (terminal, skill tree, door, holotable).

const SCENE := "res://scenes/hub/hub_main.tscn"
const STAIR := Vector2(-11.0, -4.5)   # Godot x, z of the spiral's centre
const STAIR_R := 0.85


class Catcher extends Logger:
	var ours: PackedStringArray = PackedStringArray()

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if file.begins_with("res://") or code.contains("res://") or rationale.contains("res://") or error_type == ERROR_TYPE_SCRIPT:
			var kind := "WARNING" if error_type == ERROR_TYPE_WARNING else "ERROR"
			ours.append("%s %s:%d %s %s" % [kind, file, line, code, rationale])

	func _log_message(_message: String, _error: bool) -> void:
		pass


var catcher: Catcher = Catcher.new()
var hub: Node3D
var player: CharacterBody3D   ## the Player (untyped here: this script compiles before the autoloads exist)
var terrain_data: Object
var fired: Dictionary = {}
var results: Array[Array] = []
var worst_drop: float = 0.0
var worst_at: Vector3 = Vector3.ZERO


func _initialize() -> void:
	OS.add_logger(catcher)
	_run.call_deferred()


func _helix(from_deg: float, to_deg: float, step: float) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var d := from_deg
	var dir := 1.0 if to_deg > from_deg else -1.0
	while (to_deg - d) * dir > 0.01:
		var a := deg_to_rad(d)
		# Blender (x, y) = centre + r (cos, sin); Godot z = -y
		out.append(Vector3(STAIR.x + STAIR_R * cos(a), 0.0, STAIR.y - STAIR_R * sin(a)))
		d += step * dir
	var a2 := deg_to_rad(to_deg)
	out.append(Vector3(STAIR.x + STAIR_R * cos(a2), 0.0, STAIR.y - STAIR_R * sin(a2)))
	return out


func _run() -> void:
	await process_frame
	var ps: PackedScene = load(SCENE)
	hub = ps.instantiate() as Node3D
	hub.set_meta(&"flora_density", 0.25)
	root.add_child(hub)
	player = hub.get_node("Player") as CharacterBody3D
	terrain_data = hub.get_node("Terrain/Terrain3D").get("data")
	for _i in 120:
		await physics_frame
	# the LifeDirector adds the station triggers a moment after the start: connect once they exist
	for t: Node in root.find_children("*", "ProximityTrigger", true, false):
		(t as ProximityTrigger).player_entered.connect(_on_entered)
	var legs: Array = [
		["into the pit (terminal)", [Vector3(0, 0, 7.4), Vector3(0, 0, 5.4), Vector3(0, 0, 3.9)], 4.2, -0.9],
		["back out of the pit", [Vector3(0, 0, 5.6), Vector3(0, 0, 7.6)], 4.2, 0.0],
		["to the foot of the stair", [Vector3(-8.0, 0, 7.6), Vector3(-8.0, 0, -2.0), Vector3(-10.15, 0, -2.6), Vector3(-10.15, 0, -4.0)], 4.2, 0.0],
		["up the spiral stair", _helix(-8.0, 438.75, 12.0) + [Vector3(-10.95, 0, -5.8), Vector3(-10.95, 0, -7.3)], 2.2, 4.0],
		["across the loft to the skill tree", [Vector3(-10.95, 0, -7.75), Vector3(-9.6, 0, -7.8), Vector3(-2.0, 0, -7.8), Vector3(0.0, 0, -10.4)], 4.2, 4.0],
		["back to the stair landing", [Vector3(-2.0, 0, -7.8), Vector3(-9.6, 0, -7.8), Vector3(-10.95, 0, -7.75), Vector3(-10.95, 0, -5.7)], 3.0, 4.0],
		["down the spiral stair", _helix(438.75, 0.0, 12.0) + [Vector3(-10.15, 0, -3.4), Vector3(-10.15, 0, -2.4)], 2.2, 0.0],
		["out of the door", [Vector3(-8.0, 0, -2.0), Vector3(-8.0, 0, 7.6), Vector3(0.0, 0, 9.0), Vector3(0.0, 0, 13.0), Vector3(0.0, 0, 16.5)], 4.2, 0.0],
		# gazebo v2 (Oct 12): the path now runs from the clearing centre to the new front stair, then up onto the deck
		["along the stone path to the gazebo", [Vector3(0.0, 0, 22.0), Vector3(0.0, 0, 26.0), Vector3(-5.0, 0, 29.9), Vector3(-9.96, 0, 33.47)], 4.2, 0.0],
		["up the gazebo stair to the holo projector", [Vector3(-11.2, 0, 34.4), Vector3(-12.0, 0, 35.0), Vector3(-14.24, 0, 36.68)], 3.0, 0.54],
	]
	var t0 := Time.get_ticks_msec()
	for leg: Array in legs:
		var ok := await _walk(leg[0], leg[1], float(leg[2]), float(leg[3]))
		if not ok:
			break
	player.set("auto_dir", Vector3.ZERO)
	for _i in 30:
		await physics_frame
	for kind: String in ["terminal", "skill_tree", "door", "holotable"]:
		results.append(["ReactZone fired: " + kind, fired.has(kind), "fired: %s" % str(fired.keys())])
	results.append(["never below the floor", worst_drop < 0.15, "worst %.3f m below the floor at %s" % [worst_drop, str(worst_at.snapped(Vector3.ONE * 0.01))]])
	results.append(["no script errors or warnings", catcher.ours.is_empty(), "%d" % catcher.ours.size()])
	var passed := 0
	for r: Array in results:
		if r[1]:
			passed += 1
		print("WALK %s  %s  %s" % ["PASS" if r[1] else "FAIL", r[0], r[2]])
	for p: String in catcher.ours:
		print("WALK   ", p)
	print("WALK step-ups taken: %d" % int(player.get("steps_taken")))
	var all_ok := passed == results.size()
	print("WALK %d/%d checks passed in %.1f s (real time); RESULT %s" % [passed, results.size(), float(Time.get_ticks_msec() - t0) / 1000.0, "PASS" if all_ok else "FAIL"])
	quit(0 if all_ok else 1)


func _on_entered(t: ProximityTrigger) -> void:
	fired[t.kind] = true


## Floor height under (x, z): the pit's steps inside, the loft when up there, the terrain outside.
func _floor_at(p: Vector3) -> float:
	if absf(p.x) < 14.0 and absf(p.z) < 13.0:
		if p.y > 2.5:
			return 4.0 if p.z < -6.4 else (p.y - 1.0)    # on the stair or loft
		var r := Vector2(p.x, p.z - 1.0).length()
		if r < 3.6:
			return -0.9
		if r < 4.4:
			return -0.6
		if r < 5.2:
			return -0.3
		return 0.0
	var h: float = terrain_data.call("get_height", Vector3(p.x, 0.0, p.z))
	return 0.0 if is_nan(h) else h


func _walk(leg_name: String, points: Array, speed: float, expect_y: float) -> bool:
	player.set("auto_speed", speed)
	var frames := 0
	for wp: Vector3 in points:
		var limit := 900 + int(Vector2(wp.x - player.global_position.x, wp.z - player.global_position.z).length() / speed * 120.0 * 2.5)
		var n := 0
		while true:
			var p := player.global_position
			var to := Vector3(wp.x - p.x, 0.0, wp.z - p.z)
			if to.length() < 0.35:
				break
			player.set("auto_dir", to)
			await physics_frame
			frames += 1
			n += 1
			var f := _floor_at(player.global_position)
			var drop := f - player.global_position.y
			if p.y < 2.5 and drop > worst_drop and player.is_on_floor():
				worst_drop = drop
				worst_at = player.global_position
			if player.global_position.y < -3.0:
				results.append([leg_name, false, "fell through the world at %s" % str(player.global_position)])
				return false
			if n > limit:
				results.append([leg_name, false, "stuck before %s at %s" % [str(wp), str(player.global_position.snapped(Vector3.ONE * 0.01))]])
				return false
	player.set("auto_dir", Vector3.ZERO)
	for _i in 60:
		await physics_frame
	var y := player.global_position.y
	var ok := absf(y - expect_y) < 0.25
	results.append([leg_name, ok, "ended at %s (expected y %.1f) in %.1f s game time, standing on %s" % [str(player.global_position.snapped(Vector3.ONE * 0.01)), expect_y, float(frames) / 120.0, _standing_on()]])
	return ok


func _standing_on() -> String:
	var p := player.global_position
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.5, p + Vector3.DOWN * 1.0, 1)
	q.hit_from_inside = true
	var hit := player.get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		var touching := PackedStringArray()
		for i in player.get_slide_collision_count():
			var col := player.get_slide_collision(i)
			var cn := col.get_collider() as Node
			touching.append("%s n=%s" % [str(cn.get_path()).replace("/root/HubMain/", "") if cn else "?", str(col.get_normal().snapped(Vector3.ONE * 0.01))])
		return "no ground under the centre; on_floor %s; touching %s" % [player.is_on_floor(), ", ".join(touching)]
	var c: Object = hit["collider"]
	var n := c as Node
	var nm := str(n.get_path()).replace("/root/HubMain/", "") if n else c.get_class()
	return "%s (y %.2f)" % [nm, (hit["position"] as Vector3).y]
