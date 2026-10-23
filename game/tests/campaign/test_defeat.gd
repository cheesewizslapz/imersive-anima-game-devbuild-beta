extends SceneTree
## Defeat and graves test (build-1-40 B7, 2026-10-20). Suite job "defeat", prefix DEFEAT, tier core.
##   python -I tests/run_suite.py --job defeat
## Part A (no world): the grave service's canon graves for levels 1-40 at their terrain_fit positions (and the same
##   spots as the travel points), all eligible; the nearest grave by walking distance (never shorter than the straight
##   line, equal to a brute-force search, ties by stable id); the dungeon reset rules (Active room only for D01-D03,
##   Failed room on wipe for D13, nothing while a participant stands); the instance memorials (entrance fallback,
##   secured inner memorials saved in Campaign, one-way passages walked only their own way).
## Part B (the hub through the real Loader): a campaign player with a cooldown deadline, a buff, a shield, an aura,
##   resource, a bag item and two campaign individuals is knocked out near the opening camp. They wake at
##   OPEN_GRAVE_CAMP at 25% health, outside combat (no regen in the first seconds), with every cooldown deadline, the
##   whole bag, the gear, copper and class XP unchanged, the buff, shield and aura gone and the resource at its idle
##   value; the damaged individual near the fall is reset, the far one is untouched; Campaign holds the recovery
##   (one revision, one critical checkpoint whose player stands at the grave).
## Part C: Loader.latest_slot_of skips a newer save with a mixed campaign revision and one from another adventure.
## Autoloads are reached through root.get_node (this file compiles before they exist).

const DIR := "user://defeat_test"
const OURS: Array[String] = ["scripts/campaign/grave_service.gd", "scripts/combat/player_combat.gd", "scripts/ui/loader.gd",
	"tests/campaign/test_defeat.gd"]
const GS_PATH := "res://scripts/campaign/grave_service.gd"
const WANT_GRAVES: Array[String] = ["GRAVE_D01", "GRAVE_D02", "GRAVE_D03", "GRAVE_D13", "GRAVE_R01", "GRAVE_R02", "GRAVE_R03",
	"OPEN_GRAVE_CAMP", "OPEN_GRAVE_HOME", "OPEN_GRAVE_ROAD"]
const CAMP_GRAVE := Vector3(-1412.0, -18.51, 989.0)
const FALL_AT := Vector3(-1395.0, -18.0, 996.0)


class Catcher extends Logger:
	var ours: PackedStringArray = PackedStringArray()
	var files: Array[String] = []

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		for f: String in files:
			# player_combat and loader carry older warnings that are not ours: warnings count only for the new files
			if error_type == ERROR_TYPE_WARNING and not (f.contains("grave_service") or f.contains("test_defeat")):
				continue
			if file.contains(f) or code.contains(f) or rationale.contains(f):
				ours.append("%s %s:%d %s %s" % ["WARNING" if error_type == ERROR_TYPE_WARNING else "ERROR", file, line, code, rationale])
				return

	func _log_message(_message: String, _error: bool) -> void:
		pass


var catcher: Catcher = Catcher.new()
var fails := 0
var camp: Node
var gs: Node
var woke := false


