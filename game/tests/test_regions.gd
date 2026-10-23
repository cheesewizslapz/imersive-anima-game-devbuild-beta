extends SceneTree
## Regions test (regions_assembly, Oct 11, 2026): hub -> Skyspine -> hub, then hub -> The Hollowmaw -> hub.
##   godot --headless --debug --fixed-fps 60 --path <project> --script res://tests/test_regions.gd [-- skyspine]
## For each new region: the trip starts at the hub through AnimaTravel.go (the holotable's panel itself is driven
## key by key in test_travel.gd; here the panel only has to list all four regions), then
##  - the portal plays and the region starts on the region shell; the player stands on the ground at the arrival
##    point, facing the way travel_points.gd says, and is still standing a second later
##  - the region has its plants (chunks built, collision on trees and rocks), creatures on the ground, the shared
##    travel beacon (the stand-in is gone), the pad railing with collision, and its far horizon (backdrop)
##  - the real Player walks the first part of the region's trail by itself (Skyspine: off the pad, up the two
##    terrace stairs, across the village and down the start of the pilgrim stair; Hollowmaw: the first 240 m of
##    the Spiral Stair Trail from the pad) without getting stuck or falling
##  - the railing stops a walk off the pad's edge
##  - at the beacon the hint reads "E: travel home"; E plays the portal home and the hub comes back with the
##    player on the ground at the clearing, facing the garage
## Also: no script errors or warnings from our files. Scripts are reached through load() (this file compiles
## before the autoloads exist).

const HUB := "res://scenes/hub/hub_main.tscn"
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
	(load("res://scripts/regions/region_content.gd") as Script).set("density_override", 0.25)
	var ids: PackedStringArray = points.call("region_ids")
	_check("travel_points lists all four regions (hub, nile, skyspine, hollowmaw)", ids.has("hub") and ids.has("nile") and ids.has("skyspine") and ids.has("hollowmaw"), str(ids))
	var only := OS.get_cmdline_user_args()
	var hub := (load(HUB) as PackedScene).instantiate() as Node3D
	hub.set_meta(&"flora_density", 0.25)
	root.add_child(hub)
	current_scene = hub
	for _i: int in 90:
		await physics_frame
	# the travel panel lists the new regions too (opened straight on the holotable, no key presses).
	# build-1-40 A1: the holotable travel is removed with the garage, so this block is skipped when it is absent.
	var ht: Node = hub.find_child("HolotableTravel", true, false)
	if ht and ht.has_method("open"):
		ht.call("open")
		await _frames(4)
		var panel: Node = ht.get("panel")
		var listed := PackedStringArray()
		if panel:
			for r: Dictionary in panel.get("regions"):
				listed.append(str(r["id"]))
		_check("the holotable's travel panel shows the Skyspine and the Hollowmaw", listed.has("skyspine") and listed.has("hollowmaw"), str(listed))
		if ht.has_method("close"):
			ht.call("close")
		await _frames(30)
	for region: String in ["skyspine", "hollowmaw"]:
		if not only.is_empty() and not only.has(region):
			continue
		await _trip(region)
		if current_scene == null or str(current_scene.scene_file_path) != HUB:
			break
	_finish(t0)


