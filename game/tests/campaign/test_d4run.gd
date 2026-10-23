extends SceneTree
## D4: QRIDE01 A Road Shared, the Basic Riding licence and first mount, MQ07 A Road with Your Name, the level-40 floor,
## and the 38-40 sides S22 S24 S30 (build-1-40, 2026-10-23). Suite job "d4run", prefix D4RUN, tier core.
##   python -I tests/run_suite.py --job d4run
## Loads a new adventure into the real hub (hub_main mounts the Confluence module and the mount controller), then:
##   1) fast-forward (stated; QuestRunner.complete_record with receipts): the opening, MQ01-MQ06 and every side quest
##      under level 38 except the 38-40 ones; stated ordinary kills close the band to 38;
##   2) QRIDE01 by the real E path: Nalo, the Varushi (the loan starts; Z rides at 1.6x), the practice crossing, the
##      stable delivery (the loan ends, ground_qualified);
##   3) Nalo's stable sells Basic Riding and then the Varushi once each (copper, flags, no double purchase); a mount
##      cannot be bought before the licence; the owned mount rides;
##   4) MQ07 by the real path: the first convoy (escort Jory to the depot), Lenn and Mila, the gathering, Ketta's
##      recommendation (A item choice), the road to the city (escort), Confluence: the level-40 floor and its size;
##   5) S30, S22, S24 by the real path where their objects stand, else through the runner (stated per quest).
## Moves are teleports (stated speed-up); the player is invulnerable. Saves etc. live in a scratch user:// folder.

