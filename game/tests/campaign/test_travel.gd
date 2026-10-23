extends SceneTree
## Campaign travel test (build-1-40 C4, 2026-10-20). Suite job "campaign_travel", prefix CTRAVEL, tier core.
##   python -I tests/run_suite.py --job campaign_travel
## In the hub, inside an adventure profile:
##  - the map and the Waypoints autoload read data/map/hub_places_campaign.json (campaign sites and waygraves), and go
##    back to hub_places.json when the profile is left;
##  - every world-layer grave GraveService knows (levels 1-40) is a waypoint at its canon spot, and only waygraves are
##    respawn spots;
##  - discover to unlock (PROVISIONAL): an undiscovered place cannot be fast-travelled to (map and Waypoints); walking
##    within 8 m discovers it; a Campaign "discovered:" flag opens one too; the map shows a place from its reveal level
##    or once found; a map click only selects;
##  - fast travel to a discovered place: under the loading screen, the player lands at the place on the ground;
##  - ROUTE01 (R01 -> R02) and ROUTE02 (R02 -> R03): end at the canon anchors, the installed Terrain3D under every 2 m has
##    no hole and no 4 m grade above 1.0 (the player walks 46 degrees), and RouteFollower walks a test actor the whole
##    way on the ground (Waypoints.steer_route; 400 m/s so the run stays short: it proves the polyline and the ground
##    following, not walk timing or collisions with flora).
## Untested here: walking the routes with the real player (collisions, trees), the map drawn on screen.

const DIR := "user://ctravel_test"
const HUB := "res://scenes/hub/hub_main.tscn"
const GS_PATH := "res://scripts/campaign/grave_service.gd"
const RouteFollower := preload("res://scripts/campaign/route_follower.gd")
const OURS: Array[String] = ["scripts/save/waypoints.gd", "scripts/world_map_ui.gd", "tests/campaign/test_travel.gd"]
const ANCHORS := {"R01": Vector3(-1496.0, 0.0, 904.0), "R02": Vector3(2920.0, 0.0, 2088.0), "R03": Vector3(648.0, 0.0, -632.0)}


class Catcher extends Logger:
	var ours: PackedStringArray = PackedStringArray()
	var files: Array[String] = []

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		for f: String in files:
			if file.contains(f) or code.contains(f) or rationale.contains(f):
				ours.append("%s %s:%d %s %s" % ["WARNING" if error_type == ERROR_TYPE_WARNING else "ERROR", file, line, code, rationale])
				return

	func _log_message(_message: String, _error: bool) -> void:
		pass


var catcher: Catcher = Catcher.new()
var fails := 0