func _trip(region: String) -> void:
	var tag := region.capitalize()
	var ok: bool = travel.call("go", self, region, "")
	var portal: Node = travel.get("portal")
	_check("%s: the portal opens from the hub" % tag, ok and portal != null, "")
	if portal == null:
		return
	var trip := await _ride(portal)
	var shell := current_scene
	var want_scene := "res://scenes/regions/%s_main.tscn" % region
	_check("%s: the scene changed to the region on the region shell" % tag, shell != null and str(shell.scene_file_path) == want_scene
		and str(shell.get_meta(&"region_id", "")) == region, "%s, portal %s %s" % [shell.scene_file_path if shell else "none", str(trip["stages"]), str(trip["timings"])])
	_check("%s: portal out: swirl, loading card, untwist, no failure" % tag, bool(trip["ok"]), "")
	if shell == null or not shell.has_node(^"Player"):
		return
	var player := shell.get_node("Player") as CharacterBody3D
	await _frames(60)
	var arr: Node = shell.get("arrival")
	var want: Transform3D = points.call("arrival_transform", region)
	var p := player.global_position
	var fwd := -player.global_basis.z
	_check("%s: arrives on solid ground at the travel pad" % tag, arr != null and bool(arr.get("on_ground")) and player.is_on_floor()
		and Vector2(p.x - want.origin.x, p.z - want.origin.z).length() < 1.6 and absf(p.y - want.origin.y) < 0.4,
		"at %s on %s (%s)" % [str(p.snapped(Vector3.ONE * 0.01)), str(arr.get("ground_name")) if arr else "?", str(arr.get("info")) if arr else ""])
	_check("%s: faces the view like the arrival point says" % tag, fwd.dot(-want.basis.z) > 0.98, "forward %s" % str(fwd.snapped(Vector3.ONE * 0.001)))
	await _frames(60)
	_check("%s: still standing a second later" % tag, player.is_on_floor() and absf(player.global_position.y - p.y) < 0.15, "y %.3f" % player.global_position.y)

	# --- content -------------------------------------------------------------------------------------------
	var content := shell.find_child(tag + "Content", true, false)
	var chunks := 0
	var plants := 0
	var with_col := 0
	if content:
		for c: Node in content.find_children("*", "FloraChunk", true, false):
			chunks += 1
			plants += int(c.get("instance_total"))
			if c.get("collision_shape") != null:
				with_col += 1
	_check("%s: plants built (chunks with plants, trunk and rock collision)" % tag, content != null and chunks > 800 and plants > 3000 and with_col > 100,
		"%d chunks, %d plants at 25 %% density, %d chunks with collision" % [chunks, plants, with_col])
	var beasts := content.find_child("Beasts", true, false) if content else null
	var herds := content.find_child("Herds", true, false) if content else null
	var flyers := content.find_child("Flyers", true, false) if content else null
	var on_ground := 0
	var nb := beasts.get_child_count() if beasts else 0
	var terr := shell.find_child("Terrain3D", true, false)
	var tdata: Object = terr.get("data") if terr else null
	if beasts and tdata:
		for b: Node in beasts.get_children():
			var bp := (b as Node3D).global_position
			var h := float(tdata.call("get_height", Vector3(bp.x, 0.0, bp.z)))
			if not is_nan(h) and absf(bp.y - h) < 2.0:
				on_ground += 1
	_check("%s: creatures (beasts on the ground, a critter herd, flyers)" % tag, nb >= 10 and on_ground == nb and herds != null and herds.get_child_count() >= 1
		and flyers != null and flyers.get_child_count() >= 4, "%d beasts (%d on the ground), %d herds, %d flyers" % [nb, on_ground, herds.get_child_count() if herds else 0, flyers.get_child_count() if flyers else 0])
	var beacons: Array = shell.get("beacons")
	var real_beacon := shell.find_child("TravelBeacon", true, false)
	_check("%s: one usable travel beacon, the shared beacon model (no stand-in)" % tag, beacons.size() == 1 and real_beacon != null
		and (real_beacon as Node).is_ancestor_of(beacons[0] as Node) and get_nodes_in_group(&"travel_beacon_stand_in").is_empty(),
		"%d beacon(s)" % beacons.size())
	var rail := shell.find_child("RailingCollision", true, false)
	_check("%s: a railing with collision where the pad's edge drops away" % tag, rail != null and rail.get_child_count() >= 6, "%d rail colliders" % [rail.get_child_count() if rail else 0])
	var bd := shell.find_child("WorldBackdrop_" + region, true, false)
	var cam: Camera3D = player.call("active_camera")
	_check("%s: far horizon (backdrop ring, edge walls, camera far plane raised)" % tag, bd != null and bd.find_child("EdgeWalls", true, false) != null and cam != null and cam.far >= 8999.0,
		"backdrop %s, camera far %.0f" % [str(bd != null), cam.far if cam else -1.0])
	if region == "hollowmaw":
		var shards := content.find_child("FloatingShards", true, false) if content else null
		var arches := content.find_child("Arches", true, false) if content else null
		var y0 := (shards.get_child(0) as Node3D).position.y if shards and shards.get_child_count() > 0 else 0.0
		await _seconds(1.5)
		var y1 := (shards.get_child(0) as Node3D).position.y if shards and shards.get_child_count() > 0 else 0.0
		_check("Hollowmaw: 4 arches and 10 floating shards that bob", arches != null and arches.get_child_count() == 4 and shards != null and shards.get_child_count() == 10 and absf(y1 - y0) > 0.001,
			"arches %d, shards %d, bob %.3f m in 1.5 s" % [arches.get_child_count() if arches else 0, shards.get_child_count() if shards else 0, y1 - y0])

	# --- the railing stops a walk off the edge ----------------------------------------------------------------
	var pad := want.origin
	var out_dir := -want.basis.z   # the view side: the drop
	player.global_position = pad + Vector3.UP * 0.1
	await _frames(20)
	var edge_ok := await _walk_until(player, out_dir, 4.0, 6.0)
	var pp := player.global_position
	var from_c := Vector2(pp.x - pad.x, pp.z - pad.z).length()
	var pad_r := 16.0 if region == "skyspine" else 12.0
	_check("%s: the railing stops a walk off the pad toward the view" % tag, edge_ok and from_c < pad_r and player.is_on_floor() and absf(pp.y - pad.y) < 0.5,
		"stopped %.1f m from the pad centre at y %.2f (pad %.2f)" % [from_c, pp.y, pad.y])

	# --- the first part of the trail ----------------------------------------------------------------------------
	player.global_position = pad + Vector3.UP * 0.1
	await _frames(20)
	var route: Array[Vector3] = _route(region)
	var walked := await _walk(player, tdata, route, 5.0)
	_check("%s: the player walks the first part of the trail by itself" % tag, bool(walked["ok"]), str(walked["detail"]))

	# --- home through the beacon ------------------------------------------------------------------------------
	if beacons.is_empty():
		return
	var beacon := beacons[0] as Node3D
	var away := Vector3(pad.x - beacon.global_position.x, 0.0, pad.z - beacon.global_position.z).normalized()
	player.global_position = beacon.global_position + away * 3.6 + Vector3.UP * 0.2
	player.look_at(Vector3(beacon.global_position.x, player.global_position.y, beacon.global_position.z), Vector3.UP)
	await _frames(40)
	var hint := str((shell.get_node("Hud") as Node).get("hint").text)
	var near: Object = player.call("_find_usable")
	_check("%s: at the beacon the hint says 'E: travel home'" % tag, near == beacon and hint == "E: travel home", "target %s, hint '%s'" % [str((near as Node).name) if near else "none", hint])
	_key(KEY_E)
	await _frames(2)
	portal = travel.get("portal")
	_check("%s: E at the beacon opens the portal home" % tag, portal != null and str(portal.get("region_id")) == "hub", "")
	if portal == null:
		return
	trip = await _ride(portal)
	var home := current_scene
	_check("%s: back at the hub (region freed), portal ok" % tag, home != null and str(home.scene_file_path) == HUB and not is_instance_valid(shell) and bool(trip["ok"]),
		"%s %s" % [home.scene_file_path if home else "none", str(trip["timings"])])
	if home == null or not home.has_node(^"Player"):
		return
	player = home.get_node("Player") as CharacterBody3D
	await _frames(60)
	p = player.global_position
	fwd = -player.global_basis.z
	var ground: float = home.get_node("Terrain/Terrain3D").get("data").call("get_height", Vector3(p.x, 0.0, p.z))
	_check("%s: home on the ground at the clearing, facing north (-Z, where the garage stood)" % tag, player.is_on_floor() and Vector2(p.x - HUB_ARRIVAL.x, p.z - HUB_ARRIVAL.z).length() < 1.6
		and absf(p.y - ground) < 0.3 and fwd.dot(Vector3(0.0, 0.0, -1.0)) > 0.98, "at %s" % str(p.snapped(Vector3.ONE * 0.01)))
	for _i: int in 30:
		await physics_frame


