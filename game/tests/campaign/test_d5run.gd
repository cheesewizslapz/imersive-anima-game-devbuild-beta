extends SceneTree
## D5 level 40, MQ08_01-MQ08_03 and W02 Vareshan (build-1-40, 2026-10-20). Suite job "d5run", prefix D5RUN, tier core.
##   python -I tests/run_suite.py --job d5run
## Loads a new adventure into the real hub, mounts scripts/campaign/region_r02_vareshan.gd (the hub_main line; until it
## lands this test mounts it, then rebuilds the story-NPC spawner), then:
##   1) the W02 arena: a flat ring found next to the 43-degree canon point, broad low ledges, layered flora;
##   2) fast-forward (stated; QuestRunner.complete_record with receipts): the opening, MQ01-MQ07 and every side quest
##      with a minimum level of 40 or less ("the remaining sides to 40");
##   3) MQ08 by the real E path: Maren's contract (MQ08_01, needs class level 40), Hal at P02, Wenna at P03, Tobin at
##      SET03_BLOCK03 (MQ08_02), Sera at P04 (MQ08_03); the build stops there (MQ08_04-06 are in D04 [42,45]);
##   4) W02: walking into the arena spawns Vareshan (CR022), struck dead once: kill XP paid once, no instant respawn.
## Moves are teleports (stated speed-up); the player is invulnerable. Saves etc. live in a scratch user:// folder.

const DIR := "user://d5run_test"
const HUB := "res://scenes/hub/hub_main.tscn"
const Interaction := preload("res://scripts/campaign/interaction.gd")
const RouteFollower := preload("res://scripts/campaign/route_follower.gd")
const Arena := preload("res://scripts/campaign/region_r02_vareshan.gd")
const OURS: Array[String] = ["region_r02_vareshan.gd", "test_d5run.gd"]
const CAMPAIGN := "scripts/campaign/"
const MAINS: Array[String] = ["OPEN", "MQ01", "MQ02", "MQ03", "MQ04", "MQ05", "MQ06", "MQ07"]
const OPTIONS := {"OPEN03": "letter", "OPEN06": "supplied", "OPEN13": "food"}
const SIDE_CAP := 40


class Catcher extends Logger:
	var ours: PackedStringArray = PackedStringArray()
	var others: PackedStringArray = PackedStringArray()
	var mine: Array[String] = []
	var campaign: String = ""

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		var warn := error_type == ERROR_TYPE_WARNING
		var text := "%s %s:%d %s %s" % ["WARNING" if warn else "ERROR", file, line, code, rationale]
		for f: String in mine:
			if file.contains(f) or code.contains(f) or rationale.contains(f):
				ours.append(text)
				return
		if file.contains(campaign) or code.contains(campaign) or rationale.contains(campaign):
			if warn:
				others.append(text)
			else:
				ours.append(text)

	func _log_message(_message: String, _error: bool) -> void:
		pass


var catcher: Catcher = Catcher.new()
var fails := 0
var camp: Node
var qr: Node
var runner: Node
var player: CharacterBody3D
var arena: Node3D
var sp: Node
var ed: Node
var uid := ""
var furthest := ""


