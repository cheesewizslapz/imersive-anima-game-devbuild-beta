extends SceneTree
## Quest guidance on screen (build-1-40, 2026-10-23; Tyler: "add tips and where to go on the minimap, show the E in a
## small icon beside the action, more description with the quests"). Suite job "quest_ui", prefix QUESTUI, tier core.
## After the opening (fast-forwarded, stated) at Old Crown Ford:
##   1) the tracker says what to do in plain words (who / what by name), a description, and how far and which way;
##   2) the minimap gets a pin for the active step and "!" pins for people with quests nearby;
##   3) a gold "!" floats over a side quest giver, a "?" over the person the active step wants, a "◆" over a quest object;
##   4) standing at a quest NPC shows "[E] Talk to <name>" over them and the key-cap hint row at the bottom.

const DIR := "user://quest_ui_test"
const HUB := "res://scenes/hub/hub_main.tscn"
const Interaction := preload("res://scripts/campaign/interaction.gd")
const RouteFollower := preload("res://scripts/campaign/route_follower.gd")
const OURS: Array[String] = ["quest_markers.gd", "quest_text.gd", "quest_tracker.gd", "test_quest_ui.gd"]
const CAMPAIGN := "scripts/campaign/"
const BagSlotS := preload("res://scripts/hud/widgets/bag_slot.gd")
const OPTIONS := {"OPEN03": "letter", "OPEN06": "supplied", "OPEN13": "food"}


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
var qm: Node3D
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
	print("QUESTUI %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])
	return ok


func _info(what: String, detail: String = "") -> void:
	print("QUESTUI INFO  %s  %s" % [what, detail])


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
	_isolate()
	var cr: Dictionary = camp.call("create_profile", {"name": "Lost Traveller", "body": "warrior_orange"})
	var ok_start: bool = await root.get_node("Loader").call("start_game", {"profile": str(cr.get("profile", "")), "uid": str(cr.get("uid", "")), "spawn": "opening_home"})
	await _until(func() -> bool: return current_scene != null and current_scene.scene_file_path == HUB and get_first_node_in_group(&"player") != null, 3000)
	await _frames(30)
	player = get_first_node_in_group(&"player") as CharacterBody3D
	uid = str(camp.call("character_uid"))
	qm = current_scene.get_node_or_null(^"QuestMarkers") as Node3D
	sp = current_scene.get_node_or_null(^"CampaignNpcs")
	runner = Interaction.runner(self)
	var hs := root.get_node("HudService")   # headless runs do not attach the HUD by themselves
	hs.set("auto_attach", true)
	hs.call("_check_scene", true)
	await _frames(3)
	if hs.get("_bridge") == null:
		var gb: Node = (load("res://scripts/hud/game_bridge.gd") as GDScript).new()
		root.add_child(gb)
		gb.call("attach", current_scene)
	if not _check(ok_start and qm != null and sp != null, "hub_main mounts the quest markers"):
		await _end()
		return
	# at home: the first step
	await _frames(40)
	var q0: Array = root.get_node("UiState").get("quests")
	var o0: Dictionary = ((q0[0] as Dictionary).get("objectives", [{}]) as Array)[0] if not q0.is_empty() else {}
	_check(str(o0.get("action", "")).begins_with("Talk to"), "the first step reads as a plain instruction with names", str(o0))
	for q: String in ["MQ01", "MQ02"]:
		await _ff_quest(q)
	await _until(func() -> bool: return bool(sp.call("is_settled")), 900)
	_open_mq03()
	var elda := sp.call("npc", "NPC004") as Node3D
	await _put(elda.global_position + Vector3(14.0, 0.0, 0.0))
	await _frames(90)
	for _k: int in 6:   # the opening's reward choices pop up one after another; set them aside
		if not bool(runner.call("is_open")):
			break
		runner.call("close", false)
		await _frames(3)
	var m0: Dictionary = qm.get("marked")
	_check(str(m0.get("NPC004", "")) == "!", "a gold ! over Elda, who offers MQ03", str(m0).left(200))
	# accept MQ03 by E, then the active step gets its own markers
	await _stand_at(elda)
	for _k: int in 6:
		if not bool(runner.call("is_open")):
			break
		runner.call("close", false)
		await _frames(3)
	await _frames(30)
	var ft0 := str(qm.get("focus_text"))
	var cap0: Variant = (current_scene.get("hud") as Node).get("_hint_key") if current_scene.get("hud") else null
	_check(ft0.begins_with("[E]") and ft0.contains("Talk to"), "beside a quest NPC: [E] Talk to <name> floats over them", ft0)
	_check(cap0 is Label and str((cap0 as Label).text) == "E", "the bottom hint shows E as a key-cap beside the action", str((current_scene.get("hud") as Node).get("hint").text) if current_scene.get("hud") else "no hud")
	for _k: int in 3:
		if str(qr.call("quest_status", "MQ03")) == "active":
			break
		await _press_e(["accept"])
	await _put(elda.global_position + Vector3(20.0, 0.0, 0.0))
	await _frames(150)
	_info("minimap keys", str((root.get_node("UiState").get("minimap") as Dictionary).keys()))
	var quests: Array = root.get_node("UiState").get("quests")
	var mq3: Dictionary = {}
	for v: Variant in quests:
		if str((v as Dictionary).get("id", "")) == "MQ03":
			mq3 = v
	var obj: Dictionary = ((mq3.get("objectives", [{}]) as Array)[0]) if not mq3.is_empty() else {}
	_info("MQ03 tracker row", str(obj))
	_check(str(obj.get("action", "")) != "" and str(obj.get("action", "")) != str(obj.get("text", "")), "the tracker row carries a plain instruction", str(obj.get("action", "")))
	var tracker := current_scene.find_children("*", "PanelContainer", true, false).filter(func(n: Node) -> bool: return n.get_script() != null and str(n.get_script().resource_path).ends_with("quest_tracker.gd"))
	var where := ""
	if not tracker.is_empty():
		where = str((tracker[0] as Node).get("_where").get("MQ03", ""))
	_check(where.contains(" m ") or where == "right here", "the tracker says how far and which way the next step is", where)
	var pins: Array = (root.get_node("UiState").get("minimap") as Dictionary).get("pins", [])
	var kinds: Dictionary = {}
	for p: Variant in pins:
		kinds[str((p as Dictionary).get("kind", ""))] = int(kinds.get(str((p as Dictionary).get("kind", "")), 0)) + 1
	_check(kinds.has("objective") or kinds.has("turn_in"), "the minimap has a pin for the active step", str(kinds))
	_check(kinds.has("offer"), "the minimap shows people with side quests near the Ford", str(kinds))
	var m: Dictionary = qm.get("marked")
	var glyphs: Dictionary = {}
	for k: String in m:
		glyphs[str(m[k])] = true
	_check(glyphs.has("!"), "a gold ! floats over someone with a side quest", str(m).left(300))
	_check(glyphs.has("?") or glyphs.has("◆"), "a ? or ◆ marks what the active step wants", str(m).left(300))
	_check((qm.get("markers") as Dictionary).size() > 0, "markers are drawn in the world", str((qm.get("markers") as Dictionary).size()))
	await _attack_check()
	_bag_check()
	await _end()


## Tyler 2026-10-24 "can't move items in bag and no descriptions".
func _bag_check() -> void:
	var inv := root.get_node("Inventory")
	inv.call("add", "M_FISHING_01", 2, {}, uid)
	inv.call("add", "M_MINING_01", 1, {}, uid)
	var bag: Array = inv.call("bag", uid)
	var a := bag.size() - 2
	var b := bag.size() - 1
	var ida := str((bag[a] as Dictionary)["id"])
	var ok := bool(inv.call("move", a, b, uid))
	bag = inv.call("bag", uid)
	_check(ok and str((bag[b] as Dictionary)["id"]) == ida, "dragging a bag card onto another swaps them", "%s now at %d" % [ida, b])
	var desc := BagSlotS.describe(inv, bag[b], "")
	var rec: Dictionary = inv.call("item", ida)
	_check(desc.begins_with(str(rec.get("name", "?"))) and desc.split("\n").size() >= 4 and (str(rec.get("use", "")) == "" or desc.contains(str(rec.get("use", "")))),
		"a bag card's tooltip names and describes the item", desc.replace("\n", " | ").left(200))
	var host := Control.new()
	root.add_child(host)
	var page: Control = (load("res://scripts/hud/window_pages.gd") as GDScript).call("_bag", host, "")
	host.add_child(page)
	var cards := page.find_children("*", "PanelContainer", true, false).filter(func(n: Node) -> bool: return n.get_script() == BagSlotS)
	_check(cards.size() >= 2 and (cards[0] as Control).tooltip_text.length() > 20, "the Bags window builds draggable, described cards", "%d cards" % cards.size())
	host.queue_free()


## Tyler 2026-10-24 "I couldn't attack": the attack key (F) in an adventure selects the nearest enemy in front and hits.
func _attack_check() -> void:
	var ed2 := root.get_node("Drops").call("encounters") as Node
	var fwd := -player.global_transform.basis.z
	fwd.y = 0.0
	var at := player.global_position + fwd.normalized() * 2.5
	var m := ed2.call("spawn_individual", "QUESTUI_FOE#1", "CR001", at, 9, {}) as Node3D
	await _frames(20)
	var hp0 := float(m.get("hp")) if m else -1.0
	player.set("controls_enabled", true)
	var cam: Camera3D = root.get_viewport().get_camera_3d()
	if cam:   # the camera looks the way the player faces, so the foe is in front
		cam.look_at(Vector3(at.x, at.y + 1.0, at.z))
	Input.action_press("attack")
	await _frames(6)
	Input.action_release("attack")
	await _frames(60)
	var hp1 := float(m.get("hp")) if is_instance_valid(m) else 0.0
	var sel: Variant = (player.get_node(^"skills") as Node).get("target")
	_check(m != null and hp1 < hp0, "pressing the attack key (F) with nothing selected targets the enemy in front and hits it", "hp %.0f -> %.0f, target %s" % [hp0, hp1, str(sel)])


func _open_mq03() -> void:
	if str(qr.call("quest_status", "MQ03")) == "offered":
		pass   # left on offer: the "!" over Elda is part of the check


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


func _end() -> void:
	await _frames(2)
	print("QUESTUI FURTHEST %s" % furthest)
	var camp_n := root.get_node_or_null("Campaign")
	if camp_n and bool(camp_n.call("is_active")):
		camp_n.call("leave_profile")
	if not catcher.others.is_empty():
		_info("warnings from other campaign scripts (not counted)", " / ".join(catcher.others).left(1500))
	_check(catcher.ours.is_empty(), "no script errors from scripts/campaign, and no warnings from the depot module or this test", " / ".join(catcher.ours).left(2000))
	print("QUESTUI RESULT %s  (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
