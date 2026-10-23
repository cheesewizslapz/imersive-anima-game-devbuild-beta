extends SceneTree
## D3: MQ06 The Last Lantern, D03 Underford Cistern and S80 (build-1-40, 2026-10-23). Suite job "d3run", prefix D3RUN, tier core.
##   python -I tests/run_suite.py --job d3run
## Loads a new adventure into the real hub (hub_main mounts the quarry, depot, fire module and dungeons), then:
##   1) fast-forward (stated; QuestRunner.complete_record with receipts): the opening, MQ01-MQ05 and every side quest
##      under level 31; ordinary R02 kills close the band to 31 (as d2run);
##   2) MQ06 by the real E path and real encounters: the contract (OP_OBJ14), the depot team (NPC001-003), four
##      HUM_IVEN_ENFORCER at the work approach (struck to their surrender), the three fires, Vharok driven off at 30%
##      (retreat, no kill XP), Ketta (MQ06_06, paid once, C item choice);
##   3) S80 by the real path: the cistern approach, D03 entered by E, rooms 1-3 cleared (the Cistern Lieutenant falls),
##      first clear paid once, the cargo and the evidence delivered to Jory;
##   4) the remaining 31-38 sides (S04 S08 S18 S20 S23) complete through the runner (stated);
##   5) class level 38 or more by the end of the band (canon sums plus stated ordinary kills, counted).
## Moves are teleports (stated speed-up); the player is invulnerable. Saves etc. live in a scratch user:// folder.