const DIR := "user://d4run_test"
const HUB := "res://scenes/hub/hub_main.tscn"
const Interaction := preload("res://scripts/campaign/interaction.gd")
const RouteFollower := preload("res://scripts/campaign/route_follower.gd")
const OURS: Array[String] = ["settlement_confluence.gd", "mount_controller.gd", "vendors.gd", "test_d4run.gd"]
const CAMPAIGN := "scripts/campaign/"
const MAINS: Array[String] = ["OPEN", "MQ01", "MQ02", "MQ03", "MQ04", "MQ05", "MQ06"]
const OPTIONS := {"OPEN03": "letter", "OPEN06": "supplied", "OPEN13": "food"}
const LATE_SIDES: Array[String] = ["S22", "S24", "S30", "QRIDE01"]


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
var conf: Node3D
var mc: Node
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
	print("D4RUN %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])
	return ok


func _info(what: String, detail: String = "") -> void:
	print("D4RUN INFO  %s  %s" % [what, detail])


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
	var cr: Dictionary = camp.call("create_profile", {"name": "Named Road", "body": "warrior_orange"})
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
	conf = current_scene.get_node_or_null(^"Confluence") as Node3D
	mc = current_scene.get_node_or_null(^"MountController")
	sp = current_scene.get_node_or_null(^"CampaignNpcs")
	if not _check(conf != null and mc != null and sp != null, "hub_main mounts the Confluence module, the mount controller and the spawner"):
		await _end()
		return
	await _until(func() -> bool: return bool(sp.call("is_settled")), 900)
	await _frames(10)
	if not await _fast_forward():
		await _end()
		return
	var k := await _kills_to(38, "D4RUN_PRE")
	_info("band 31-38 closed", "%d stated ordinary kills, level %d" % [k, _level()])
	await _qride()
	_stable()
	await _mq07()
	await _late_sides()
	await _end()


func _kills_to(level: int, tag: String) -> int:
	var kills := 0
	var at := player.global_position + Vector3(6.0, 0.0, 0.0)
	at.y = RouteFollower.terrain_y(current_scene, at.x, at.z)
	while _level() < level and kills < 250:
		var m := ed.call("spawn_individual", "%s#%d" % [tag, kills], "CR002", at + Vector3(float(kills % 5) * 2.0, 0.0, 3.0), maxi(_level(), 28), {}) as Node3D
		kills += 1
		if m == null:
			break
		m.call("take_hit", {"amount": 999999.0, "source": player})
		await _frames(3)
	return kills


func _open(q: String) -> void:
	if ["available", "offered"].has(str(qr.call("quest_status", q))):
		qr.call("accept", q)


## Walks an escort: the actor's follower runs at a stated test speed and the player keeps beside it.
func _escort(rid: String, target: String, max_frames: int = 6000) -> bool:
	var a := sp.call("escort_actor", target) as Node3D
	if a == null:
		return _check(false, "escort actor %s exists" % target)
	var flag := rid + ("_done" if rid.begins_with("S") else "_complete")
	for i: int in max_frames:
		if _flag(flag):
			return true
		var f := a.get_node_or_null(^"Route")
		if f != null:
			f.set("speed_mps", 40.0)
		if i % 10 == 0:
			player.global_position = a.global_position + Vector3(2.0, 1.0, 0.0)
			player.velocity = Vector3.ZERO
		await physics_frame
	if not _flag(flag):
		var f2 := a.get_node_or_null(^"Route")
		_info("escort %s stuck" % rid, "escorting %s, actor at %s, follower active %s, path %d, site %s" % [str(sp.get("escorting")),
			str(a.global_position), str(f2.get("active")) if f2 else "none", (sp.call("escort_path", target, str(((qr.get("records") as Dictionary)[rid]["objective"] as Dictionary)["site_id"])) as Array).size(),
			str(qr.call("site_position", str(((qr.get("records") as Dictionary)[rid]["objective"] as Dictionary)["site_id"])))])
	return _flag(flag)


# --- 2) QRIDE01 ----------------------------------------------------------------------------------------------------------

func _qride() -> void:
	_open("QRIDE01")
	furthest = "QRIDE01_S01"
	await _talk("NPC322", ["accept"])
	_open("QRIDE01")
	if _cur("QRIDE01") == "QRIDE01_S01":
		await _talk("NPC322")
	if not _check(_flag("QRIDE01_S01_complete"), "E at Nalo at the public stable (QRIDE01_S01)", "%s / %s" % [str(qr.call("quest_status", "QRIDE01")), _cur("QRIDE01")]):
		return
	furthest = "QRIDE01_S02"
	var horse := _obj("MOUNT08")
	if horse == null:
		horse = sp.call("npc", "MOUNT08") as Node3D
	await _use(horse)
	await _frames(70)   # the controller polls once a second
	if not _check(_flag("QRIDE01_S02_complete") and str(mc.get("loaned")) == "MOUNT08", "E at the Varushi prepares it; Nalo lends it (loan, not ownership)",
		"cur %s, loaned '%s', owned %s" % [_cur("QRIDE01"), str(mc.get("loaned")), str(mc.get("owned"))]):
		return
	var run0 := float(player.get("run_speed"))
	var rode := bool(mc.call("set_mounted", true))
	var run1 := float(player.get("run_speed"))
	mc.call("set_mounted", false)
	_check(rode and absf(run1 - run0 * 1.6) < 0.01 and absf(float(player.get("run_speed")) - run0) < 0.01, "riding the loan runs at 1.6x and dismounting restores the speed",
		"%.2f -> %.2f -> %.2f" % [run0, run1, float(player.get("run_speed"))])
	furthest = "QRIDE01_S03"
	var cross := _obj("OBJ_QRIDE_PRACTICE_CROSSING")
	if cross:
		await _put(cross.global_position)
	await _until(func() -> bool: return _flag("QRIDE01_S03_complete"), 300)
	if not _check(_flag("QRIDE01_S03_complete"), "walking the practice path to the crossing (QRIDE01_S03)", _cur("QRIDE01")):
		return
	furthest = "QRIDE01_S04"
	await _talk("NPC322", ["deliver"])
	await _frames(70)
	_check(_flag("ground_qualified") and str(mc.get("loaned")) == "" and (mc.get("owned") as Array).is_empty(),
		"the stable delivery qualifies you; the loan ends and no mount is given free", "loaned '%s', owned %s" % [str(mc.get("loaned")), str(mc.get("owned"))])
	_check(not bool(mc.call("can_ride")), "with the loan over and nothing bought, Z does not ride")
	if _flag("ground_qualified"):
		furthest = "QRIDE01 complete"


# --- 3) Nalo's stable ----------------------------------------------------------------------------------------------------

func _stable() -> void:
	var v := root.get_node("Vendors")
	var eco := root.get_node("Economy")
	var have := _copper()
	var need := 120000 + 180000
	_info("savings at level %d" % _level(), "%s (licence + Varushi cost %s)" % [str(eco.call("format_copper", have)), str(eco.call("format_copper", need))])
	var early: Dictionary = v.call("buy_copper", "VENDOR26", "MOUNT08", 1, "d4-mount-early")
	_check(not bool(early.get("ok", false)) and str(early.get("reason", "")) == "needs Basic Riding", "the Varushi cannot be bought before the licence", str(early))
	if have < need:
		eco.call("add_copper", "D4RUN:stated_top_up", need - have, uid)
		_info("STATED top-up for the purchase test", "+%d copper (savings were short)" % (need - have))
	var c0 := _copper()
	var lic: Dictionary = v.call("buy_copper", "VENDOR26", "LICENSE_GROUND", 1, "d4-licence")
	var lic2: Dictionary = v.call("buy_copper", "VENDOR26", "LICENSE_GROUND", 1, "d4-licence-again")
	_check(bool(lic.get("ok", false)) and _flag("LICENSE_GROUND_owned") and c0 - _copper() == 120000 and not bool(lic2.get("ok", false)),
		"Basic Riding is bought once from Nalo (120000 copper)", "%s / again %s" % [str(lic), str(lic2)])
	var c1 := _copper()
	var mnt: Dictionary = v.call("buy_copper", "VENDOR26", "MOUNT08", 1, "d4-mount")
	var rep: Dictionary = v.call("buy_copper", "VENDOR26", "MOUNT08", 1, "d4-mount")
	_check(bool(mnt.get("ok", false)) and _flag("MOUNT08_owned") and c1 - _copper() == 180000 and bool(rep.get("duplicate", false)),
		"the Varushi is bought once (180000 copper); repeating the same request pays nothing", "%s / repeat %s" % [str(mnt), str(rep)])
	_check(bool(mc.call("can_ride")) and bool(mc.call("set_mounted", true)), "the owned Varushi rides")
	mc.call("set_mounted", false)


# --- 4) MQ07 -------------------------------------------------------------------------------------------------------------

func _mq07() -> void:
	_open("MQ07")
	if not _check(_cur("MQ07") == "MQ07_01" or _flag("MQ07_01_complete"), "MQ07 is open (at MQ07_01, or the convoy already left with the player near)", "%s / %s" % [str(qr.call("quest_status", "MQ07")), _cur("MQ07")]):
		return
	furthest = "MQ07_01"
	var ok := await _escort("MQ07_01", "NPC001")
	if not _check(ok and _flag("road_open"), "the first convoy reaches the depot with Jory (MQ07_01, road open)", _cur("MQ07")):
		return
	furthest = "MQ07_02"
	await _talk("NPC204")
	if not _flag("MQ07_02_complete"):
		await _talk("NPC205")
	if not _check(_flag("MQ07_02_complete"), "Lenn or Mila shows the repaired spaces (MQ07_02)", _cur("MQ07")):
		return
	furthest = "MQ07_03"
	var gather: Variant = qr.call("site_position", "SET01_BLOCK01")
	if gather is Vector3:
		await _put(gather as Vector3)
	await _until(func() -> bool: return _flag("MQ07_03_complete"), 300)
	if not _check(_flag("MQ07_03_complete"), "the gathering at the ford (MQ07_03)", _cur("MQ07")):
		return
	furthest = "MQ07_04"
	var cu0 := _copper()
	await _talk("NPC004")
	await _frames(10)
	if not _check(_flag("guild_recommendation_received") and _copper() - cu0 >= 40000, "Ketta... the Guild recommendation is given and paid (MQ07_04)",
		"+%d copper, cur %s" % [_copper() - cu0, _cur("MQ07")]):
		return
	# canon audit 2026-10-20: the World Tree is revealed when MQ07_05 starts (MQ07_04_complete), hidden before
	await _frames(70)
	var trees: Array[Node] = root.find_children("world_tree*", "Node3D", true, false)
	var shown := 0
	for t: Node in trees:
		if (t as Node3D).is_visible_in_tree() and not t.has_meta(&"campaign_concealed") or t.has_meta(&"campaign_revealed"):
			shown += 1
	_check(not trees.is_empty() and shown == trees.size(), "the World Tree is revealed when MQ07_05 begins (MQ07_04 done)", "%d of %d tree nodes shown" % [shown, trees.size()])
	furthest = "MQ07_05"
	var xp_before := _xp()
	ok = await _escort("MQ07_05", "NPC001", 12000)
	if not _check(ok, "the road toward the city with Jory reaches the Confluence region (MQ07_05)", _cur("MQ07")):
		return
	_check(bool(conf.get("built")) or (conf.get("blocks") as Array).size() > 0, "the Confluence blocks stand once the road opens toward the city", "%d blocks" % (conf.get("blocks") as Array).size())
	furthest = "MQ07_06"
	var gate: Variant = qr.call("site_position", "SET03_BLOCK01")
	if gate is Vector3:
		await _put(gate as Vector3)
	await _until(func() -> bool: return _flag("MQ07_06_complete"), 600)
	await _frames(70)
	var rep: Dictionary = conf.get("topup_report")
	_check(str(qr.call("quest_status", "MQ07")) == "complete" and _flag("confluence_arrived") and _level() >= 40,
		"arriving at Confluence completes MQ07 and the character is level 40", "level %d, xp %d (was %d at MQ07_05), top-up %s" % [_level(), _xp(), xp_before, JSON.stringify(rep)])
	if str(qr.call("quest_status", "MQ07")) == "complete":
		furthest = "MQ07 complete"


# --- 5) the 38-40 sides --------------------------------------------------------------------------------------------------

func _late_sides() -> void:
	# S30: walk with the worker to the stop, let them choose, finish the trip
	_open("S30")
	if _cur("S30") == "S30_1":
		await _talk("NPC007", ["accept"])
		_open("S30")
	_info("S30 before the walk", "%s / %s, requires_ok %s, last_error %s" % [str(qr.call("quest_status", "S30")), _cur("S30"), str(qr.call("requires_ok", "S30_1")), str(qr.get("last_error"))])
	var ok30 := await _escort("S30_1", "NPC204")
	if ok30:
		await _talk("NPC204")
		ok30 = await _escort("S30_3", "NPC204")
		if str(qr.call("quest_status", "S30")) != "complete":
			await _talk("NPC007")
	_check(str(qr.call("quest_status", "S30")) == "complete", "S30 The Morning After the Road Opens by the real path (escort, talk, escort)", "cur %s" % _cur("S30"))
	# S22: the descendant, the song, Ilen
	_open("S22")
	await _use(_obj("OBJ_S22_DESCENDANT"))
	await _use(_obj("OBJ_OLD_SONG"))
	await _talk("NPC209")
	_check(str(qr.call("quest_status", "S22")) == "complete", "S22 Someone Who Still Knows the Song by the real E path", "cur %s" % _cur("S22"))
	# S24: choose, two workspaces, supplies, both workers
	_open("S24")
	await _talk("NPC205", ["help station keeper first"])
	await _use(_obj("OBJ_S24_STATION_WORKSPACE"))
	await _use(_obj("OBJ_S24_SURFACE_WORKSPACE"))
	await _talk("NPC204", ["deliver"])   # one hand-over to each worker (S24_2 deliver_to)
	await _talk("NPC205", ["deliver"])
	await _talk("NPC204")
	await _talk("NPC205")
	_check(str(qr.call("quest_status", "S24")) == "complete", "S24 Work on Their Own Terms by the real E path", "cur %s" % _cur("S24"))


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
	if not _check(str(qr.call("quest_status", "MQ06")) == "complete", "fast-forward: the opening and MQ01-MQ06 complete (stated)", "level %d" % _level()):
		return false
	var sides: Array[String] = []
	for q: String in quests.keys():
		var qd: Dictionary = quests[q]
		if str(qd.get("kind", "")) == "side" and int(qd.get("min_level", 99)) < 38 and not LATE_SIDES.has(q):
			sides.append(q)
	sides.sort()
	var done: Array[String] = []
	var miss: Array[String] = []
	for q: String in sides:
		if await _ff_quest(q):
			done.append(q)
		else:
			miss.append("%s@%s" % [q, _cur(q)])
	_check(miss.is_empty(), "fast-forward: every side quest under level 38 completes (stated)", "%d sides done; not done %s" % [done.size(), str(miss).left(400)])
	_info("level after fast-forward", "level %d xp %d" % [_level(), _xp()])
	return true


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
	print("D4RUN FURTHEST %s" % furthest)
	var camp_n := root.get_node_or_null("Campaign")
	if camp_n and bool(camp_n.call("is_active")):
		camp_n.call("leave_profile")
	if not catcher.others.is_empty():
		_info("warnings from other campaign scripts (not counted)", " / ".join(catcher.others).left(1500))
	_check(catcher.ours.is_empty(), "no script errors from scripts/campaign, and no warnings from the depot module or this test", " / ".join(catcher.ours).left(2000))
	print("D4RUN RESULT %s  (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