func _initialize() -> void:
	catcher.files = OURS
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("DEFEAT %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _frames(n: int) -> void:
	for _i: int in n:
		await process_frame


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _run() -> void:
	await process_frame
	var roster := root.get_node("CharacterRoster")
	var saves := root.get_node("SaveManager")
	var inv := root.get_node("Inventory")
	camp = root.get_node_or_null("Campaign")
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

	var cr: Dictionary = camp.call("create_profile", {"name": "Grave Tester", "body": "warrior_orange"})
	await _frames(3)
	_check(bool(cr.get("ok", false)) and bool(camp.call("is_active")), "a new adventure profile is active", str(cr))
	var gss := load(GS_PATH) as GDScript
	gs = gss.call("service", root.get_child(0)) as Node if gss else null
	_check(gs != null and gs == (gss.call("service", root.get_child(0)) as Node), "GraveService.service gives one service", str(gs))
	if gs == null:
		return _end()
	await _frames(2)
	_part_a()
	await _part_b(cr)
	await _part_c(cr)
	_end()


func _part_a() -> void:
	var ids: Array = gs.call("grave_ids")
	_check(str(ids) == str(WANT_GRAVES), "the graves of levels 1-40: the three opening graves, R01-R03 and the waygraves of D13, D01-D03", str(ids))
	var bad: PackedStringArray = PackedStringArray()
	var fit: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/canon/terrain_fit.json"))
	for rec: Variant in fit["records"]:
		var rd: Dictionary = rec
		if not WANT_GRAVES.has(str(rd["id"])):
			continue
		var g: Dictionary = gs.call("grave", str(rd["id"]))
		var sx: Array = rd["survey_xyz"]
		if g.is_empty() or not bool(g["eligible"]) or (g["pos"] as Vector3).distance_to(Vector3(float(sx[0]), float(sx[1]), float(sx[2]))) > 0.001:
			bad.append(str(rd["id"]))
	for sp: String in ["opening_grave_home", "opening_grave_camp", "opening_grave_road"]:
		var tp: Vector3 = AnimaTravelPoints.arrival_transform("hub", sp).origin
		var g: Dictionary = gs.call("grave", sp.to_upper().replace("OPENING_", "OPEN_"))
		if g.is_empty() or _flat(tp, g["pos"] as Vector3) > 0.01:
			bad.append(sp)
	_check(bad.is_empty() and is_equal_approx(float(gs.call("health_fraction")), 0.25),
		"every grave stands at its terrain_fit survey point (and the travel points agree), all eligible; respawn health 25%", str(bad))

	var spots := {"camp site": [Vector3(-1376.0, -18.363, 1004.0), "OPEN_GRAVE_CAMP"], "road site": [Vector3(-1236.0, -21.143, 1114.0), "OPEN_GRAVE_ROAD"],
		"D13 entrance": [Vector3(-1400.0, -39.401, 1390.0), "GRAVE_D13"], "D01 entrance": [Vector3(1784.0, -73.138, 1416.0), "GRAVE_D01"]}
	for k: String in spots.keys():
		var at: Vector3 = (spots[k] as Array)[0]
		var n: Dictionary = gs.call("nearest_grave", at)
		var brute := ""
		var brute_m := INF
		var shorter := false
		for gid: String in WANT_GRAVES:
			var w := float(gs.call("walking_distance", at, gid))
			var st := _flat(at, (gs.call("grave", gid) as Dictionary)["pos"] as Vector3)
			if w < st - 0.01:
				shorter = true
			if w < brute_m - 0.01 or (absf(w - brute_m) <= 0.01 and gid < brute):
				brute_m = w
				brute = gid
		_check(str(n.get("id", "")) == str((spots[k] as Array)[1]) and brute == str(n.get("id", "")) and not shorter and float(n["walk_m"]) >= float(n["straight_m"]),
			"from the %s the nearest grave by walking distance is %s (the same as a full search; no walk shorter than the straight line)" % [k, str((spots[k] as Array)[1])],
			"%s walk %.1f m straight %.1f m (search: %s)" % [str(n.get("id", "")), float(n.get("walk_m", -1.0)), float(n.get("straight_m", -1.0)), brute])
	var tie: Dictionary = gs.call("nearest_grave", Vector3(2950.0, 62.0, 2070.0))
	_check(str(tie.get("id", "")) == "GRAVE_D02", "two graves at one spot (GRAVE_D02 and GRAVE_R02): the stable id breaks the tie", str(tie.get("id", "")))

	_check(str(gs.call("reset_rule", "D01")) == "active_room" and str(gs.call("reset_rule", "D02")) == "active_room" and str(gs.call("reset_rule", "D03")) == "active_room"
		and str(gs.call("reset_rule", "D13")) == "failed_room_on_wipe" and str(gs.call("reset_rule", "D14")) == "",
		"canon reset rules: Active room only for D01-D03, Failed room on wipe for D13 (D14 is past level 40)")
	var p1: Dictionary = gs.call("reset_plan", "D01", "D01_ROOM02", "D01_ROOM03", 0)
	var p2: Dictionary = gs.call("reset_plan", "D13", "D13_ROOM02", "D13_ROOM04", 0)
	var p3: Dictionary = gs.call("reset_plan", "D01", "D01_ROOM02", "D01_ROOM03", 1)
	var p4: Dictionary = gs.call("reset_plan", "D13", "D13_ROOM02", "D13_ROOM04", 1)
	_check(str(p1["rooms"]) == str(["D01_ROOM03"]) and str(p2["rooms"]) == str(["D13_ROOM02"]) and (p3["rooms"] as Array).is_empty() and (p4["rooms"] as Array).is_empty(),
		"D01 resets only the active room; D13 resets only the room the wipe happened in; nothing resets while a participant stands",
		"%s %s %s %s" % [str(p1["rooms"]), str(p2["rooms"]), str(p3["rooms"]), str(p4["rooms"])])

	var origin := Transform3D(Basis.IDENTITY, Vector3(-1400.0, -60.0, 1390.0))
	var rev0 := int(camp.call("revision"))
	_check(bool(gs.call("enter_instance", "D13", origin, "D13#test")) and not bool(gs.call("enter_instance", "D99", origin)), "the D13 instance is entered (an unknown dungeon is not)")
	var room4 := origin * Vector3(97.0, -10.0, 31.0)
	var a: Dictionary = gs.call("plan_defeat", room4)
	var ent: Variant = gs.call("memorial_local", "D13", "entrance")
	_check(str(a.get("grave_id", "")) == "D13:entrance" and str(a.get("layer", "")) == "D13" and ent is Vector3
		and (a["transform"] as Transform3D).origin.distance_to(origin * (ent as Vector3)) < 0.01 and str(a["reset"]["rooms"]) == str(["D13_ROOM04"]),
		"in D13 with nothing secured a fall in the brood chamber returns to the entrance memorial and resets that room", "%s %s" % [str(a.get("grave_id", "")), str(a.get("reset", {}))])
	var s1 := bool(gs.call("secure_memorial", "D13", "secured mid-route"))
	var s2 := bool(gs.call("secure_memorial", "D13", "pre-boss"))
	var s3 := bool(gs.call("secure_memorial", "D13", "no such memorial"))
	var mem: Dictionary = (camp.call("section", "recovery") as Dictionary).get("memorials", {})
	_check(s1 and s2 and not s3 and str(mem.get("D13", [])) == str(["secured mid-route", "pre-boss"]) and int(camp.call("revision")) == rev0 + 2,
		"secured inner memorials are saved in Campaign (recovery.memorials), unknown ones refused", str(mem))
	var b: Dictionary = gs.call("plan_defeat", room4)
	var c: Dictionary = gs.call("plan_defeat", origin * Vector3(-5.0, 0.0, 0.0))
	_check(str(b.get("grave_id", "")) == "D13:pre-boss" and str(c.get("grave_id", "")) == "D13:entrance",
		"once secured, the nearest open memorial by walking wins (pre-boss for the brood chamber, the entrance for the threshold)", "%s / %s" % [str(b.get("grave_id", "")), str(c.get("grave_id", ""))])
	var in_l: Vector3 = ent
	var r4l := Vector3(97.0, -10.0, 31.0)
	var there := float(gs.call("instance_distance", "D13", in_l, r4l))
	var back := float(gs.call("instance_distance", "D13", r4l, in_l))
	(gs.get("_layouts") as Dictionary)["TEST_ONEWAY"] = {"rooms": [
		{"id": "A", "c": [0.0, 0.0], "s": [10.0, 10.0], "y": 0.0, "sockets": [{"id": "E", "side": "E", "off": 0.0}], "slots": []},
		{"id": "B", "c": [30.0, 0.0], "s": [10.0, 10.0], "y": 0.0, "sockets": [{"id": "W", "side": "W", "off": 0.0}], "slots": []}],
		"edges": [{"id": "AB", "a": "A.E", "b": "B.W", "kind": "oneway"}], "checkpoints": []}
	var fwd := float(gs.call("instance_distance", "TEST_ONEWAY", Vector3.ZERO, Vector3(30.0, 0.0, 0.0)))
	var rev := float(gs.call("instance_distance", "TEST_ONEWAY", Vector3(30.0, 0.0, 0.0), Vector3.ZERO))
	_check(there < INF and back < INF and is_equal_approx(fwd, 30.0) and rev == INF,
		"walking inside an instance follows the room graph: D13 entrance to brood chamber %.0f m, back %.0f m; a one-way passage is walked only its own way (%.0f m / %s)" % [there, back, fwd, str(rev)])
	gs.call("leave_instance")


func _part_b(cr: Dictionary) -> void:
	var uid := str(cr.get("uid", ""))
	var ok_start: bool = await root.get_node("Loader").call("start_game", {"profile": str(cr.get("profile", "")), "uid": uid, "spawn": "opening_home"})
	await _frames(20)
	var player := get_first_node_in_group(&"player") as CharacterBody3D
	_check(ok_start and player != null and bool(camp.call("is_active")), "the adventure plays in the hub")
	if player == null:
		return
	var cmb: Node = player.get_node_or_null(^"combat")
	var sk: Node = player.get_node_or_null(^"skills")
	var tries := 0
	while (cmb == null or sk == null or cmb.get("avatar") == null) and tries < 120:
		await process_frame
		tries += 1
		cmb = player.get_node_or_null(^"combat")
		sk = player.get_node_or_null(^"skills")
	if cmb == null or sk == null:
		_check(false, "the player has its combat and skills nodes")
		return
	var ads := root.get_node("AdventureSkills")
	var au: Node = ads.call("combat")
	var inv := root.get_node("Inventory")
	var eco := root.get_node("Economy")
	var roster := root.get_node("CharacterRoster")
	var saves := root.get_node("SaveManager")

	# to the opening camp
	TravelArrival.place(player, Transform3D(Basis.IDENTITY, FALL_AT), current_scene)
	await _frames(90)
	var fall := player.global_position
	var expect: Dictionary = gs.call("nearest_grave", fall)
	_check(str(expect.get("id", "")) == "OPEN_GRAVE_CAMP", "the player stands near the opening camp; its nearest grave is OPEN_GRAVE_CAMP", "%s at %s" % [str(expect.get("id", "")), str(fall)])

	# what the defeat must keep, and what it must clear
	var crec: Dictionary = ads.call("class_record", uid)
	if not (crec.get("cooldown_ready_utc_ms") is Dictionary):
		crec["cooldown_ready_utc_ms"] = {}
	var deadline := int(au.call("now_ms")) + 90000
	(crec["cooldown_ready_utc_ms"] as Dictionary)["CL01_A03"] = deadline
	var cds_before: Dictionary = (crec["cooldown_ready_utc_ms"] as Dictionary).duplicate(true)
	var clock := float(cmb.get("_clock"))
	(cmb.get("_cooldowns") as Dictionary)["defeat_test_move"] = clock + 500.0
	(sk.get("cooldowns") as Dictionary)["defeat_test_spell"] = 9999.0
	var ctx := {"id": "DEFEAT_TEST", "cast": "defeat-test", "events": []}
	au.call("_add_status", player, "DEFEAT_TEST_BUFF", 120.0, {"attack_pct": 0.2}, ctx)
	au.call("_add_shield", player, 40.0, 120.0, ctx)
	crec["aura"] = "DEFEAT_TEST_AURA"
	au.call("set_resource", 60.0)
	var added := int(inv.call("add", "M_WOODCUTTING_01", 3, {}, uid))
	var bag_before := JSON.stringify(inv.call("bag", uid))
	var ch_before := JSON.stringify((roster.call("get_character", uid) as Dictionary).get("outfits", []))
	var cu_before := int(eco.call("copper", uid))
	var xp_before := int(ads.call("class_xp", uid))
	var buffed := bool(au.call("has_status", player, "DEFEAT_TEST_BUFF")) and float(au.call("shield_total", player)) > 0.0
	_check(added == 3 and buffed and cds_before.has("CL01_A03"), "set up: a cooldown deadline, a buff, a shield, an aura, 60 resource and 3 logs in the bag", "added %d buffed %s" % [added, str(buffed)])

	# two campaign individuals: one fighting near the fall, one far away
	var dir: Node = root.get_node("Drops").call("encounters")
	var near: Node3D = dir.call("spawn_individual", "DEFEAT_TEST#1", "CR001", fall + Vector3(6.0, 0.0, 0.0), 3, {"scripted": true, "enc": "DEFEAT_TEST"}) if dir else null
	var far: Node3D = dir.call("spawn_individual", "DEFEAT_TEST#2", "CR001", fall + Vector3(0.0, 0.0, 110.0), 3, {"scripted": true, "enc": "DEFEAT_TEST"}) if dir else null
	await _frames(2)
	if near:
		near.set("hp", float(near.get("max_hp")) * 0.5)
	_check(near != null and far != null, "two campaign individuals spawned (one at 6 m, one at 110 m)", str(dir.get("last_error")) if dir else "no director")

	var rev_before := int(camp.call("revision"))
	var cps_before := int(camp.get("checkpoints_written"))
	cmb.connect("woke_up", func() -> void: woke = true)
	cmb.set("_invuln_until", -1.0)
	cmb.call("take_hit", {"amount": 1000000.0, "dir": Vector3.ZERO})
	_check(bool(cmb.get("knocked")), "a fatal hit knocks the player out")
	var waited := 0
	while not woke and waited < 600:
		await process_frame
		waited += 1
	await _frames(3)
	var pos := player.global_position
	var hp := float(cmb.get("hp"))
	var mx := float(cmb.get("max_hp"))
	_check(woke and _flat(pos, CAMP_GRAVE) < 7.0 and str((gs.get("last_plan") as Dictionary).get("grave_id", "")) == "OPEN_GRAVE_CAMP",
		"the player wakes at OPEN_GRAVE_CAMP (the nearest grave by walking distance)", "woke %s after %d frames, at %s, %.1f m from the grave" % [str(woke), waited, str(pos), _flat(pos, CAMP_GRAVE)])
	_check(absf(hp - mx * 0.25) < 0.5 and is_equal_approx(mx, float(au.call("max_health", -1))) and not bool(cmb.get("knocked")) and bool(player.get("controls_enabled")),
		"...at 25% of maximum health, standing and in control", "%.1f / %.1f" % [hp, mx])
	var crec2: Dictionary = ads.call("class_record", uid)
	_check((crec2.get("cooldown_ready_utc_ms", {}) as Dictionary) == cds_before and int((crec2["cooldown_ready_utc_ms"] as Dictionary)["CL01_A03"]) == deadline
		and is_equal_approx(float((cmb.get("_cooldowns") as Dictionary).get("defeat_test_move", -1.0)), clock + 500.0)
		and is_equal_approx(float((sk.get("cooldowns") as Dictionary).get("defeat_test_spell", -1.0)), 9999.0),
		"every cooldown deadline is kept (class technique UTC deadline, the legacy move and skill clocks)")
	_check(not bool(au.call("has_status", player, "DEFEAT_TEST_BUFF")) and is_zero_approx(float(au.call("shield_total", player))) and str(crec2.get("aura", "")) == ""
		and is_zero_approx(float(au.call("resource"))) and not bool(cmb.get("guard_held")) and (player.get_meta(&"campaign_status", {}) as Dictionary).is_empty(),
		"the buff, the shield and the aura are gone and Resolve is back at its idle value", "aura '%s' resource %.1f" % [str(crec2.get("aura", "")), float(au.call("resource"))])
	_check(JSON.stringify(inv.call("bag", uid)) == bag_before and JSON.stringify((roster.call("get_character", uid) as Dictionary).get("outfits", [])) == ch_before
		and int(eco.call("copper", uid)) == cu_before and int(ads.call("class_xp", uid)) == xp_before,
		"the whole bag, the gear, copper and class XP are kept")
	_check(near != null and is_instance_valid(near) and is_equal_approx(float(near.get("hp")), float(near.get("max_hp"))) and int(near.get("leashes")) >= 1
		and far != null and is_instance_valid(far) and int(far.get("leashes")) == 0 and not bool(dir.call("is_resolved", "DEFEAT_TEST#1")),
		"the damaged individual of the failed fight is reset (full health, walking back, still unresolved); the far one is untouched",
		"near hp %s/%s leashes %s, far leashes %s" % [str(near.get("hp")) if near else "?", str(near.get("max_hp")) if near else "?", str(near.get("leashes")) if near else "?", str(far.get("leashes")) if far else "?"])
	var rec: Dictionary = camp.call("section", "recovery")
	var last: Dictionary = rec.get("last", {})
	var rt: Array = last.get("respawn_transform", [0, 0, 0, 0])
	_check(str(last.get("grave_id", "")) == "OPEN_GRAVE_CAMP" and str(last.get("death_event_id", "")).ends_with(":death:1") and int(rec.get("count", 0)) == 1
		and absf(float(last.get("health", 0.0)) - hp) < 0.5 and int(last.get("character_revision", -1)) == rev_before
		and _flat(Vector3(float(rt[0]), float(rt[1]), float(rt[2])), CAMP_GRAVE) < 0.01 and (last.get("cooldown_ready_utc_ms", {}) as Dictionary).has("CL01_A03")
		and str((last.get("reset", {}) as Dictionary).get("individuals", [])) == str(["DEFEAT_TEST#1"]),
		"Campaign stores the recovery (death event, revision, grave, transform, health, cooldown deadlines, reset)", JSON.stringify(last).left(400))
	var ck: Dictionary = saves.call("read_save", "checkpoint")
	var cpos: Array = ((ck.get("data", {}) as Dictionary).get("player", {}) as Dictionary).get("position", [0, 0, 0])
	var ck_rev := int(((((ck.get("data", {}) as Dictionary).get("quests", {}) as Dictionary).get("campaign", {}) as Dictionary).get("revision", -1)))
	_check(int(camp.call("revision")) == rev_before + 1 and int(camp.get("checkpoints_written")) == cps_before + 1 and not bool(camp.get("save_pending"))
		and ck_rev == rev_before + 1 and _flat(Vector3(float(cpos[0]), 0.0, float(cpos[2])), CAMP_GRAVE) < 7.0,
		"one revision and one critical checkpoint, whose player stands at the grave", "rev %d->%d, checkpoints %d->%d, save rev %d at %s" % [rev_before, int(camp.call("revision")), cps_before, int(camp.get("checkpoints_written")), ck_rev, str(cpos)])
	await _frames(150)
	_check(absf(float(cmb.get("hp")) - mx * 0.25) < 0.5, "outside combat the 8 s safe rest has not begun 2.5 s after waking (no instant heal)", "%.1f" % float(cmb.get("hp")))


func _part_c(cr: Dictionary) -> void:
	var uid := str(cr.get("uid", ""))
	var saves := root.get_node("SaveManager")
	var loader := root.get_node("Loader")
	var have_ck := not (saves.call("slot_info", "checkpoint") as Dictionary).is_empty()
	var ok1 := bool(saves.call("save_slot", "slot_1", "manual"))
	var newest1 := str(loader.call("latest_slot_of", uid))
	_check(have_ck and ok1 and newest1 == "slot_1", "a newer good save is the latest slot of the character", newest1)
	_tamper("slot_1", func(d: Dictionary) -> void:
		var invs: Dictionary = d["inventory"]
		invs["campaign_revision"] = int(invs.get("campaign_revision", 0)) + 7)
	var why1 := str(loader.call("refused_save", "slot_1"))
	var newest2 := str(loader.call("latest_slot_of", uid))
	var loaded := bool(saves.call("load_slot", "slot_1"))
	_check(why1 != "" and not loaded and newest2 == "checkpoint", "a newer save with a mixed campaign revision is refused and skipped: Continue takes the checkpoint",
		"%s; latest %s" % [why1, newest2])
	await _frames(2)
	var ok2 := bool(saves.call("save_slot", "slot_2", "manual"))
	_tamper("slot_2", func(d: Dictionary) -> void:
		((d["quests"] as Dictionary)["campaign"] as Dictionary)["run_id"] = "another-run")
	var why2 := str(loader.call("refused_save", "slot_2"))
	var newest3 := str(loader.call("latest_slot_of", uid))
	_check(ok2 and why2 == "another adventure" and newest3 == "checkpoint", "a save of another adventure run is skipped too", "%s; latest %s" % [why2, newest3])
	_check(str(loader.call("refused_save", "checkpoint")) == "", "the checkpoint itself loads")


## Rewrites one slot's JSON (main file, newest timestamp) through `edit`.
func _tamper(id: String, edit: Callable) -> void:
	var saves := root.get_node("SaveManager")
	var path := str(saves.call("slot_path", id))
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	edit.call(d)
	(d["meta"] as Dictionary)["saved_unix"] = Time.get_unix_time_from_system() + 100.0
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()


func _end() -> void:
	await _frames(2)
	_check(catcher.ours.is_empty(), "no script warnings or errors from the grave service, player combat, loader or this test", "\n".join(catcher.ours))
	print("DEFEAT RESULT %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
