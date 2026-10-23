extends SceneTree
## Story NPCs, provisional placements and route steering (build-1-40 B3, 2026-10-20). Suite job "npcs", prefix NPCS.
##   python -I tests/run_suite.py --job npcs
## A new adventure (scratch profile) starts at the homestead in the hub; the test mounts scripts/campaign/npc_spawner.gd
## itself when hub_main.gd has no line for it yet. Checks: every story NPC the stage scripts name up to level 40 (giver,
## turn-in, talk / choose / escort target) and the origin family spawn; every station of every NPC and every one of
## D3's 26 MK_* markers and 38 OBJ_S* objects settles on the ground (Terrain3D height, or the authored floor), dry,
## within reach of its site; the family stands round the table on the house floor with the family_binding body;
## Bartle is hidden before the clash; every NPC body loads with a STAND-IN label; use() / use_hint() /
## interact_position() hand off to the dialogue runner; RouteFollower walks a terrain_fit route without leaving the
## ground, the wagon path runs bay A then bay B, the escort rule moves at 2.2 m/s and holds at 18 m, and the leash
## brings an actor back. Saves, roster, inventory and profiles live in a scratch user:// folder.

const DIR := "user://npcs_test"
const HUB := "res://scenes/hub/hub_main.tscn"
const MAIN := "res://data/campaign/stage_scripts_main.json"
const SIDE := "res://data/campaign/stage_scripts_side.json"
const RouteFollowerScript := preload("res://scripts/campaign/route_follower.gd")
const SpawnerScript := preload("res://scripts/campaign/npc_spawner.gd")
const StandIn := preload("res://scripts/campaign/standin_actor.gd")
const InteractionScript := preload("res://scripts/campaign/interaction.gd")
const FAMILY: Array[String] = ["ROLE_PARENT_A", "ROLE_PARENT_B", "ROLE_BROTHER", "ROLE_SISTER"]
const TABLE := Vector3(-1498.8, -14.125, 903.0)
const NEAR_SITE_M := 75.0
const OURS: Array[String] = ["scripts/campaign/npc_spawner.gd", "scripts/campaign/story_npc.gd", "scripts/campaign/route_follower.gd",
	"scripts/campaign/standin_actor.gd", "tests/campaign/test_npcs.gd"]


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
var sp: Node3D = null
## terrain_fit site id -> {at: Vector3, water: float} for the sites canon measured as wet (P01, W01, ...).
var wet_sites: Dictionary = {}


func _initialize() -> void:
	catcher.files = OURS
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("NPCS %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _frames(n: int) -> void:
	for _i in n:
		await process_frame


func _phys(n: int) -> void:
	for _i in n:
		await physics_frame


func _isolate() -> void:
	for sub: String in ["characters", "saves", "mirror", "photos", "profiles"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR.path_join(sub)))
	var roster := root.get_node("CharacterRoster")
	roster.set("path", DIR + "/characters/roster.json")
	roster.set("saves_dir_override", DIR + "/saves/")
	roster.call("load_roster")
	var inv := root.get_node("Inventory")
	(inv.get("bags") as Dictionary).clear()
	inv.set("path", DIR + "/characters/inventory.json")
	var saves := root.get_node("SaveManager")
	saves.set("save_dir", DIR + "/saves/")
	saves.set("autosave_enabled", false)
	root.get_node("SaveMirror").set("folder_override", DIR + "/mirror/")
	root.get_node("GamePhotos").set("folder_override", DIR + "/photos/")
	root.get_node("Campaign").set("profiles_dir", DIR + "/profiles/")
	ProjectSettings.set_setting("anima/flora/density", 0.25)
	ProjectSettings.set_setting("anima/flora/jungle_radius", 300.0)


func _json(path: String) -> Variant:
	var f := FileAccess.open(path, FileAccess.READ)
	return JSON.parse_string(f.get_as_text()) if f else null


