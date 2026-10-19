extends Node
## Road walk (world-build, Oct 14 2026): drives the REAL player (its autopilot: auto_dir + auto_run) along every road in
## data/world8k/roads_v10.json, with real collision (terrain, buildings, props, tree trunks). Logs where the player gets
## stuck (and what it hit), long falls, and how much of each road it covered. Creatures are switched off so nothing
## attacks. Physics runs 6x faster (360 ticks/s at time scale 6, so each step is still 1/60 s).
## Output: captures/walk/road_walk.json, one picture per road at its first stuck spot, and WALK lines in the log.

const ROADS := "res://data/world8k/roads_v10.json"
const SKIP := ["S4 - Orc seal watch", "Mistwood - Orc seal watch", "Orc seal watch - volcano foot", "The pass - Orc seal watch"]   # old volcano-flank paths (terrain round)
## ONLY: when not empty, walk just these roads (re-tests after fixes)
const ONLY := ["Elven road", "Tree door - chamber (test path)"]
## Test-only paths walked as if they were roads (not in roads_v10.json): Oct 14, the World Tree walk-in
const TEST_PATHS := {"Tree door - chamber (test path)": {"from": Vector2(-1187.2, -1062.4), "centre": Vector2(-1859.0, -1220.0), "stop_r": 60.0}}
const LOOK := 6.0
var player: CharacterBody3D
var roads: Array = []
var ri := -1
var pts: PackedVector3Array
var idx := 0
var t_check := 0.0
var last_pos := Vector3.ZERO
var stuck_tries := 0
var rec: Dictionary
var results: Array = []
var td: Object
var busy := false
var y_track: Array = []
var road_t := 0.0
var road_real := 0
var settle := 0.0
var air_t := 0.0
var air_y := 0.0

func _ready() -> void:
	_start()

func _start() -> void:
	await get_tree().process_frame
	var hub: Node3D = (load("res://scenes/hub/hub_main.tscn") as PackedScene).instantiate()
	add_child(hub)
	for _i in 120:
		await get_tree().physics_frame
	for n: Node in hub.get_children():
		if String(n.name) in ["AmbientLife", "Life"]:
			n.process_mode = Node.PROCESS_MODE_DISABLED
			if n is Node3D: (n as Node3D).visible = false
	player = hub.get_node("Player")
	if player.has_method("set_third_person"): player.call("set_third_person", true)
	for t: Node in hub.find_children("*", "Terrain3D", true, false):
		td = t.get("data")
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(ROADS))
	for r: Dictionary in (d as Dictionary)["roads"]:
		if not (str(r["name"]) in SKIP) and (ONLY.is_empty() or str(r["name"]) in ONLY):
			roads.append(r)
	for nm: String in TEST_PATHS.keys():
		if ONLY.is_empty() or nm in ONLY:
			var tp: Dictionary = TEST_PATHS[nm]
			var a: Vector2 = tp["from"]
			var c: Vector2 = tp["centre"]
			var dist := a.distance_to(c) - float(tp["stop_r"])
			var pl: Array = []
			var k := 0.0
			while k <= dist:
				var q := a + (c - a).normalized() * k
				pl.append([q.x, 316.8, q.y])
				k += 2.0
			roads.append({"name": nm, "points": pl})
	Engine.physics_ticks_per_second = 360
	Engine.max_physics_steps_per_frame = 12
	Engine.time_scale = 6.0
	print("WALK roads ", roads.size())
	_next_road()

func _ground(x: float, z: float) -> float:
	var h: Variant = td.call("get_height", Vector3(x, 0, z)) if td else 0.0
	return float(h) if h != null and not is_nan(float(h)) else 0.0

func _next_road() -> void:
	if ri >= 0:
		rec["covered_pct"] = round(100.0 * idx / max(1, pts.size() - 1))
		rec["game_s"] = round(road_t)
		rec["end_y"] = snappedf(player.global_position.y, 0.01) if player else 0.0
		results.append(rec)
		print("WALK ", rec["name"], " covered ", rec["covered_pct"], "% stuck ", rec["stuck"].size(), " skips ", rec["skips"], " falls ", rec["falls"].size(), " fell_through ", rec.get("fell_through", []).size(), " end_y ", rec.get("end_y", 0.0), " stuck_at ", rec["stuck"].slice(0, 4))
	ri += 1
	if ri >= roads.size():
		var f := FileAccess.open("res://captures/walk/road_walk_retest8.json", FileAccess.WRITE)
		f.store_string(JSON.stringify(results, " "))
		f.close()
		Engine.time_scale = 1.0
		print("WALK DONE")
		get_tree().quit()
		return
	var r: Dictionary = roads[ri]
	pts = PackedVector3Array()
	for p: Array in r["points"]:
		pts.append(Vector3(float(p[0]), float(p[1]), float(p[2])))
	idx = 0
	rec = {"name": r["name"], "stuck": [], "skips": 0, "falls": [], "shot": ""}
	var p0 := pts[0]
	player.global_position = Vector3(p0.x, _ground(p0.x, p0.z) + 1.2, p0.z)
	player.velocity = Vector3.ZERO
	last_pos = player.global_position
	t_check = 0.0
	stuck_tries = 0
	road_t = 0.0
	road_real = Time.get_ticks_msec()
	y_track.clear()
	settle = 0.6
	if not rec.has("fell_through"): rec["fell_through"] = []