func _initialize() -> void:
	catcher.files = OURS
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("CTRAVEL %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _frames(n: int) -> void:
	for _i in n:
		await process_frame


func _secs(s: float) -> void:
	var t0 := Time.get_ticks_msec()
	while float(Time.get_ticks_msec() - t0) / 1000.0 < s:
		await process_frame


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _map() -> Node:
	for n: Node in current_scene.get_children():
		if n.get_script() and (n.get_script() as Script).resource_path.ends_with("world_map_ui.gd"):
			return n
	return null


func _place_index(map: Node, pid: String) -> int:
	var ps: Array = map.get("places")
	for i in ps.size():
		if str((ps[i] as Dictionary).get("id", "")) == pid:
			return i
	return -1


func _run() -> void:
	await process_frame
	var roster := root.get_node("CharacterRoster")
	var saves := root.get_node("SaveManager")
	var inv := root.get_node("Inventory")
	var wp := root.get_node("Waypoints")
	var ld := root.get_node("Loader")
	var camp := root.get_node_or_null("Campaign")
	_check(camp != null, "the Campaign autoload exists")
	if camp == null:
		return _end()
	for sub: String in ["characters", "saves", "mirror", "photos", "profiles"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR.path_join(sub)))
	roster.set("path", DIR + "/characters/roster.json")
	roster.set("saves_dir_override", DIR + "/saves/")
	roster.call("load_roster")
	(inv.get("bags") as Dictionary).clear()
	inv.set("path", DIR + "/characters/inventory.json")
	saves.set("save_dir", DIR + "/saves/")
	saves.set("autosave_enabled", false)
	root.get_node("SaveMirror").set("folder_override", DIR + "/mirror/")
	root.get_node("GamePhotos").set("folder_override", DIR + "/photos/")
	camp.set("profiles_dir", DIR + "/profiles/")
	ProjectSettings.set_setting("anima/flora/density", 0.25)
	ProjectSettings.set_setting("anima/flora/jungle_radius", 300.0)
	var legacy_hub: Array = wp.call("in_region", "hub", false)

	var cr: Dictionary = camp.call("create_profile", {"name": "Travel Tester", "body": "warrior_orange"})
	var ok_start: bool = await ld.call("start_game", {"profile": str(cr.get("profile", "")), "uid": str(cr.get("uid", "")), "spawn": "opening_home"})
	await _frames(20)
	var player := get_first_node_in_group(&"player") as CharacterBody3D
	var map := _map()
	_check(bool(cr.get("ok", false)) and ok_start and player != null and map != null and current_scene.scene_file_path == HUB and bool(camp.call("is_active")),
		"an adventure profile is playing in the hub with its map", str(cr))
	if player == null or map == null:
		return _end()
	var cmb: Node = player.get_node_or_null(^"combat")
	if cmb:
		cmb.set("_invuln_until", 1.0e9)

	# --- the adventure's places ---
	var cd: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/map/hub_places_campaign.json"))
	var want_n := (cd["places"] as Array).size()
	var hub_wps: Array = wp.call("in_region", "hub", false)
	var all_campaign := hub_wps.size() == want_n
	for w: Dictionary in hub_wps:
		all_campaign = all_campaign and bool(w.get("campaign", false))
	_check(bool(map.get("campaign_map")) and (map.get("places") as Array).size() == want_n and all_campaign,
		"the map and Waypoints read hub_places_campaign.json in the adventure", "%d map places, %d hub waypoints (file %d)" % [(map.get("places") as Array).size(), hub_wps.size(), want_n])

	# --- graves are waypoints ---
	var gss := load(GS_PATH) as GDScript
	var gs: Node = gss.call("service", root.get_child(0)) as Node if gss else null
	await _frames(2)
	var bad: PackedStringArray = PackedStringArray()
	var covered := 0
	if gs:
		for gid: String in gs.call("grave_ids"):
			var g: Dictionary = gs.call("grave", gid)
			if not bool(g.get("eligible", false)):
				continue
			var hit: Array[Dictionary] = []
			for w: Dictionary in hub_wps:
				if (w.get("grave_ids", []) as Array).has(gid):
					hit.append(w)
			if hit.size() != 1:
				bad.append("%s on %d places" % [gid, hit.size()])
				continue
			var gw: Dictionary = hit[0]
			if _flat(Vector3(float(gw["x"]), 0.0, float(gw["z"])), g["pos"] as Vector3) > 0.5 or bool((gw["flags"] as Dictionary)["no_respawn"]) or str(gw.get("site_kind", "")) != "waygrave":
				bad.append("%s place %s" % [gid, str(gw["id"])])
				continue
			covered += 1
	var sites_no_respawn := true
	for w: Dictionary in hub_wps:
		if str(w.get("site_kind", "")) != "waygrave" and not bool((w["flags"] as Dictionary)["no_respawn"]):
			sites_no_respawn = false
	_check(gs != null and covered >= 10 and bad.is_empty() and sites_no_respawn,
		"every GraveService grave is one waypoint at its canon spot (respawn on); sites are not respawn spots", "%d graves %s" % [covered, str(bad)])

	# --- reveal and discover-to-unlock ---
	var home_id := "waypoint.hub.homestead"
	var r02_id := "waypoint.hub.grave_r02"
	var i_r02 := _place_index(map, "grave_r02")
	var shown: Array[String] = []
	for i in (map.get("places") as Array).size():
		if bool(map.call("_place_visible", i)):
			shown.append(str(((map.get("places") as Array)[i] as Dictionary)["id"]))
	_check(shown.has("homestead") and shown.has("open_grave_road") and not shown.has("grave_r02") and not shown.has("confluence"),
		"at class level 1 the map shows the opening places, not the uplands or the city", str(shown))
	_check(bool(wp.call("is_unlocked", home_id)) and bool(wp.call("can_fast_travel", home_id)) and not bool(wp.call("can_fast_travel", r02_id)),
		"the homestead is open from the start; the Lantern Uplands waygrave is not")
	var p0 := player.global_position
	map.call("_travel", i_r02)
	var refused_map := not bool(map.call("fast_travel", i_r02))
	var refused_wp := not bool(wp.call("travel_to", r02_id))
	await _secs(0.5)
	_check(refused_map and refused_wp and player.global_position.distance_to(p0) < 0.5 and not bool(ld.get("showing")),
		"an undiscovered place: map click only selects, FAST TRAVEL and travel_to refuse, nobody moves", "moved %.2f m" % player.global_position.distance_to(p0))
	var r02w: Dictionary = wp.call("get_waypoint", r02_id)
	var hit_ids: Array = wp.call("check_touch", "hub", Vector3(float(r02w["x"]), float(r02w["y"]), float(r02w["z"]) + 5.0))
	map.call("set_open", true)
	await _frames(2)
	map.call("_travel", i_r02)
	_check(hit_ids.has(r02_id) and bool(wp.call("can_fast_travel", r02_id)) and bool(map.call("_place_visible", i_r02)) and int(map.get("selected")) == i_r02,
		"walking within 8 m discovers it: fast travel opens and the map shows and selects it", str(hit_ids))
	var d03_id := "waypoint.hub.grave_d03"
	var f: Dictionary = camp.call("submit_now", "ctravel-discover-d03", {"type": "flag", "flag": "discovered:" + d03_id, "save": false})
	await _frames(2)
	_check(bool(f.get("ok", false)) and bool(wp.call("is_unlocked", d03_id)) and bool(wp.call("can_fast_travel", d03_id)),
		"a Campaign discovered: flag opens a place too (mirrored into the Waypoints set)", str(f))
	var disc: Array = (wp.call("discoveries_state") as Dictionary).get("waypoints", [])
	_check(disc.has(r02_id), "the discovery is in the save's discoveries section", str(disc))

	# --- fast travel under the loading screen ---
	var saw_screen := false
	var go := bool(map.call("fast_travel", i_r02))
	var t0 := Time.get_ticks_msec()
	var trip: Dictionary = {}
	while Time.get_ticks_msec() - t0 < 25000:
		await process_frame
		if bool(ld.get("showing")):
			saw_screen = true
		trip = wp.get("last_trip")
		if bool(trip.get("ok", false)) and not bool(ld.get("showing")) and saw_screen:
			break
	await _frames(10)
	var target := Vector3(float(r02w["x"]), 0.0, float(r02w["z"]))
	var th := RouteFollower.terrain_y(player, player.global_position.x, player.global_position.z)
	var off := _flat(player.global_position, target)
	_check(go and saw_screen and bool(trip.get("ok", false)) and not bool(ld.get("showing")) and off < 8.0 and is_finite(th) and absf(player.global_position.y - th) < 2.0,
		"fast travel to the discovered waygrave: loading screen up, then the player stands there", "%.1f m from it, %.2f m above terrain, on_ground %s, %s" % [off, player.global_position.y - th if is_finite(th) else NAN, str(trip.get("on_ground")), str(trip.get("info"))])
	_check(not bool(map.call("travel_to_region", "nile")) and not AnimaTravel.is_busy(), "region travel stays closed in the adventure")

	# --- routes ---
	var fit: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/canon/terrain_fit.json"))
	var anchors: Dictionary = {}
	for rec: Variant in fit["records"]:
		var rd: Dictionary = rec
		if ANCHORS.has(str(rd["id"])):
			var sx: Array = rd["survey_xyz"]
			anchors[str(rd["id"])] = Vector3(float(sx[0]), float(sx[1]), float(sx[2]))
	var ids: Array = wp.call("route_ids")
	_check(str(ids) == str(["ROUTE01", "ROUTE02"]), "the adventure has ROUTE01 and ROUTE02", str(ids))
	for rid: String in ["ROUTE01", "ROUTE02"]:
		var r: Dictionary = wp.call("route", rid)
		if r.is_empty():
			_check(false, rid + " exists")
			continue
		var pts: PackedVector3Array = wp.call("route_points", rid)
		var a: Vector3 = anchors.get(str(r["from"]), Vector3.INF)
		var b: Vector3 = anchors.get(str(r["to"]), Vector3.INF)
		var length := 0.0
		for k in pts.size() - 1:
			length += _flat(pts[k], pts[k + 1])
		var holes := 0
		var worst := 0.0
		var worst_at := Vector3.ZERO
		var steep_m := 0.0
		var prev := Vector3(NAN, NAN, NAN)
		var walked := 0.0
		for k in pts.size() - 1:
			var seg := _flat(pts[k], pts[k + 1])
			var n := maxi(1, ceili(seg / 2.0))
			for j in n:
				var q := pts[k].lerp(pts[k + 1], float(j) / float(n))
				var h := RouteFollower.terrain_y(player, q.x, q.z)
				if not is_finite(h):
					holes += 1
					prev = Vector3(NAN, NAN, NAN)
					continue
				q.y = h
				if is_finite(prev.y):
					var dd := _flat(prev, q)
					if dd >= 0.5:
						var g := absf(h - prev.y) / dd
						walked += dd
						if g > worst:
							worst = g
							worst_at = q
						if g > 0.6:
							steep_m += dd
				prev = q
		_check(_flat(pts[0], a) < 5.0 and _flat(pts[pts.size() - 1], b) < 5.0 and absf(length - float(r["length_m"])) < 0.01 * float(r["length_m"]),
			"%s runs %s -> %s (%.0f m; canon straight line %s m)" % [rid, str(r["from"]), str(r["to"]), length, str((cd["routes"] as Dictionary)[rid].get("canon_straight_m", "?"))],
			"ends %.1f / %.1f m from the anchors" % [_flat(pts[0], a), _flat(pts[pts.size() - 1], b)])
		_check(holes == 0 and worst <= tan(deg_to_rad(46.0)),
			"%s: installed terrain under every 2 m, no hole, steepest grade %.2f at (%.0f, %.0f) (player walks 46 degrees = 1.04), %.0f m above 0.6" % [rid, worst, worst_at.x, worst_at.z, steep_m],
			"%d holes, %.0f m sampled" % [holes, walked])

	# --- steering through RouteFollower ---
	for rid: String in ["ROUTE02", "ROUTE01"]:
		var pts: PackedVector3Array = wp.call("route_points", rid)
		if pts.size() < 2:
			continue
		var actor := Node3D.new()
		actor.name = "CTravelWalker_" + rid
		current_scene.add_child(actor)
		actor.global_position = pts[0]
		var fol: Node = wp.call("steer_route", actor, rid, 400.0)
		var arrived := [false]
		if fol:
			fol.connect(&"arrived", func() -> void: arrived[0] = true)
		var max_dev := 0.0
		var max_off := 0.0
		var frames := 0
		while fol and not arrived[0] and frames < 2400:
			await physics_frame
			frames += 1
			if frames % 10 == 0:
				var h := RouteFollower.terrain_y(actor, actor.global_position.x, actor.global_position.z)
				if is_finite(h):
					max_dev = maxf(max_dev, absf(actor.global_position.y - h))
				max_off = maxf(max_off, float((wp.call("route_progress", rid, actor.global_position) as Dictionary).get("off_m", INF)))
		var end_off := _flat(actor.global_position, pts[pts.size() - 1])
		_check(fol != null and arrived[0] and end_off < 3.0 and max_dev < 2.5 and max_off < 1.0,
			"steer_route walks an actor the whole of %s with RouteFollower on the ground" % rid,
			"%d frames, %.0f m walked, end %.1f m off, ground deviation max %.2f m, line offset max %.2f m" % [frames, float(fol.get("travelled_m")) if fol else 0.0, end_off, max_dev, max_off])
		actor.queue_free()

	# --- leaving the adventure ---
	camp.call("leave_profile")
	await _frames(3)
	var back: Array = wp.call("in_region", "hub", false)
	_check(not bool(map.get("campaign_map")) and back.size() == legacy_hub.size() and (map.get("places") as Array).size() == legacy_hub.size()
		and not (wp.call("get_waypoint", "waypoint.hub.clearing") as Dictionary).is_empty() and (wp.call("get_waypoint", home_id) as Dictionary).is_empty(),
		"after leave_profile the map and Waypoints are the legacy hub places again", "%d / %d (legacy %d)" % [back.size(), (map.get("places") as Array).size(), legacy_hub.size()])

	_check(catcher.ours.is_empty(), "no script errors or warnings from the travel files", " / ".join(catcher.ours).left(800))
	_end()


func _end() -> void:
	print("CTRAVEL RESULT %s  (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