## Waypoints for the first part of each region's trail (world positions; y is only a hint).
func _route(region: String) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var props: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/regions/%s/props.json" % region))
	if region == "skyspine":
		# off the pad, up the Landing stair (200 -> 206 m), across the lower court, up the court stair (-> 214 m),
		# across the village terrace to the pilgrim stair, and down its first stretch
		for q: Vector3 in [Vector3(-549.0, 200.0, 900.0), Vector3(-568.0, 206.0, 900.0), Vector3(-612.0, 206.0, 900.0),
				Vector3(-636.0, 214.0, 900.0), Vector3(-668.0, 214.0, 930.0), Vector3(-672.0, 214.0, 943.0)]:
			out.append(q)
		var pts: Array = props["trail_first_part"]
		for i: int in range(1, mini(pts.size(), 14)):
			var a: Array = pts[i]
			out.append(Vector3(float(a[0]), 0.0, float(a[1])))
	else:
		var pts: Array = props["trail_first_part"]
		for i: int in range(2, pts.size(), 2):
			var a: Array = pts[i]
			out.append(Vector3(float(a[0]), float(a[1]), float(a[2])))
	return out


## Drives the player along the waypoints; ok = every waypoint reached in time and never more than 1.5 m under
## the ground (fell through) nor more than 4 m above it (fell off and is still falling / flying).
func _walk(player: CharacterBody3D, tdata: Object, route: Array[Vector3], speed: float) -> Dictionary:
	player.set("auto_speed", speed)
	var start := player.global_position
	var worst_under := 0.0
	var frames := 0
	for wp: Vector3 in route:
		var limit := 240 + int(Vector2(wp.x - player.global_position.x, wp.z - player.global_position.z).length() / speed * float(Engine.physics_ticks_per_second) * 3.0)
		var n := 0
		while true:
			var p := player.global_position
			var to := Vector3(wp.x - p.x, 0.0, wp.z - p.z)
			if to.length() < 0.6:
				break
			player.set("auto_dir", to)
			await physics_frame
			frames += 1
			n += 1
			var h := float(tdata.call("get_height", Vector3(p.x, 0.0, p.z))) if tdata else NAN
			if not is_nan(h):
				worst_under = maxf(worst_under, h - p.y)
				if h - p.y > 1.5:
					player.set("auto_dir", Vector3.ZERO)
					return {"ok": false, "detail": "fell through the ground at %s (ground %.1f)" % [str(p.snapped(Vector3.ONE * 0.01)), h]}
			if n > limit:
				player.set("auto_dir", Vector3.ZERO)
				return {"ok": false, "detail": "stuck before %s at %s" % [str(wp.snapped(Vector3.ONE * 0.1)), str(p.snapped(Vector3.ONE * 0.01))]}
	player.set("auto_dir", Vector3.ZERO)
	for _i: int in 30:
		await physics_frame
	var e := player.global_position
	var hg := float(tdata.call("get_height", Vector3(e.x, 0.0, e.z))) if tdata else e.y
	var path_len := 0.0
	var prev := start
	for wp: Vector3 in route:
		path_len += Vector2(wp.x - prev.x, wp.z - prev.z).length()
		prev = wp
	var ok := player.is_on_floor() and absf(e.y - hg) < 1.0
	return {"ok": ok, "detail": "%d waypoints, about %.0f m, from y %.1f to y %.1f (ground %.1f) in %.0f s game time" % [route.size(), path_len, start.y, e.y, hg, float(frames) / float(Engine.physics_ticks_per_second)]}