func _initialize() -> void:
	catcher.mine = OURS
	catcher.campaign = CAMPAIGN
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> bool:
	if not ok:
		fails += 1
	print("D5RUN %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])
	return ok


func _info(what: String, detail: String = "") -> void:
	print("D5RUN INFO  %s  %s" % [what, detail])


func _frames(n: int) -> void:
	for _i: int in n:
		await process_frame


func _phys(n: int) -> void:
	for _i: int in n:
		await physics_frame


func _until(cond: Callable, max_frames: int) -> bool:
	for _i: int in max_frames:
		if bool(cond.call()):
			return true
		await process_frame
	return bool(cond.call())


func _flag(f: String) -> bool:
	return bool(camp.call("flag", f))


func _xp() -> int:
	return int(camp.call("class_xp_total"))


func _level() -> int:
	return int(camp.call("level_of_class"))


func _copper() -> int:
	var eco := root.get_node_or_null("Economy")
	return int(eco.call("copper", uid)) if eco else 0


func _cur(q: String) -> String:
	return str(qr.call("current_record", q))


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
	camp.set("profiles_dir", DIR + "/profiles/")
	ProjectSettings.set_setting("anima/flora/density", 0.25)
	ProjectSettings.set_setting("anima/flora/jungle_radius", 300.0)


func _ray(from: Vector3, to: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(from, to)
	if player:
		q.exclude = [player.get_rid()]
	return (current_scene as Node3D).get_world_3d().direct_space_state.intersect_ray(q)


func _floor_y(x: float, z: float, near_y: float) -> float:
	var hit := _ray(Vector3(x, near_y + 1.5, z), Vector3(x, near_y - 6.5, z))
	if not hit.is_empty():
		return (hit["position"] as Vector3).y
	var t := RouteFollower.terrain_y(current_scene, x, z)
	return t if is_finite(t) else near_y


func _put(at: Vector3) -> void:
	player.global_position = Vector3(at.x, _floor_y(at.x, at.z, at.y) + 0.1, at.z)
	player.velocity = Vector3.ZERO
	await _phys(6)


func _stand_at(n: Node3D) -> bool:
	var p: Vector3 = n.call("interact_position") if n.has_method("interact_position") else n.global_position
	var r := minf(1.2, maxf(float(n.get("range_m")) - 0.5, 0.5)) if n.get("range_m") != null else 1.2
	for off: Vector3 in [Vector3(r, 0, 0), Vector3(0, 0, r), Vector3(-r, 0, 0), Vector3(0, 0, -r), Vector3(r * 0.7, 0, r * 0.7), Vector3(-r * 0.7, 0, -r * 0.7)]:
		await _put(p + off)
		await _frames(2)
		if Interaction.focus(player) == n:
			return true
	return false


func _press_e(want: Array = []) -> void:
	Interaction.use_pressed(player)
	var idle := 0
	for _i: int in 240:
		await process_frame
		if not bool(runner.call("is_open")):
			idle += 1
			if idle >= 3:
				break
			continue
		idle = 0
		var st: Dictionary = runner.call("current_step")
		if st.is_empty():
			continue
		if str(st.get("t", "")) == "line":
			Interaction.use_pressed(player)
		else:
			var opts: Array = st.get("options", [])
			var pick := 0
			for i: int in opts.size():
				var o: Dictionary = opts[i]
				if want.has(str(o.get("value", ""))) or want.has(str(o.get("act", ""))):
					pick = i
					break
			runner.call("choose", pick)
	await _frames(3)


func _talk(npc_id: String, want: Array = []) -> bool:
	var n: Node3D = sp.call("npc", npc_id) as Node3D
	if n == null:
		return _check(false, "%s exists" % npc_id)
	await _put(n.global_position + Vector3(3.0, 0.0, 0.0))
	var f: Node = n.get("follower") as Node
	if f:
		f.set("speed_mps", 40.0)
	await _until(func() -> bool: return int(n.get("station")) >= 0 and n.is_visible_in_tree() and not (f != null and bool(f.get("active"))), 900)
	if not await _stand_at(n):
		var fo := Interaction.focus(player)
		return _check(false, "E focus on %s" % npc_id, "focus %s, npc at %s" % [str(fo.name) if fo else "nothing", str(n.global_position)])
	await _press_e(want)
	return true


func _use(n: Node3D, want: Array = []) -> bool:
	if n == null:
		return _check(false, "the object to use exists")
	if not await _stand_at(n):
		var fo := Interaction.focus(player)
		return _check(false, "E focus on %s" % str(n.name), "focus %s at %s" % [str(fo.name) if fo else "nothing", str(n.global_position)])
	await _press_e(want)
	return true


func _obj(id: String) -> Node3D:
	return sp.call("object_node", id) as Node3D


func _run() -> void:
	await process_frame
	camp = root.get_node_or_null("Campaign")
	qr = root.get_node_or_null("QuestRunner")
	if not _check(camp != null and qr != null, "the Campaign and QuestRunner autoloads exist"):
		await _end()
		return
	_isolate()
	var cr: Dictionary = camp.call("create_profile", {"name": "Basin Watch", "body": "warrior_orange"})
	var ok_start: bool = await root.get_node("Loader").call("start_game", {"profile": str(cr.get("profile", "")), "uid": str(cr.get("uid", "")), "spawn": "opening_home"})
	await _until(func() -> bool: return current_scene != null and current_scene.scene_file_path == HUB and get_first_node_in_group(&"player") != null, 3000)
	await _frames(30)
	player = get_first_node_in_group(&"player") as CharacterBody3D
	uid = str(camp.call("character_uid"))
	if not _check(bool(cr.get("ok", false)) and ok_start and player != null, "a new adventure is playing in the real hub", str(cr)):
		await _end()
		return
	var cmb: Node = player.get_node_or_null(^"combat")
	if cmb:
		cmb.set("_invuln_until", 1.0e9)
	runner = Interaction.runner(self)
	ed = root.get_node("Drops").call("encounters") as Node
	var t0 := Time.get_ticks_msec()
	arena = Arena.mount_vareshan(current_scene)
	var mount_ms := Time.get_ticks_msec() - t0
	sp = current_scene.get_node_or_null(^"CampaignNpcs")
	if not _check(arena != null and bool(arena.get("built")) and sp != null, "the W02 arena module builds in the real hub", "%d ms" % mount_ms):
		await _end()
		return
	sp.call("_rebuild")
	await _until(func() -> bool: return bool(sp.call("is_settled")), 900)
	await _frames(10)
	_world()
	if not await _fast_forward():
		await _end()
		return
	await _mq08()
	await _w02()
	_check(_level() >= 40, "class level 40 or more at the end of D5", "level %d, xp %d" % [_level(), _xp()])
	await _end()


func _world() -> void:
	var st: Dictionary = arena.get("stats")
	_info("build", JSON.stringify(st))
	_info("notes", str(arena.get("notes")))
	_check((arena.get("missing_assets") as Array).is_empty(), "every model the arena uses exists (no new imports)", str(arena.get("missing_assets")))
	_check(float(st.get("arena_slope_deg", 90.0)) <= 12.0 and float(st.get("arena_offset_m", 999.0)) <= 220.0,
		"a flat arena (12 degrees or less) lies next to the steep canon W02 point (PROVISIONAL)",
		"arena %.1f deg, %.1f m from the canon point (%.1f deg)" % [float(st.get("arena_slope_deg", 0.0)), float(st.get("arena_offset_m", 0.0)), float(st.get("canon_slope_deg", 0.0))])
	_check(int(st.get("ledges", 0)) == 3, "three broad low ledges on the arena rim (canon response: broad ledges, no lethal jump)")
	_check(int(st.get("flora_tall", 0)) >= 15 and int(st.get("flora_mid", 0)) >= 15 and int(st.get("flora_shrub", 0)) >= 40,
		"layered flora encloses the arena (tall, mid, understory)", "tall %d mid %d shrub %d rock %d" % [int(st.get("flora_tall", 0)),
		int(st.get("flora_mid", 0)), int(st.get("flora_shrub", 0)), int(st.get("flora_rock", 0))])


func _ff_quest(q: String) -> bool:
	var qd: Dictionary = (qr.get("quests") as Dictionary).get(q, {})
	if qd.is_empty():
		return false
	if str(qr.call("quest_status", q)) == "complete":
		return true
	if ["available", "offered"].has(str(qr.call("quest_status", q))):
		qr.call("accept", q)
	for rid_v: Variant in qd.get("records", []):
		var rid := str(rid_v)
		var r: Dictionary = (qr.get("records") as Dictionary).get(rid, {})
		var opts: Array = (r.get("objective", {}) as Dictionary).get("options", [])
		var data := {}
		if OPTIONS.has(rid):
			data["option"] = OPTIONS[rid]
		elif not opts.is_empty():
			data["option"] = str(opts[0])
		qr.call("complete_record", rid, data)
		await _frames(2)
	return str(qr.call("quest_status", q)) == "complete"


func _fast_forward() -> bool:
	var quests: Dictionary = qr.get("quests")
	var done: Array[String] = []
	var miss: Array[String] = []
	# up to three passes: mains in order, then the sides, so a side that unlocks after a main still completes
	for _pass: int in 3:
		var mains: Array[String] = []
		for q: String in quests.keys():
			for m: String in MAINS:
				if q.begins_with(m):
					mains.append(q)
		mains.sort()
		for q: String in mains:
			await _ff_quest(q)
		var sides: Array[String] = []
		for q: String in quests.keys():
			var qd: Dictionary = quests[q]
			if str(qd.get("kind", "")) == "side" and int(qd.get("min_level", 99)) <= SIDE_CAP:
				sides.append(q)
		sides.sort()
		done.clear()
		miss.clear()
		for q: String in sides:
			if await _ff_quest(q):
				done.append(q)
			else:
				miss.append("%s@%s" % [q, _cur(q)])
		if miss.is_empty():
			break
	if not _check(str(qr.call("quest_status", "MQ07")) == "complete", "fast-forward: the opening and MQ01-MQ07 complete (stated)",
		"MQ07 %s at '%s', level %d, last_error %s" % [str(qr.call("quest_status", "MQ07")), _cur("MQ07"), _level(), str(qr.get("last_error"))]):
		return false
	_check(miss.is_empty(), "fast-forward: every side quest with a minimum level of 40 or less completes (stated)",
		"%d sides done; not done %s" % [done.size(), str(miss).left(600)])
	_info("level after fast-forward", "level %d xp %d" % [_level(), _xp()])
	return true


func _mq08() -> void:
	if not _check(_level() >= 40, "class level 40 or more before MQ08 (canon minimum overall level)", "level %d xp %d" % [_level(), _xp()]):
		return
	if ["available", "offered"].has(str(qr.call("quest_status", "MQ08"))):
		qr.call("accept", "MQ08")
	if not _check(_cur("MQ08") == "MQ08_01", "MQ08 is open at MQ08_01", "%s / %s" % [str(qr.call("quest_status", "MQ08")), _cur("MQ08")]):
		return
	var steps: Array = [["MQ08_01", "NPC014", "MQ08_01_complete", "E at Maren takes the Guild contract (MQ08_01)"],
		["MQ08_02_A", "NPC010", "MQ08_02_A_done", "E at Hal at his landing, P02 (MQ08_02)"],
		["MQ08_02_B", "NPC011", "MQ08_02_B_done", "E at Wenna at the curved crop boundary, P03 (MQ08_02)"],
		["MQ08_02_C", "NPC012", "MQ08_02_complete", "E at Tobin at his inn, SET03_BLOCK03 (MQ08_02 complete)"],
		["MQ08_03", "NPC013", "MQ08_03_complete", "E at Sera's lookout bearing, P04 (MQ08_03)"]]
	for s: Array in steps:
		furthest = str(s[0])
		var xp0 := _xp()
		await _talk(str(s[1]))
		await _frames(5)
		if not _check(_flag(str(s[2])), str(s[3]), "+%d XP, cur %s, level %d" % [_xp() - xp0, _cur("MQ08"), _level()]):
			return
	furthest = "MQ08_03 complete"
	var xp1 := _xp()
	_check(_cur("MQ08") == "MQ08_04", "the build stops at MQ08_03: MQ08_04 (D04, levels 42-45) is next and untouched", "cur '%s'" % _cur("MQ08"))
	_check(not bool(qr.call("complete_record", "MQ08_03")) and _xp() == xp1, "MQ08_03 never pays twice")


func _w02() -> void:
	var a: Vector3 = arena.get("arena")
	await _put(a + Vector3(6.0, 0.0, 0.0))
	var seen := await _until(func() -> bool: return ed.call("live_node", "W02#1") != null, 900)
	if not _check(seen, "walking into the arena spawns Vareshan (W02, CR022) at the arena", "spawned_here %s, last_error %s" % [str(arena.get("spawned_here")), str(ed.get("last_error"))]):
		return
	var b := ed.call("live_node", "W02#1") as Node3D
	var off := Vector2(b.global_position.x, b.global_position.z).distance_to(Vector2(a.x, a.z))
	var xp0 := _xp()
	b.call("take_hit", {"amount": 99999.0, "source": player})
	await _until(func() -> bool: return bool(ed.call("is_encounter_resolved", "W02")), 600)
	await _frames(10)
	var gained := _xp() - xp0
	_check(bool(ed.call("is_encounter_resolved", "W02")) and gained > 0 and off < 20.0, "Vareshan falls once in the arena and pays kill XP",
		"+%d XP, %.1f m from the arena centre, outcome %s" % [gained, off, str(ed.call("outcome", "W02#1"))])
	var xp1 := _xp()
	await _frames(90)
	_check(int(arena.get("spawns")) == 1 and str(ed.call("outcome", "W02#1")) == "killed" and _xp() == xp1, "Vareshan does not respawn at once or pay twice",
		"spawns %d, outcome %s, +%d XP after" % [int(arena.get("spawns")), str(ed.call("outcome", "W02#1")), _xp() - xp1])


func _end() -> void:
	await _frames(2)
	print("D5RUN FURTHEST %s" % furthest)
	var camp_n := root.get_node_or_null("Campaign")
	if camp_n and bool(camp_n.call("is_active")):
		camp_n.call("leave_profile")
	if not catcher.others.is_empty():
		_info("warnings from other campaign scripts (not counted)", " / ".join(catcher.others).left(1500))
	_check(catcher.ours.is_empty(), "no script errors from scripts/campaign, and no warnings from the arena module or this test", " / ".join(catcher.ours).left(2000))
	print("D5RUN RESULT %s  (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
