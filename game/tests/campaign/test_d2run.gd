extends SceneTree
## D2 Lantern Depot, MQ04-MQ05 (build-1-40, 2026-10-20). Suite job "d2run", prefix D2RUN, tier core.
##   python -I tests/run_suite.py --job d2run
## Loads a new adventure into the real hub, mounts the D1 quarry and scripts/campaign/region_r02_depot.gd (the hub_main
## lines; until they land this test mounts them, then rebuilds the story-NPC spawner), then:
##   1) the world: six SET02 blocks with greybox buildings, flora around each, the OP_OBJ11 barricade, the pack spot;
##   2) fast-forward (stated; QuestRunner.complete_record with receipts): the opening, MQ01-MQ03, and every side quest
##      with a minimum level under 25 (the levels 1-24 sides, including D2's S02 S10 S12 S13 S14 S17 S19 S21 S79);
##   3) MQ04 by the real E path and real encounters: Ketta (MQ04_01), the warning stone, the territorial pack (three
##      CR002 at this module's spot, struck dead), the abandoned tools, the barricade, Ketta (MQ04_06, paid once);
##   4) MQ05: D02 entered by E, the threshold, the work spine (ENC_D02_WORK_SPINE, four CR001 struck), Oruveth struck
##      through his phases (first clear paid once; a second clear pays nothing), offers suppressed during the rescue,
##      Nell by E (MQ05_04), the escape ramp held (MQ05_05, this module's survive hook), Eris by E (MQ05_06);
##   5) class level 31 or more by the canon sums.
## Moves are teleports (stated speed-up); the player is invulnerable. Saves etc. live in a scratch user:// folder.