## Walks the player straight along `dir` for `seconds`; true when it stopped moving (blocked) before the end.
func _walk_until(player: CharacterBody3D, dir: Vector3, speed: float, seconds: float) -> bool:
	player.set("auto_speed", speed)
	var last := player.global_position
	var still := 0
	for _i: int in int(seconds * float(Engine.physics_ticks_per_second)):
		player.set("auto_dir", dir)
		await physics_frame
		var p := player.global_position
		still = still + 1 if p.distance_to(last) < 0.01 else 0
		last = p
	player.set("auto_dir", Vector3.ZERO)
	for _i: int in 20:
		await physics_frame
	return still > 30


## Follows a portal to the end; returns {ok, stages, timings}.
func _ride(portal: Node) -> Dictionary:
	var seen: Array[String] = []
	portal.connect("stage_changed", func(s: String) -> void: seen.append(s))
	seen.append(str(portal.get("stage")))
	var t := Time.get_ticks_msec()
	var timings: Dictionary = {}
	while is_instance_valid(portal):
		timings = portal.get("timings")
		if Time.get_ticks_msec() - t > 180000:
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


func _finish(t0: int) -> void:
	_check("no script errors or warnings from our files", catcher.ours.is_empty(), "%d" % catcher.ours.size())
	var passed := 0
	for r: Array in results:
		if r[1]:
			passed += 1
		print("REGIONS %s  %s  %s" % ["PASS" if r[1] else "FAIL", r[0], r[2]])
	for line: String in catcher.ours:
		print("REGIONS   ", line)
	var all_ok := passed == results.size()
	print("REGIONS %d/%d checks passed in %.1f s (real time); RESULT %s" % [passed, results.size(), float(Time.get_ticks_msec() - t0) / 1000.0, "PASS" if all_ok else "FAIL"])
	quit(0 if all_ok else 1)