func _ray(from: Vector3, to: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(from, to)
	return (current_scene as Node3D).get_world_3d().direct_space_state.intersect_ray(q)


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _descendant_of(o: Object, top: Node) -> bool:
	var n := o as Node
	while n:
		if n == top:
			return true
		n = n.get_parent()
	return false


## The people the stage scripts need up to level 40, computed here from the data (not from placements.json).
func _required() -> Array[String]:
	var want: Dictionary = {}
	for f: String in FAMILY:
		want[f] = true
	for path: String in [MAIN, SIDE]:
		var d: Dictionary = _json(path)
		for r: Variant in d.get("records", []):
			var rec := r as Dictionary
			if int((rec.get("level_band", [0]) as Array)[0]) > 40:
				continue
			var cands: Array = [rec.get("giver"), rec.get("turn_in")]
			var ob: Dictionary = rec.get("objective", {})
			if ["talk", "choose", "escort"].has(str(ob.get("type", ""))):
				cands.append_array(ob.get("targets", []))
			for c: Variant in cands:
				var s := str(c) if c != null else ""
				if s.begins_with("NPC") or s.begins_with("ROLE_"):
					want[s] = true
	var out: Array[String] = []
	for k: Variant in want:
		out.append(str(k))
	out.sort()
	return out


## On the ground: on an authored floor (a collider just below) or at the Terrain3D height.
func _grounded(pos: Vector3, on_floor: bool) -> String:
	if on_floor:
		var hit := _ray(pos + Vector3(0, 0.5, 0), pos + Vector3(0, -1.0, 0))
		if hit.is_empty() or absf((hit["position"] as Vector3).y - pos.y) > 0.08:
			return "no floor collider at the feet"
		return ""
	var t := RouteFollowerScript.terrain_y(sp, pos.x, pos.z)
	if not is_finite(t) or absf(t - pos.y) > 0.05:
		return "%.3f m off the terrain (%.3f)" % [pos.y - t, t]
	return ""


func _spot_ok(r: Dictionary, anchor_m: float) -> String:
	if not bool(r.get("ok", false)):
		return "not settled: " + str(r.get("why", ""))
	var pos: Vector3 = r["pos"]
	var g := _grounded(pos, bool(r.get("floor", false)))
	if g != "":
		return g
	var wy := SpawnerScript.water_y(sp, pos.x, pos.z)
	if is_finite(wy) and wy > pos.y + 0.1:
		return "in water"
	# independent of the water meshes: inside the footprint of a site canon measured as wet, the spot must be above that water level
	for k: Variant in wet_sites:
		var ws: Dictionary = wet_sites[k]
		if _flat(pos, ws["at"] as Vector3) <= float(ws["half"]) and pos.y < float(ws["water"]) - 0.05:
			return "below the canon water level of %s (%.2f < %.2f)" % [str(k), pos.y, float(ws["water"])]
	if _flat(pos, r["hint"] as Vector3) > 60.5:
		return "%.0f m from its placement" % _flat(pos, r["hint"] as Vector3)
	if anchor_m >= 0.0 and anchor_m > NEAR_SITE_M:
		return "%.0f m from its site" % anchor_m
	return ""


func _site(id: String) -> Variant:
	return root.get_node("QuestRunner").call("site_position", id)


func _run() -> void:
	await process_frame
	var camp := root.get_node_or_null("Campaign")
	_check(camp != null, "the Campaign autoload exists")
	if camp == null:
		return _end()
	_isolate()
	var tf: Dictionary = _json("res://data/canon/terrain_fit.json")
	for rec: Variant in tf.get("records", []):
		var m: Dictionary = {}
		if (rec as Dictionary).get("measurement") is Dictionary:
			m = (rec as Dictionary)["measurement"]
		var sxv: Variant = (rec as Dictionary).get("survey_xyz")
		var sx: Array = []
		if sxv is Array:
			sx = sxv
		if m.get("water_y") != null and m.get("wet_fraction") != null and float(m["wet_fraction"]) > 0.3 and sx.size() == 3:
			var half := 24.0
			if m.get("footprint_m") is Array and (m["footprint_m"] as Array).size() == 2:
				half = maxf(float((m["footprint_m"] as Array)[0]), float((m["footprint_m"] as Array)[1])) * 0.5
			wet_sites[str((rec as Dictionary).get("id", ""))] = {"at": Vector3(float(sx[0]), 0.0, float(sx[2])), "water": float(m["water_y"]), "half": half}
	var cr: Dictionary = camp.call("create_profile", {"name": "Npc Tester", "body": "warrior_orange"})
	var ok_start: bool = await root.get_node("Loader").call("start_game", {"profile": str(cr.get("profile", "")), "uid": str(cr.get("uid", "")), "spawn": "opening_home"})
	await _frames(30)
	var player := get_first_node_in_group(&"player") as CharacterBody3D
	_check(bool(cr.get("ok", false)) and ok_start and player != null and current_scene != null and current_scene.scene_file_path == HUB,
		"a new adventure is playing in the hub", str(cr))
	if player == null or current_scene == null:
		return _end()

	# --- the module ---
	sp = current_scene.get_node_or_null("CampaignNpcs") as Node3D
	if sp == null:
		print("NPCS INFO  hub_main.gd does not mount npc_spawner.gd yet; the test mounts it")
		sp = SpawnerScript.new()
		current_scene.add_child(sp)
	var t0 := Time.get_ticks_msec()
	while not bool(sp.call("is_settled")) and Time.get_ticks_msec() - t0 < 10000:
		await process_frame
	await _frames(3)
	_check(bool(sp.call("is_settled")), "the spawner built and settled its placements", "%d ms, %s" % [Time.get_ticks_msec() - t0, str(sp.get("last_error"))])
	if not bool(sp.call("is_settled")):
		return _end()

	# --- every required NPC spawns, on the ground near its site, at every station ---
	var required := _required()
	var npcs: Dictionary = sp.get("npcs")
	var missing: Array[String] = []
	var bad: Array[String] = []
	var worst := 0.0
	var stations := 0
	for id: String in required:
		if not npcs.has(id):
			missing.append(id)
			continue
		for r: Dictionary in sp.call("station_report", id):
			stations += 1
			var sitep: Variant = _site(str(r["anchor"]))
			var am := _flat(r["pos"] as Vector3, sitep as Vector3) if sitep != null else -1.0
			worst = maxf(worst, am)
			var why := _spot_ok(r, am)
			if why != "":
				bad.append("%s#%d %s: %s" % [id, int(r["index"]), str(r["anchor"]), why])
	_check(missing.is_empty() and required.size() >= 24, "every story NPC up to level 40 and the family has a spawned node",
		"%d required, missing %s" % [required.size(), str(missing)])
	_check(bad.is_empty() and stations >= required.size(), "every station of every NPC settles on the ground, dry, near its site",
		"%d stations, farthest %.1f m from its anchor; %s" % [stations, worst, " | ".join(bad).left(900)])

	# --- the family round the table, on the house floor, with the origin's family_binding body ---
	await _frames(20)
	var home := current_scene.get_node_or_null("Homestead")
	var origin := str((camp.get("state") as Dictionary).get("origin", ""))
	if origin == "":
		origin = "ORIGIN_HUMAN"
	var fam_bad: Array[String] = []
	for role: String in FAMILY:
		var n := npcs.get(role) as Node3D
		if n == null:
			fam_bad.append(role + " missing")
			continue
		var hit := _ray(n.global_position + Vector3(0, 0.6, 0), n.global_position + Vector3(0, -1.0, 0))
		var on_floor := not hit.is_empty() and home != null and _descendant_of(hit.get("collider"), home) and absf((hit["position"] as Vector3).y - n.global_position.y) < 0.1
		var row: Dictionary = n.get("binding_row")
		var want := str(StandIn.family_binding_or_default(origin, role).get("role", "?"))
		if not n.visible or _flat(n.global_position, TABLE) > 4.5 or not on_floor or str(row.get("role", "")) != want:
			fam_bad.append("%s visible=%s at %s floor=%s body=%s (want %s)" % [role, n.visible, str(n.global_position), on_floor, str(row.get("role", "")), want])
	_check(fam_bad.is_empty(), "the family (family_binding(origin, ROLE_*)) stands round the table on the homestead floor", " | ".join(fam_bad))
	var bartle := npcs.get("NPC001") as Node3D
	_check(bartle != null and not bartle.visible and int(bartle.get("station")) == -1, "Bartle is hidden until the clash is over (MQ01_06_complete)",
		str(bartle.get("station")) if bartle else "missing")

	# --- bodies: every NPC's stand-in loads, labelled ---
	var body_bad: Array[String] = []
	for id: String in required:
		var n := npcs.get(id) as Node3D
		if n == null:
			continue
		if not bool(n.call("ensure_model")):
			body_bad.append(id + " no model")
			continue
		var body := n.get("body") as Node3D
		var lbl := body.get_node_or_null("StandInLabel") as Label3D
		if lbl == null or not lbl.text.begins_with("STAND-IN") or n.get_node_or_null("NameTag") == null:
			body_bad.append(id + " label/tag")
	_check(body_bad.is_empty(), "every NPC body is a labelled stand-in with a name tag", str(body_bad))

	# --- the 26 MK_* markers and 38 OBJ_S* objects ---
	var side: Dictionary = _json(SIDE)
	var ids: Array[String] = []
	for k: Variant in (side.get("provisional_ids", {}) as Dictionary):
		if str(k).begins_with("MK_") or str(k).begins_with("OBJ_S"):
			ids.append(str(k))
	var mk := 0
	var ob := 0
	var obj_bad: Array[String] = []
	var obj_worst := 0.0
	for id: String in ids:
		var r: Dictionary = sp.call("object_report", id)
		if r.is_empty() or sp.call("object_node", id) == null:
			obj_bad.append(id + " not spawned")
			continue
		if id.begins_with("MK_"):
			mk += 1
		else:
			ob += 1
		var moved := _flat(r["pos"] as Vector3, r["hint"] as Vector3)
		obj_worst = maxf(obj_worst, moved)
		var why := _spot_ok(r, -1.0)
		var node := sp.call("object_node", id) as Node3D
		if why == "" and node.global_position.distance_to(r["pos"] as Vector3) > 0.01:
			why = "node not at its settled spot"
		if why != "":
			obj_bad.append("%s %s: %s" % [id, str(r["anchor"]), why])
	_check(mk == 26 and ob == 38 and obj_bad.is_empty(), "the 26 MK_* markers and 38 OBJ_S* objects are placed on dry ground",
		"MK %d, OBJ_S %d, farthest %.1f m from its placement hint; %s" % [mk, ob, obj_worst, " | ".join(obj_bad).left(900)])

	# --- use(), use_hint(), interact_position(): hand-off to the dialogue runner ---
	var dr := InteractionScript.runner(self)
	await _frames(3)
	var pa := npcs.get("ROLE_PARENT_A") as Node3D
	var hint := ""
	var ip := Vector3.ZERO
	if pa != null:
		hint = str(pa.call("use_hint"))
		ip = pa.call("interact_position")
	_check(pa != null and hint.contains("Talk to") and ip.is_equal_approx(pa.global_position + Vector3(0, 1, 0)),
		"a story NPC has use_hint() and interact_position()", "%s / %s" % [hint, str(ip)])
	if dr != null and pa != null:
		pa.call("use")
		await _frames(3)
		var conv: Dictionary = dr.get("conv")
		_check(bool(dr.call("is_open")) and (conv.get("speakers", []) as Array).has("ROLE_PARENT_A"), "use() hands the talk to the dialogue runner",
			str(conv.get("key", "")))
		dr.call("close", true)
	else:
		_check(false, "use() hands the talk to the dialogue runner", "no runner")
	var person := sp.call("object_node", "OBJ_S01_BORROWER_A") as Node3D
	_check(person != null and person.has_method("use") and str(person.call("use_hint")).contains("Talk to") and str(person.get("kind")) == "interact",
		"a STAND-IN PERSON object reads 'Talk to' and reports an interact event", str(person.call("use_hint")) if person else "missing")

	# --- RouteFollower on a terrain_fit route: never leaves the ground ---
	var hz := Engine.physics_ticks_per_second
	var pts := RouteFollowerScript.route_points("FIT_SITE_OPEN_HOME_SITE_OPEN_TRAIL").slice(3)
	_check(pts.size() >= 8, "terrain_fit route FIT_SITE_OPEN_HOME_SITE_OPEN_TRAIL loads", str(pts.size()))
	if pts.size() >= 2:
		var a := Node3D.new()
		a.name = "RouteProbe"
		current_scene.add_child(a)
		a.global_position = Vector3(pts[0].x, RouteFollowerScript.ground_y(a, pts[0].x, pts[0].z, pts[0].y), pts[0].z)
		var f: Node = RouteFollowerScript.new()
		a.add_child(f)
		var got := [false]
		f.connect("arrived", func() -> void: got[0] = true)
		f.call("follow", pts, 6.0)
		var max_gap := 0.0
		var max_drop := 0.0
		var misses := 0
		var last_y := a.global_position.y
		var frames := 0
		while not bool(got[0]) and frames < hz * 30:
			await physics_frame
			frames += 1
			var hit := _ray(a.global_position + Vector3(0, 1.0, 0), a.global_position + Vector3(0, -3.0, 0))
			if hit.is_empty():
				misses += 1
			else:
				max_gap = maxf(max_gap, absf((hit["position"] as Vector3).y - a.global_position.y))
			max_drop = maxf(max_drop, last_y - a.global_position.y)
			last_y = a.global_position.y
		_check(bool(got[0]) and _flat(a.global_position, pts[pts.size() - 1]) < 0.3, "the follower walks the route to its end",
			"%d frames, %.1f m walked" % [frames, float(f.get("travelled_m"))])
		_check(misses == 0 and max_gap < 0.2 and max_drop < 0.5, "it stays on the ground the whole way (no fall, no float)",
			"largest gap to the collider below %.3f m, largest drop in one frame %.3f m, frames without ground %d" % [max_gap, max_drop, misses])

		# --- escort rule: 2.2 m/s, holds while the watched node is more than 18 m away, goes again inside 15 m ---
		var esc: Dictionary = (sp.get("escort_rows") as Dictionary).get("OPEN_WAGON", {})
		var speed := float(esc.get("speed_mps", 0.0))
		a.global_position = Vector3(pts[0].x, RouteFollowerScript.ground_y(a, pts[0].x, pts[0].z, pts[0].y), pts[0].z)
		var watch := Node3D.new()
		current_scene.add_child(watch)
		watch.global_position = a.global_position
		f.set("wait_for", watch)
		f.set("wait_m", float(esc.get("wait_m", 0.0)))
		f.set("resume_m", float(esc.get("resume_m", 0.0)))
		f.call("follow", pts, speed)
		await _phys(hz * 2)
		var v := float(f.get("travelled_m")) / 2.0
		_check(absf(speed - 2.2) < 0.001 and absf(v - 2.2) < 0.12, "the wagon escort moves at 2.2 m/s", "%.3f m/s (row %.1f)" % [v, speed])
		var guard := 0
		while not bool(f.get("waiting")) and guard < hz * 15:
			await physics_frame
			guard += 1
		var held := a.global_position
		var dist := _flat(held, watch.global_position)
		await _phys(hz)
		_check(bool(f.get("waiting")) and dist > 17.9 and dist < 18.3 and held.distance_to(a.global_position) < 0.01,
			"it holds once the player is more than 18 m away", "%.2f m, moved %.3f m while holding" % [dist, held.distance_to(a.global_position)])
		watch.global_position = a.global_position
		var before := float(f.get("travelled_m"))
		await _phys(int(hz / 2.0))
		_check(not bool(f.get("waiting")) and float(f.get("travelled_m")) > before + 0.5, "it goes on when the player catches up",
			"%.2f m in 0.5 s" % (float(f.get("travelled_m")) - before))
		f.call("stop")
		f.set("wait_for", null)

		# --- leash: beyond the radius the actor walks back ---
		var anchor := pts[pts.size() - 1]
		a.global_position = Vector3(anchor.x + 25.0, RouteFollowerScript.ground_y(a, anchor.x + 25.0, anchor.z, anchor.y), anchor.z)
		var back := [false]
		f.connect("leash_returned", func() -> void: back[0] = true)
		f.call("set_leash", anchor, 10.0, 3.0)
		guard = 0
		while not bool(back[0]) and guard < hz * 12:
			await physics_frame
			guard += 1
		_check(bool(back[0]) and _flat(a.global_position, anchor) <= 10.0, "the leash brings an actor back inside its radius",
			"%.2f m from the anchor after %.1f s" % [_flat(a.global_position, anchor), float(guard) / float(hz)])
		f.call("clear_leash")
		a.queue_free()
		watch.queue_free()

	# --- the wagon's escort path: from its bay on the road, through bay A, to bay B ---
	var wagon := sp.call("escort_actor", "OPEN_WAGON") as Node3D
	var wp: PackedVector3Array = sp.call("escort_path", "OPEN_WAGON", "OPEN_WAGON_BAY_B")
	var bay_a: Variant = _site("OPEN_WAGON_BAY_A")
	var bay_b: Variant = _site("OPEN_WAGON_BAY_B")
	var length := 0.0
	var near_a := INF
	for i in wp.size():
		if i > 0:
			length += _flat(wp[i - 1], wp[i])
		if bay_a != null:
			near_a = minf(near_a, _flat(wp[i], bay_a as Vector3))
	_check(wagon != null and wp.size() >= 10 and bay_b != null and _flat(wp[0], wagon.global_position) < 1.0 and _flat(wp[wp.size() - 1], bay_b as Vector3) < 1.0
		and near_a < 3.0 and length > 150.0 and length < 400.0, "the wagon path follows the terrain_fit road: its bay, bay A, then bay B",
		"%d points, %.0f m, %.1f m from bay A" % [wp.size(), length, near_a])

	_check(catcher.ours.is_empty(), "no script errors or warnings from the spawner, story NPC, route follower or stand-in scripts", " / ".join(catcher.ours).left(900))
	camp.call("leave_profile")
	_end()


func _end() -> void:
	print("NPCS RESULT %s  (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