const DIR := "user://d2run_test"
const HUB := "res://scenes/hub/hub_main.tscn"
const Interaction := preload("res://scripts/campaign/interaction.gd")
const RouteFollower := preload("res://scripts/campaign/route_follower.gd")
const Quarry := preload("res://scripts/campaign/region_r02_quarry.gd")
const Depot := preload("res://scripts/campaign/region_r02_depot.gd")
const OURS: Array[String] = ["region_r02_depot.gd", "test_d2run.gd"]
const CAMPAIGN := "scripts/campaign/"
const MAINS: Array[String] = ["OPEN", "MQ01", "MQ02", "MQ03"]
const OPTIONS := {"OPEN03": "letter", "OPEN06": "supplied", "OPEN13": "food"}
const D2_SIDES: Array[String] = ["S02", "S10", "S12", "S13", "S14", "S17", "S19", "S21", "S79"]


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
var depot: Node3D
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
	print("D2RUN %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])
	return ok


func _info(what: String, detail: String = "") -> void:
	print("D2RUN INFO  %s  %s" % [what, detail])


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
	var cr: Dictionary = camp.call("create_profile", {"name": "Depot Watch", "body": "warrior_orange"})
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
	Quarry.mount(current_scene)
	var t0 := Time.get_ticks_msec()
	depot = Depot.mount(current_scene)
	var mount_ms := Time.get_ticks_msec() - t0
	sp = current_scene.get_node_or_null(^"CampaignNpcs")
	if not _check(depot != null and bool(depot.get("built")) and sp != null and hub != null, "the depot module builds in the real hub", "%d ms" % mount_ms):
		await _end()
		return
	sp.call("_rebuild")
	await _until(func() -> bool: return bool(sp.call("is_settled")), 900)
	await _frames(10)
	_world()
	if not await _fast_forward():
		await _end()
		return
	await _mq04()
	await _mq05()
	await _levels()
	await _end()


## 5) The band closes at 31. Canon pays quests and first clears; the rest of the 24-31 band is ordinary R02 hunting
## (kill XP = one class step / 35, canon_creature_adapter). Like cford, the shortfall is filled with stated ordinary
## CR002 kills at the band level and the count is reported, so a balance drift shows as a number, not a silent pass.
func _levels() -> void:
	var quest_xp := _xp()
	var quest_lvl := _level()
	var kills := 0
	var at := player.global_position + Vector3(6.0, 0.0, 0.0)
	at.y = RouteFollower.terrain_y(current_scene, at.x, at.z)
	while _level() < 31 and kills < 150:
		var m := ed.call("spawn_individual", "D2RUN_R02#%d" % kills, "CR002", at + Vector3(float(kills % 5) * 2.0, 0.0, 3.0), 28, {}) as Node3D
		kills += 1
		if m == null:
			break
		m.call("take_hit", {"amount": 999999.0, "source": player})
		await _frames(3)
	_check(_level() >= 31 and kills <= 120, "class level 31 by the end of MQ05: canon sums plus at most 120 ordinary R02 kills",
		"quests and clears: level %d (%d XP); %d ordinary level-28 kills added; now level %d, xp %d" % [quest_lvl, quest_xp, kills, _level(), _xp()])


# --- 1) the world --------------------------------------------------------------------------------------------------------

func _world() -> void:
	var st: Dictionary = depot.get("stats")
	_info("build", JSON.stringify(st))
	_info("notes", str(depot.get("notes")))
	_check((depot.get("missing_assets") as Array).is_empty(), "every model the depot uses exists (no new imports)", str(depot.get("missing_assets")))
	var per: Dictionary = {}
	for b: Dictionary in depot.get("buildings"):
		per[str(b["block"])] = int(per.get(str(b["block"]), 0)) + 1
	_check(per.size() == 6 and int(st.get("buildings", 0)) >= 15, "all six SET02 blocks have greybox buildings", str(per))
	_check(float(st.get("height_span_m", 0.0)) > 200.0, "the depot spans its canon height (blocks from about y 37 to y 271)", "%.1f m" % float(st.get("height_span_m", 0.0)))
	_check(int(st.get("flora_tall", 0)) >= 60 and int(st.get("flora_mid", 0)) >= 60 and int(st.get("flora_shrub", 0)) >= 200,
		"layered flora encloses the blocks (tall, mid, understory)", "tall %d mid %d shrub %d ground %d rock %d" % [int(st.get("flora_tall", 0)),
		int(st.get("flora_mid", 0)), int(st.get("flora_shrub", 0)), int(st.get("flora_ground", 0)), int(st.get("flora_rock", 0))])
	var bad: Array[String] = []
	for id: String in ["OBJ_MQ04_ABANDONED_TOOLS"]:
		var r: Dictionary = sp.call("object_report", id)
		if r.is_empty() or not bool(r.get("ok", false)):
			bad.append("%s(%s)" % [id, str(r.get("why", "no row"))])
	_check(bad.is_empty() and depot.get("barricade") != null, "the abandoned tools settle and the OP_OBJ11 barricade stands at BLOCK05", str(bad))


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
	if not _check(str(qr.call("quest_status", "MQ03")) == "complete", "fast-forward: the opening and MQ01-MQ03 complete (stated)", "level %d" % _level()):
		return false
	var sides: Array[String] = []
	for q: String in quests.keys():
		var qd: Dictionary = quests[q]
		if str(qd.get("kind", "")) == "side" and (int(qd.get("min_level", 99)) < 25 or D2_SIDES.has(q)):
			sides.append(q)
	sides.sort()
	var done: Array[String] = []
	var miss: Array[String] = []
	for q: String in sides:
		if await _ff_quest(q):
			done.append(q)
		else:
			miss.append("%s@%s" % [q, _cur(q)])
	var d2_ok := true
	for q: String in D2_SIDES:
		d2_ok = d2_ok and done.has(q)
	_check(d2_ok, "fast-forward: D2's sides S02 S10 S12 S13 S14 S17 S19 S21 S79 complete (stated)", "%d sides done; not done %s" % [done.size(), str(miss).left(400)])
	_info("level after fast-forward", "level %d xp %d" % [_level(), _xp()])
	return true


# --- 3) MQ04 -------------------------------------------------------------------------------------------------------------

func _mq04() -> void:
	if ["available", "offered"].has(str(qr.call("quest_status", "MQ04"))):
		qr.call("accept", "MQ04")
	if not _check(_cur("MQ04") == "MQ04_01", "MQ04 is open at MQ04_01", "%s / %s" % [str(qr.call("quest_status", "MQ04")), _cur("MQ04")]):
		return
	furthest = "MQ04_01"
	await _talk("NPC003")
	if not _check(_flag("MQ04_01_complete"), "E at Ketta plans the outing (MQ04_01)", _cur("MQ04")):
		return
	furthest = "MQ04_02"
	await _use(_obj("OBJ_MQ04_WARNING_STONE"))
	if not _check(_flag("MQ04_02_complete"), "E at the warning stone (MQ04_02)", _cur("MQ04")):
		return
	furthest = "MQ04_03"
	var spot: Vector3 = depot.get("pack_spot")
	await _put(spot + Vector3(10.0, 0.0, 0.0))
	await _until(func() -> bool: return ed.call("live_node", "ENC_MQ04_03_PACK#3") != null, 600)
	var struck := 0
	for i: int in 3:
		var m := ed.call("live_node", "ENC_MQ04_03_PACK#%d" % (i + 1)) as Node3D
		if m:
			m.call("take_hit", {"amount": 99999.0, "source": player})
			struck += 1
			await _frames(2)
	await _until(func() -> bool: return _flag("MQ04_03_complete"), 600)
	if not _check(struck == 3 and _flag("MQ04_03_complete"), "the territorial pack (three CR002) comes on the haul-track approach; three kills complete MQ04_03",
		"%d struck, spot %s, cur %s" % [struck, str((depot.get("encounter_spots") as Dictionary).get("ENC_MQ04_03_PACK")), _cur("MQ04")]):
		return
	furthest = "MQ04_04"
	await _use(_obj("OBJ_MQ04_ABANDONED_TOOLS"))
	if not _check(_flag("MQ04_04_complete"), "E at the abandoned tools at the outer camp (MQ04_04)", _cur("MQ04")):
		return
	furthest = "MQ04_05"
	await _use(depot.get("barricade") as Node3D)
	if not _check(_flag("MQ04_05_complete") and _flag("rescue_route_known"), "E at the lower entrance finds it fastened from outside (MQ04_05)", _cur("MQ04")):
		return
	furthest = "MQ04_06"
	var xp0 := _xp()
	var cu0 := _copper()
	await _talk("NPC003")
	await _frames(10)
	var paid := _copper() - cu0
	_check(str(qr.call("quest_status", "MQ04")) == "complete" and _flag("rescue_support_dispatched") and paid >= 27200,
		"E at Ketta sends for the rescue: MQ04 completes and pays", "+%d XP +%d copper, level %d" % [_xp() - xp0, paid, _level()])
	var xp1 := _xp()
	_check(not bool(qr.call("complete_record", "MQ04_06")) and _xp() == xp1, "MQ04 never pays twice")


# --- 4) MQ05 -------------------------------------------------------------------------------------------------------------

func _door_use() -> Node3D:
	var door := (hub.get("portals") as Dictionary).get("D02") as Node3D
	if door:
		for ch: Node in door.get_children():
			if ch.has_method("ids") and (ch.call("ids") as Array).has("DUNGEON_D02"):
				return ch as Node3D
	return null


func _enter_by_e() -> Node3D:
	var use := _door_use()
	if not _check(use != null and await _stand_at(use), "E focus on the D02 door"):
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
		_info("CONTROLS STUCK OFF after leaving D02; the test turns them back on", "")
		player.set("controls_enabled", true)


func _room(inst: Node3D, rid: String) -> void:
	await _put(inst.to_global((inst.call("room_origin", rid) as Vector3) + Vector3(0.0, 1.5, 0.0)))
	await _frames(20)


func _mq05() -> void:
	if ["available", "offered"].has(str(qr.call("quest_status", "MQ05"))):
		qr.call("accept", "MQ05")
	if not _check(_cur("MQ05") == "MQ05_01", "MQ05 is open at MQ05_01", "%s / %s" % [str(qr.call("quest_status", "MQ05")), _cur("MQ05")]):
		return
	furthest = "MQ05_01"
	var inst := await _enter_by_e()
	if not _check(inst != null, "E at the D02 door enters the Watchtower Lower Halls (loading screen)"):
		return
	await _room(inst, "D02_ROOM01")
	if not _check(_flag("MQ05_01_complete"), "the braced threshold is secured (MQ05_01)", _cur("MQ05")):
		return
	furthest = "MQ05_02"
	await _room(inst, "D02_ROOM02")
	var spine_seen := await _until(func() -> bool: return ed.call("live_node", "D02_ROOM02#4") != null, 600)
	var struck := 0
	for i: int in 4:
		var m := ed.call("live_node", "D02_ROOM02#%d" % (i + 1)) as Node3D
		if m:
			m.call("take_hit", {"amount": 99999.0, "source": player})
			struck += 1
			await _frames(2)
	await _until(func() -> bool: return _flag("MQ05_02_complete"), 600)
	if not _check(spine_seen and struck == 4 and _flag("MQ05_02_complete"), "the work spine (ENC_D02_WORK_SPINE, four CR001) is cleared (MQ05_02)",
		"%d struck, cur %s" % [struck, _cur("MQ05")]):
		return
	furthest = "MQ05_03"
	var xp0 := _xp()
	var boss_id := str(inst.call("boss_individual"))
	await _room(inst, "D02_ROOM03")
	var seen := await _until(func() -> bool: return ed.call("live_node", boss_id) != null, 900)
	var supp := bool(qr.call("offers_suppressed"))
	for i: int in 3000:
		if bool((inst.get("progress") as Dictionary).get("cleared", false)):
			break
		var b := ed.call("live_node", boss_id) as Node3D
		if b != null and i % 20 == 0:
			b.call("take_hit", {"amount": float(b.get("max_hp")) * 0.22, "source": player})
		await process_frame
	await _frames(10)
	var key := str(camp.call("receipt_key", "dungeon_clear:D02"))
	_check(seen and bool((inst.get("progress") as Dictionary).get("cleared", false)) and bool(camp.call("has_receipt", key)) and _flag("MQ05_03_complete"),
		"Oruveth falls through his phases; the D02 first clear pays (MQ05_03)", "boss %s, +%d XP, cur %s" % [boss_id, _xp() - xp0, _cur("MQ05")])
	_check(supp, "optional offers are suppressed during the continuous rescue (MQ05_03)")
	var xp1 := _xp()
	var again: Dictionary = inst.call("mark_cleared", "killed")
	_check(again.is_empty() and _xp() == xp1, "a second D02 clear pays nothing")
	await _leave(inst)
	furthest = "MQ05_04"
	await _talk("NPC007")
	if not _check(_flag("MQ05_04_complete"), "E at Nell reaches her refuge (MQ05_04)", _cur("MQ05")):
		return
	furthest = "MQ05_05"
	var inst2 := await _enter_by_e()
	if not _check(inst2 != null, "back into D02 for the escape ramp"):
		return
	await _room(inst2, "D02_ROOM04")
	await _until(func() -> bool: return _flag("MQ05_05_complete"), 2400)
	_check(_flag("MQ05_05_complete"), "holding the escape ramp (D02_ROOM04) completes MQ05_05", "hold %.1f s, cur %s" % [float(depot.get("hold_s")), _cur("MQ05")])
	await _leave(inst2)
	furthest = "MQ05_06"
	var cu0 := _copper()
	await _talk("NPC203")
	await _frames(10)
	_check(str(qr.call("quest_status", "MQ05")) == "complete" and _flag("crew_rescued") and _copper() - cu0 >= 32800,
		"E at Eris returns the crew home: MQ05 completes and pays", "+%d copper, level %d" % [_copper() - cu0, _level()])
	if str(qr.call("quest_status", "MQ05")) == "complete":
		furthest = "MQ05 complete"


func _end() -> void:
	await _frames(2)
	print("D2RUN FURTHEST %s" % furthest)
	var camp_n := root.get_node_or_null("Campaign")
	if camp_n and bool(camp_n.call("is_active")):
		camp_n.call("leave_profile")
	if not catcher.others.is_empty():
		_info("warnings from other campaign scripts (not counted)", " / ".join(catcher.others).left(1500))
	_check(catcher.ours.is_empty(), "no script errors from scripts/campaign, and no warnings from the depot module or this test", " / ".join(catcher.ours).left(2000))
	print("D2RUN RESULT %s  (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
