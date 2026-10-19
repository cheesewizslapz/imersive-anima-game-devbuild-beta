extends SceneTree
## The 8 km home region's ground (terrain8k, Oct 12, 2026; stage 1 of world_plan/PLAN.md).
##   godot --headless --debug --fixed-fps 60 --path <proj> --script res://tests/test_terrain8k.gd
## Checks: the 16 shipped region files are byte-identical (sha256), 64 regions load, the 9 shipped and the new known
## height points are exact, the seam across the old 4 km edge is smoother than the old ground itself, the edge walls
## sit at the 8 km edge (none at the old edge), walking across all 4 old edges, god-mode flight to the 4 corners and the
## highest peak stays above the ground and lands, a save at the far corner loads back to the same spot; prints the
## load time and memory. Data: res://data/world8k/verify_8k.json (written by the generator's tools).
## Uses scratch saves under user://test_terrain8k/ (real saves are never touched).

const SCENE := "res://scenes/hub/hub_main.tscn"
const VERIFY := "res://data/world8k/verify_8k.json"
const OLD_VERIFY := "res://world_data/verify_points.json"
const SCRATCH := "user://test_terrain8k/"
var fails := 0
var data: Object


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("T8K %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _frames(n: int) -> void:
	for _i in n:
		await physics_frame


func _h(x: float, z: float) -> float:
	return float(data.call("get_height", Vector3(x, 0.0, z)))


func _run() -> void:
	await process_frame
	var v: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(VERIFY))
	# ---- 1. the shipped region files, byte for byte ----
	var same := 0
	var diff: Array[String] = []
	var old: Dictionary = v["old_region_sha256"]
	for f: String in old:
		if FileAccess.get_sha256("res://world_data/region_data/" + f) == str(old[f]):
			same += 1
		else:
			diff.append(f)
	_check(old.size() == 16 and same == 16, "the 16 shipped region files are byte-identical (sha256)", "%d/16 %s" % [same, str(diff)])
	var files := 0
	for f: String in DirAccess.get_files_at("res://world_data/region_data"):
		if f.ends_with(".res"):
			files += 1
	_check(files == 64, "64 region files (16 shipped + 48 new)", str(files))

	# ---- 2. the hub with 64 regions; load time and memory ----
	var m0 := Performance.get_monitor(Performance.MEMORY_STATIC)
	var t0 := Time.get_ticks_msec()
	var hub: Node3D = (load(SCENE) as PackedScene).instantiate()
	hub.set_meta(&"flora_density", 0.25)
	root.add_child(hub)
	current_scene = hub
	var t_inst := Time.get_ticks_msec() - t0
	await _frames(90)
	var terrain: Node = hub.get_node("Terrain/Terrain3D")
	data = terrain.get("data")
	_check(int(data.call("get_region_count")) == 64, "the terrain has 64 regions (8 x 8 km)", str(data.call("get_region_count")))
	var hr: Vector2 = data.call("get_height_range")
	_check(hr.x < -50.0 and hr.y > 1000.0, "height range reaches the river bed and the high peak", str(hr))
	print("T8K INFO load: hub instantiate %d ms, ready + 90 physics frames %d ms; static memory %.1f MB (+%.1f MB for the hub)" % [
		t_inst, Time.get_ticks_msec() - t0, Performance.get_monitor(Performance.MEMORY_STATIC) / 1e6,
		(Performance.get_monitor(Performance.MEMORY_STATIC) - m0) / 1e6])

	# ---- 3. known height points ----
	var ov: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OLD_VERIFY))
	var good := 0
	var bad: Array[String] = []
	for p: Dictionary in ov["points"]:
		var w := Vector3(float(p["world"][0]), 0.0, float(p["world"][2]))
		var g := _h(w.x, w.z)
		if absf(g - float(p["expected_y"])) <= 0.06:
			good += 1
		elif is_nan(g) and bool(data.call("get_control_hole", w)):
			good += 1   # the garage origin lies in the shipped garage-pit hole (cut by build_hub.gd): no ground there by design
		else:
			bad.append("%s %.3f/%.3f" % [p["name"], g, float(p["expected_y"])])
	_check(good == ov["points"].size() and good == 9, "the 9 shipped height points (the garage origin is the pit hole)", "%d/9 %s" % [good, str(bad)])
	good = 0
	bad.clear()
	for p: Dictionary in v["new_points"]:
		var g := _h(float(p["x"]), float(p["z"]))
		if absf(g - float(p["y"])) <= 0.002:
			good += 1
		else:
			bad.append("%s %.3f/%.3f" % [p["name"], g, float(p["y"])])
	_check(good == v["new_points"].size() and good >= 15, "new known height points exact (2 mm)", "%d/%d %s" % [good, v["new_points"].size(), str(bad)])

	# ---- 3b. round 2: the NE range has 4-6 summits (the highest about +1,100) and the south ridge a clear crest line ----
	var sru: Dictionary = v["summit_rule"]
	var bx: Array = sru["box_x"]
	var bz: Array = sru["box_z"]
	var step := int(sru["grid_m"])
	var half := int(floor(float(sru["window_cells"]) / 2.0))
	var nxs := int(ceil((float(bx[1]) - float(bx[0])) / step))
	var nzs := int(ceil((float(bz[1]) - float(bz[0])) / step))
	var grid := PackedFloat32Array()
	grid.resize(nxs * nzs)
	for gj in nzs:
		for gi in nxs:
			grid[gj * nxs + gi] = _h(float(bx[0]) + gi * step, float(bz[0]) + gj * step)
	var found: Array = []
	for gj in nzs:
		for gi in nxs:
			var gh := grid[gj * nxs + gi]
			if gh < float(sru["min_y"]):
				continue
			var top := true
			for dj in range(maxi(0, gj - half), mini(nzs, gj + half + 1)):
				for di in range(maxi(0, gi - half), mini(nxs, gi + half + 1)):
					if grid[dj * nxs + di] > gh:
						top = false
						break
				if not top:
					break
			if top:
				found.append([int(bx[0]) + gi * step, int(bz[0]) + gj * step, gh])
	var expect: Array = sru["expected"]
	var same_set := found.size() == expect.size()
	if same_set:
		for e: Dictionary in expect:
			var hit := false
			for f2: Array in found:
				if f2[0] == int(e["x"]) and f2[1] == int(e["z"]) and absf(float(f2[2]) - float(e["y"])) < 0.01:
					hit = true
			same_set = same_set and hit
	var ys: Array = []
	for f2: Array in found:
		ys.append(float(f2[2]))
	ys.sort()
	_check(found.size() >= 4 and found.size() <= 6 and same_set, "the NE range has 4-6 summits (each the top of its 300 m neighbourhood, at least +700)", "%d: %s" % [found.size(), str(found)])
	var hi := float(ys.back()) if ys.size() > 0 else 0.0
	var second := float(ys[ys.size() - 2]) if ys.size() > 1 else 0.0
	var low_summit := float(ys[0]) if ys.size() > 0 else 0.0
	_check(hi > 1080.0 and hi < 1130.0 and second < 1010.0 and low_summit >= 700.0, "ridge crest heights: highest about +1,100, the others +700..+1,000", "highest %.1f, next %.1f, lowest %.1f" % [hi, second, low_summit])
	var cgood := 0
	var cbad: Array[String] = []
	for cr: Dictionary in v["south_crest"]:
		var cmax := -1e9
		for zz in range(int(cr["z_from"]), int(cr["z_to"]) + 1, int(cr["z_step"])):
			cmax = maxf(cmax, _h(float(cr["x"]), float(zz)))
		if absf(cmax - float(cr["crest_y"])) < 0.002 and cmax > 250.0 and cmax < 375.0:
			cgood += 1
		else:
			cbad.append("x%d: %.2f vs %.2f" % [int(cr["x"]), cmax, float(cr["crest_y"])])
	_check(cgood == v["south_crest"].size(), "the south ridge crest line stands +250..+375 (crest 262-318 plus outcrops up to about +50) at 5 places", "%d/%d %s" % [cgood, v["south_crest"].size(), str(cbad)])

	# ---- 4. the seam across the old 4 km edge (change of slope), against the old ground's own value ----
	var s := PackedFloat32Array()
	for k in range(-2048, 2048):
		var x := float(k)
		s.append(absf(_h(x, -2049.0) - 2.0 * _h(x, -2048.0) + _h(x, -2047.0)))
		s.append(absf(_h(x, 2048.0) - 2.0 * _h(x, 2047.0) + _h(x, 2046.0)))
		s.append(absf(_h(-2049.0, x) - 2.0 * _h(-2048.0, x) + _h(-2047.0, x)))
		s.append(absf(_h(2048.0, x) - 2.0 * _h(2047.0, x) + _h(2046.0, x)))
	var arr := Array(s)
	arr.sort()
	var mean := 0.0
	for a: float in arr:
		mean += a
	mean /= arr.size()
	var p99: float = arr[int(arr.size() * 0.99)]
	var th: Dictionary = v["seam_threshold_m"]
	_check(mean < float(th["mean"]) and p99 < float(th["p99"]), "seam across the old edge is smoother than the old ground",
		"mean %.4f (limit %.4f), p99 %.4f (limit %.4f)" % [mean, float(th["mean"]), p99, float(th["p99"])])

	# ---- 5. no invisible wall at the old edge; the world's edge walls sit at the 8 km edge ----
	var walls := hub.find_children("EdgeWalls", "StaticBody3D", true, false)
	var inner := 0
	var outer := 0
	for w: Node in walls:
		for cs: Node in w.get_children():
			var p3 := (cs as Node3D).global_position
			var e := maxf(absf(p3.x), absf(p3.z))
			if e < 4090.0:
				inner += 1
			else:
				outer += 1
	_check(inner == 0 and outer == 4, "edge walls only at the 8 km edge", "%d inside, %d at the edge" % [inner, outer])
	var player: CharacterBody3D = hub.get_node("Player")
	var god: Node = player.get_node("god_mode")
	for ew: Dictionary in v["edge_walks"]:
		var a := Vector3(float(ew["from"][0]), 0.0, float(ew["from"][1]))
		var b := Vector3(float(ew["to"][0]), 0.0, float(ew["to"][1]))
		player.global_position = Vector3(a.x, _h(a.x, a.z) + 0.6, a.z)
		player.velocity = Vector3.ZERO
		await _frames(45)
		var dir := (b - a).normalized()
		player.set("auto_speed", 6.0)
		player.set("auto_dir", dir)
		var crossed := false
		var lowest := 1e9
		for _i in 2400:   # physics runs at 120 ticks a second: 20 s
			await physics_frame
			var pp := player.global_position
			lowest = minf(lowest, pp.y - _h(pp.x, pp.z))
			if (pp - a).dot(dir) > (b - a).length():
				crossed = true
				break
		player.set("auto_dir", Vector3.ZERO)
		var pe := player.global_position
		_check(crossed and lowest > -0.6, "walk across the old edge: %s" % ew["name"], "end %s, lowest above ground %.2f m" % [pe, lowest])

	# ---- 6. god-mode flight: the 4 corners and the highest peak, landing at each ----
	DirAccess.make_dir_recursive_absolute(SCRATCH + "saves/")
	var sm: Node = root.get_node_or_null("SaveManager")
	if sm:
		sm.set("save_dir", SCRATCH + "saves/")
	var targets: Array = v["flight_targets"]
	var below := 0
	for tg: Dictionary in targets:
		god.call("set_flying", true)
		await _frames(2)
		var from := player.global_position
		var to := Vector3(float(tg["x"]), 0.0, float(tg["z"]))
		var dist := Vector2(to.x - from.x, to.z - from.z).length()
		var hops := maxi(1, int(dist / 60.0))
		for k in range(1, hops + 1):
			var q := from.lerp(to, float(k) / hops)
			var g := _h(q.x, q.z)
			q.y = g + 40.0
			player.global_position = q
			await physics_frame
			if player.global_position.y < _h(player.global_position.x, player.global_position.z) + 1.0:
				below += 1
		await _frames(30)
		god.call("set_flying", false)
		await _frames(240)
		var p := player.global_position
		var g2 := _h(p.x, p.z)
		_check(not bool(god.get("flying")) and player.is_on_floor() and absf(p.y - g2) < 1.0,
			"fly to %s and land" % tg["name"], "at %s, ground %.2f" % [p, g2])
	_check(below == 0, "the flights stay above the ground", "%d hops below" % below)

	# ---- 7. a save at the far corner loads back to the same spot ----
	if sm:
		var at := player.global_position
		_check(bool(sm.call("save_slot", "slot_1")), "save at the far corner", str(at))
		player.global_position = Vector3(0.0, 0.5, 34.0)
		await _frames(30)
		sm.call("load_slot", "slot_1")
		await _frames(240)
		var back := player.global_position
		_check(Vector2(back.x - at.x, back.z - at.z).length() < 1.0 and absf(back.y - at.y) < 1.5, "the far-corner save loads back to the same spot", "%s vs %s" % [back, at])
		for f: String in DirAccess.get_files_at(SCRATCH + "saves/"):
			DirAccess.remove_absolute(SCRATCH + "saves/" + f)
	else:
		_check(false, "SaveManager autoload present")
	print("T8K INFO memory after the tour: static %.1f MB, objects %d" % [
		Performance.get_monitor(Performance.MEMORY_STATIC) / 1e6, int(Performance.get_monitor(Performance.OBJECT_COUNT))])
	print("T8K RESULT %s" % ("PASS" if fails == 0 else "FAIL"))
	quit(0 if fails == 0 else 1)