func _physics_process(delta: float) -> void:
	if player == null or ri < 0 or ri >= roads.size() or busy:
		return
	road_t += delta
	var pos := player.global_position
	if settle > 0.0:   # after a jump to a new spot, let the ground collision build before walking
		settle -= delta
		player.set("auto_dir", Vector3.ZERO)
		player.velocity = Vector3.ZERO
		player.global_position = Vector3(pos.x, _ground(pos.x, pos.z) + 1.2, pos.z)
		return
	var gnd := _ground(pos.x, pos.z)
	if pos.y < gnd - 2.0:   # fell through the ground: note it and put the player back on top
		rec["fell_through"].append([round(pos.x), round(gnd), round(pos.z)])
		player.global_position = Vector3(pos.x, gnd + 1.2, pos.z)
		player.velocity = Vector3.ZERO
		settle = 0.4
		return
	while idx < pts.size() - 1 and Vector2(pts[idx].x - pos.x, pts[idx].z - pos.z).length() < LOOK:
		idx += 1
	if idx >= pts.size() - 1 and Vector2(pts[-1].x - pos.x, pts[-1].z - pos.z).length() < 4.0:
		idx = pts.size() - 1
		player.set("auto_dir", Vector3.ZERO)
		_next_road()
		return
	var tgt := pts[idx]
	player.set("auto_dir", Vector3(tgt.x - pos.x, 0, tgt.z - pos.z))
	player.set("auto_run", true)
	# real falls: off the ground for over 1 s and more than 6 m down (a cliff edge on the road)
	if player.is_on_floor():
		if air_t > 1.0 and air_y - pos.y > 6.0:
			rec["falls"].append([round(pos.x), round(pos.y), round(pos.z), round(air_y - pos.y)])
		air_t = 0.0
		air_y = pos.y
	else:
		air_t += delta
	t_check += delta
	if t_check >= 3.0:
		t_check = 0.0
		if (pos - last_pos).length() < 2.0:
			stuck_tries += 1
			if stuck_tries == 1:
				var what := "?"
				var c := player.get_last_slide_collision()
				if c and c.get_collider():
					var o: Object = c.get_collider()
					what = str((o as Node).get_parent().name) + "/" + str((o as Node).name) if o is Node else str(o)
				rec["stuck"].append({"at": [round(pos.x), round(pos.y), round(pos.z)], "hit": what, "road_m": idx * 2})
				if rec["shot"] == "":
					busy = true
					_shot()
				player.velocity.y = float(player.get("jump_speed"))
			elif stuck_tries >= 2:
				# hop 12 m further along the road and carry on
				idx = mini(idx + 6, pts.size() - 1)
				var q := pts[idx]
				player.global_position = Vector3(q.x, _ground(q.x, q.z) + 1.2, q.z)
				player.velocity = Vector3.ZERO
				settle = 0.4
				rec["skips"] += 1
				stuck_tries = 0
		else:
			stuck_tries = 0
		last_pos = player.global_position
		if road_t > 1500.0:   # a road taking 25 game-minutes is broken: give up on it
			rec["timeout"] = true
			_next_road()

func _process(_d: float) -> void:
	# watchdog: a road that takes over 5 real minutes is abandoned (the first full run froze on one)
	if ri >= 0 and ri < roads.size() and not busy and Time.get_ticks_msec() - road_real > 300000:
		rec["timeout"] = true
		print("WALK watchdog: gave up on ", rec["name"])
		_next_road()


func _shot() -> void:
	var ts := Engine.time_scale
	Engine.time_scale = 1.0
	for _i in 4:
		await get_tree().process_frame
	var p := "res://captures/walk/re8_stuck_%02d.png" % ri
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path(p))
	rec["shot"] = p
	Engine.time_scale = ts
	busy = false