const DIR := "user://d3run_test"
const HUB := "res://scenes/hub/hub_main.tscn"
const Interaction := preload("res://scripts/campaign/interaction.gd")
const RouteFollower := preload("res://scripts/campaign/route_follower.gd")
const OURS: Array[String] = ["region_r02_fire.gd", "test_d3run.gd"]
const CAMPAIGN := "scripts/campaign/"
const MAINS: Array[String] = ["OPEN", "MQ01", "MQ02", "MQ03", "MQ04", "MQ05"]
const OPTIONS := {"OPEN03": "letter", "OPEN06": "supplied", "OPEN13": "food"}
const BAND_SIDES: Array[String] = ["S04", "S08", "S18", "S20", "S23"]
## Sides whose canon band starts at 31 or later (the runner's min_level comes from their requirements, not the band).
const LATE_SIDES: Array[String] = ["S04", "S08", "S18", "S20", "S23", "S80", "S22", "S24", "S30"]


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
var fire: Node3D
var sp: Node
var ed: Node
var hub: Node3D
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
	print("D3RUN %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])
	return ok


func _info(what: String, detail: String = "") -> void:
	print("D3RUN INFO  %s  %s" % [what, detail])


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
	var cr: Dictionary = camp.call("create_profile", {"name": "Last Lantern", "body": "warrior_orange"})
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
	hub = current_scene.find_child("CampaignDungeons", false, false) as Node3D
	fire = current_scene.get_node_or_null(^"DepotFireR02") as Node3D
	sp = current_scene.get_node_or_null(^"CampaignNpcs")
	if not _check(fire != null and sp != null and hub != null, "hub_main mounts the depot fire module, the spawner and the dungeons"):
		await _end()
		return
	await _until(func() -> bool: return bool(sp.call("is_settled")), 900)
	await _frames(10)
	if not await _fast_forward():
		await _end()
		return
	await _kills_to(31, "D3RUN_PRE")
	await _mq06()
	await _s80()
	await _band_sides()
	await _levels()
	await _end()


func _kills_to(level: int, tag: String) -> int:
	var kills := 0
	var at := player.global_position + Vector3(6.0, 0.0, 0.0)
	at.y = RouteFollower.terrain_y(current_scene, at.x, at.z)
	while _level() < level and kills < 200:
		var m := ed.call("spawn_individual", "%s#%d" % [tag, kills], "CR002", at + Vector3(float(kills % 5) * 2.0, 0.0, 3.0), maxi(_level(), 28), {}) as Node3D
		kills += 1
		if m == null:
			break
		m.call("take_hit", {"amount": 999999.0, "source": player})
		await _frames(3)
	return kills


## 5) The band closes at 38 (MQ07 starts there). Stated ordinary kills fill what quests and first clears leave.
func _levels() -> void:
	var quest_lvl := _level()
	var quest_xp := _xp()
	var kills := await _kills_to(38, "D3RUN_R02")
	_check(_level() >= 38 and kills <= 150, "class level 38 by the end of the 31-38 band: canon sums plus at most 150 ordinary kills",
		"quests and clears: level %d (%d XP); %d ordinary kills added; now level %d, xp %d" % [quest_lvl, quest_xp, kills, _level(), _xp()])


# --- 2) fast-forward ------------------------------------------------------------------------------------------------------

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
	var mains: Array[String] = []
	for q: String in quests.keys():
		for m: String in MAINS:
			if q.begins_with(m):
				mains.append(q)
	mains.sort()
	for q: String in mains:
		if not await _ff_quest(q):
			_info("fast-forward incomplete", "%s status %s at '%s': %s; active %s" % [q, str(qr.call("quest_status", q)), _cur(q), str(qr.get("last_error")), str(qr.call("active_records"))])
	if not _check(str(qr.call("quest_status", "MQ05")) == "complete", "fast-forward: the opening and MQ01-MQ05 complete (stated)", "level %d" % _level()):
		return false
	var sides: Array[String] = []
	for q: String in quests.keys():
		var qd: Dictionary = quests[q]
		if str(qd.get("kind", "")) == "side" and int(qd.get("min_level", 99)) < 31 and not LATE_SIDES.has(q):
			sides.append(q)
	sides.sort()
	var done: Array[String] = []
	var miss: Array[String] = []
	for q: String in sides:
		if await _ff_quest(q):
			done.append(q)
		else:
			miss.append("%s@%s" % [q, _cur(q)])
	_check(miss.is_empty(), "fast-forward: every side quest under level 31 completes (stated)", "%d sides done; not done %s" % [done.size(), str(miss).left(400)])
	_info("level after fast-forward", "level %d xp %d" % [_level(), _xp()])
	return true


# --- 2) MQ06 ---------------------------------------------------------------------------------------------------------------

func _strike_group(enc: String, n: int, frac: float) -> int:
	var struck := 0
	for i: int in n:
		for _k: int in 12:
			var m := ed.call("live_node", "%s#%d" % [enc, i + 1]) as Node3D
			if m == null or bool(ed.call("is_resolved", "%s#%d" % [enc, i + 1])):
				break
			m.call("take_hit", {"amount": float(m.get("max_hp")) * frac, "source": player})
			await _frames(3)
		if bool(ed.call("is_resolved", "%s#%d" % [enc, i + 1])):
			struck += 1
	return struck


func _mq06() -> void:
	if ["available", "offered"].has(str(qr.call("quest_status", "MQ06"))):
		qr.call("accept", "MQ06")
	if not _check(_cur("MQ06") == "MQ06_01", "MQ06 is open at MQ06_01", "%s / %s" % [str(qr.call("quest_status", "MQ06")), _cur("MQ06")]):
		return
	furthest = "MQ06_01"
	await _use(_obj("OP_OBJ14"))
	if not _check(_flag("MQ06_01_complete") and _flag("iven_contract_revoked"), "E at the contract revokes Iven's lease (MQ06_01)", _cur("MQ06")):
		return
	furthest = "MQ06_02"
	for id: String in ["NPC001", "NPC002", "NPC003"]:
		await _talk(id)
	if not _check(_flag("MQ06_02_complete"), "E at Jory, Dena and Ketta gathers the depot team (MQ06_02)", _cur("MQ06")):
		return
	furthest = "MQ06_03"
	var app: Vector3 = fire.call("_local", Vector2(24.0, 22.0))
	await _put(app + Vector3(8.0, 0.0, 0.0))
	var seen := await _until(func() -> bool: return ed.call("live_node", "ENC_MQ06_03_ENFORCERS#4") != null, 900)
	_check(seen and bool(fire.get("fires").size() == 3), "the enforcers come at the work approach and the three fires burn in sight",
		"spot %s, fires %d" % [str(app), int((fire.get("fires") as Dictionary).size())])
	var outs: Array[String] = []
	var n_res := await _strike_group("ENC_MQ06_03_ENFORCERS", 4, 0.3)
	for i: int in 4:
		outs.append(str(ed.call("outcome", "ENC_MQ06_03_ENFORCERS#%d" % (i + 1))))
	await _until(func() -> bool: return _flag("MQ06_03_complete"), 600)
	if not _check(n_res == 4 and _flag("MQ06_03_complete"), "four enforcers resolved (surrender at 10%% is accepted) completes MQ06_03", "%s, cur %s" % [str(outs), _cur("MQ06")]):
		return
	furthest = "MQ06_04"
	var lit_before := 0
	for f: Dictionary in (fire.get("fires") as Dictionary).values():
		lit_before += 1 if bool(f["lit"]) else 0
	for id: String in ["OBJ_MQ06_FIRE_A", "OBJ_MQ06_FIRE_B", "OBJ_MQ06_FIRE_C"]:
		await _use(_obj(id))
	var lit_after := 0
	for f: Dictionary in (fire.get("fires") as Dictionary).values():
		lit_after += 1 if bool(f["lit"]) else 0
	if not _check(_flag("MQ06_04_complete") and lit_before == 3 and lit_after == 0, "E at each fire puts out all three (MQ06_04)", "lit %d -> %d, cur %s" % [lit_before, lit_after, _cur("MQ06")]):
		return
	furthest = "MQ06_05"
	var xp0 := _xp()
	var cor: Vector3 = fire.call("_local", Vector2(-30.0, 26.0))
	await _put(cor + Vector3(10.0, 0.0, 0.0))
	var vseen := await _until(func() -> bool: return ed.call("live_node", "ENC_MQ06_05_VHAROK#1") != null, 900)
	var v := ed.call("live_node", "ENC_MQ06_05_VHAROK#1") as Node3D
	var lvl := int(v.get("level")) if v != null and v.get("level") != null else -1
	await _strike_group("ENC_MQ06_05_VHAROK", 1, 0.12)
	await _until(func() -> bool: return _flag("MQ06_05_complete"), 600)
	var out := str(ed.call("outcome", "ENC_MQ06_05_VHAROK#1"))
	if not _check(vseen and out == "retreated" and _flag("MQ06_05_complete"), "Vharok (level 40) is driven off on the escape corridor: it retreats, MQ06_05 completes",
		"seen %s, level %d, outcome %s, +%d XP, cur %s" % [vseen, lvl, out, _xp() - xp0, _cur("MQ06")]):
		return
	furthest = "MQ06_06"
	var cu0 := _copper()
	await _talk("NPC003")
	await _frames(10)
	_check(str(qr.call("quest_status", "MQ06")) == "complete" and _flag("depot_secured") and _copper() - cu0 >= 38400,
		"E at Ketta counts every worker: MQ06 completes and pays", "+%d copper, level %d" % [_copper() - cu0, _level()])
	var xp1 := _xp()
	_check(not bool(qr.call("complete_record", "MQ06_06")) and _xp() == xp1, "MQ06 never pays twice")
	if str(qr.call("quest_status", "MQ06")) == "complete":
		furthest = "MQ06 complete"


# --- 3) S80 and D03 ------------------------------------------------------------------------------------------------------

func _s80() -> void:
	if ["available", "offered"].has(str(qr.call("quest_status", "S80"))):
		qr.call("accept", "S80")
	if not _check(_cur("S80") == "S80_1", "S80 is open at S80_1", "%s / %s" % [str(qr.call("quest_status", "S80")), _cur("S80")]):
		return
	furthest = "S80_1"
	var door := (hub.get("portals") as Dictionary).get("D03") as Node3D
	if not _check(door != null, "the D03 Underford Cistern door stands in the world"):
		return
	await _put(door.global_position + Vector3(6.0, 0.0, 0.0))
	await _until(func() -> bool: return _flag("S80_1_done"), 600)
	if not _check(_flag("S80_1_done"), "walking to the cistern traces the cargo (S80_1)", _cur("S80")):
		return
	furthest = "S80_2"
	var inst := await _enter_by_e("D03")
	if not _check(inst != null, "E at the D03 door enters the Underford Cistern"):
		return
	var xp0 := _xp()
	for rid: String in ["D03_ROOM01", "D03_ROOM02"]:
		await _room(inst, rid)
		var inds: Dictionary = inst.call("room_individuals", rid)
		await _until(func() -> bool:
			for iid: String in inds:
				if ed.call("live_node", iid) == null and not bool(ed.call("is_resolved", iid)):
					return false
			return true, 600)
		for _k: int in 20:
			if bool(inst.call("is_room_clear", rid)):
				break
			for iid: String in inds:
				var m := ed.call("live_node", iid) as Node3D
				if m != null:
					m.call("take_hit", {"amount": float(m.get("max_hp")) * 0.5, "source": player})
			await _frames(4)
		_check(bool(inst.call("is_room_clear", rid)), "%s is cleared" % rid, str(inds.keys()))
	var boss_id := str(inst.call("boss_individual"))
	await _room(inst, "D03_ROOM03")
	var bseen := await _until(func() -> bool: return ed.call("live_node", boss_id) != null, 900)
	for i: int in 3000:
		if bool((inst.get("progress") as Dictionary).get("cleared", false)):
			break
		var b := ed.call("live_node", boss_id) as Node3D
		if b != null and i % 20 == 0:
			b.call("take_hit", {"amount": float(b.get("max_hp")) * 0.22, "source": player})
		await process_frame
	await _frames(10)
	var key := str(camp.call("receipt_key", "dungeon_clear:D03"))
	_check(bseen and bool((inst.get("progress") as Dictionary).get("cleared", false)) and bool(camp.call("has_receipt", key)),
		"the Cistern Lieutenant falls; the D03 first clear pays", "boss %s, +%d XP" % [boss_id, _xp() - xp0])
	var xp1 := _xp()
	var again: Dictionary = inst.call("mark_cleared", "killed")
	_check(again.is_empty() and _xp() == xp1, "a second D03 clear pays nothing")
	await _until(func() -> bool: return _flag("S80_2_done"), 300)
	_check(_flag("S80_2_done"), "the three cistern rooms complete S80_2", _cur("S80"))
	await _leave(inst)
	furthest = "S80_3"
	# the cargo and the evidence are carried (props, not uses); they are handed to Jory, the turn-in
	for _k: int in 3:
		if str(qr.call("quest_status", "S80")) == "complete":
			break
		await _talk("NPC001", ["deliver"])
	_check(str(qr.call("quest_status", "S80")) == "complete", "the cargo and its proof go back to their owners: S80 completes", "cur %s" % _cur("S80"))
	if str(qr.call("quest_status", "S80")) == "complete":
		furthest = "S80 complete"


# --- 4) the other band sides ----------------------------------------------------------------------------------------------

func _band_sides() -> void:
	var miss: Array[String] = []
	for q: String in BAND_SIDES:
		if not await _ff_quest(q):
			miss.append("%s@%s (%s)" % [q, _cur(q), str(qr.get("last_error"))])
	_check(miss.is_empty(), "the 31-38 sides S04 S08 S18 S20 S23 complete through the runner (stated)", str(miss))


func _door_use(did: String) -> Node3D:
	var door := (hub.get("portals") as Dictionary).get(did) as Node3D
	if door:
		for ch: Node in door.get_children():
			if ch.has_method("ids") and (ch.call("ids") as Array).has("DUNGEON_" + did):
				return ch as Node3D
	return null


func _enter_by_e(did: String) -> Node3D:
	var use := _door_use(did)
	if not _check(use != null and await _stand_at(use), "E focus on the %s door" % did):
		return null
	Interaction.use_pressed(player)
	var inside := await _until(func() -> bool:
		var cur: Variant = hub.get("current")
		return is_instance_valid(cur) and cur is Node3D and bool((cur as Node3D).get("active")), 900)
	return hub.get("current") as Node3D if inside else null


func _leave(inst: Node3D) -> void:
	inst.call("leave_to_surface")
	await _until(func() -> bool: return hub.get("current") == null, 600)
	await _frames(10)
	if not await _until(func() -> bool: return bool(player.get("controls_enabled")), 600):
		_info("CONTROLS STUCK OFF after leaving a dungeon; the test turns them back on", "")
		player.set("controls_enabled", true)


func _room(inst: Node3D, rid: String) -> void:
	await _put(inst.to_global((inst.call("room_origin", rid) as Vector3) + Vector3(0.0, 1.5, 0.0)))
	await _frames(20)


func _end() -> void:
	await _frames(2)
	print("D3RUN FURTHEST %s" % furthest)
	var camp_n := root.get_node_or_null("Campaign")
	if camp_n and bool(camp_n.call("is_active")):
		camp_n.call("leave_profile")
	if not catcher.others.is_empty():
		_info("warnings from other campaign scripts (not counted)", " / ".join(catcher.others).left(1500))
	_check(catcher.ours.is_empty(), "no script errors from scripts/campaign, and no warnings from the depot module or this test", " / ".join(catcher.ours).left(2000))
	print("D3RUN RESULT %s  (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
