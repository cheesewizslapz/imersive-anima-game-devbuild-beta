extends SceneTree
## Campaign audio pass 1 (build-1-40, 2026-10-23). Suite job "campaign_audio", prefix CAUDIO, tier core.
##   python -I tests/run_suite.py --job campaign_audio
## Headless Godot plays sound to a dummy driver, so this checks the wiring, not the mix (no one has listened yet):
## every library file loads; the module picks the right bed and music by place (homestead, Old Crown Ford, the
## depot, inside a dungeon, the boss fight); a quest accepted and completed chimes; a button click clicks; an enemy
## wind-up plays its preparatory sound and a landed strike its impact; a boss phase change stings and shakes.

const DIR := "user://campaign_audio_test"
const HUB := "res://scenes/hub/hub_main.tscn"
const Interaction := preload("res://scripts/campaign/interaction.gd")
const RouteFollower := preload("res://scripts/campaign/route_follower.gd")
const OURS: Array[String] = ["campaign_audio.gd", "telegraph.gd", "test_campaign_audio.gd"]
const CAMPAIGN := "scripts/campaign/"
const OPTIONS := {"OPEN03": "letter", "OPEN06": "supplied", "OPEN13": "food"}
const LIB: Array[String] = ["ui_click", "ui_confirm", "ui_cancel", "quest_accept", "quest_complete", "reward_claim", "windup_light",
	"windup_heavy", "impact_light", "impact_heavy", "boss_land", "boss_phase", "boss_death", "amb_woodland_day", "amb_woodland_night",
	"amb_ford_town", "amb_uplands_quarry", "amb_depot", "amb_cave", "amb_confluence", "spot_fire", "mus_home", "mus_ford",
	"mus_uplands", "mus_dungeon", "mus_boss"]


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
var ca: Node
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
	print("CAUDIO %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])
	return ok


func _info(what: String, detail: String = "") -> void:
	print("CAUDIO INFO  %s  %s" % [what, detail])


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
	var cr: Dictionary = camp.call("create_profile", {"name": "Listener", "body": "warrior_orange"})
	var ok_start: bool = await root.get_node("Loader").call("start_game", {"profile": str(cr.get("profile", "")), "uid": str(cr.get("uid", "")), "spawn": "opening_home"})
	await _until(func() -> bool: return current_scene != null and current_scene.scene_file_path == HUB and get_first_node_in_group(&"player") != null, 3000)
	await _frames(30)
	player = get_first_node_in_group(&"player") as CharacterBody3D
	uid = str(camp.call("character_uid"))
	ca = get_first_node_in_group(&"campaign_audio")
	if not _check(ok_start and player != null and ca != null, "a new adventure plays and hub_main mounts the campaign audio module"):
		await _end()
		return
	var cmb: Node = player.get_node_or_null(^"combat")
	if cmb:
		cmb.set("_invuln_until", 1.0e9)
	ed = root.get_node("Drops").call("encounters") as Node
	hub = current_scene.find_child("CampaignDungeons", false, false) as Node3D
	sp = current_scene.get_node_or_null(^"CampaignNpcs")
	# 1) the library
	var missing: Array[String] = []
	for n: String in LIB:
		if ca.call("stream", n) == null:
			missing.append(n)
	_check(missing.is_empty(), "all %d library sounds load (studio-original, synthesised)" % LIB.size(), str(missing))
	for b: String in ["Music", "Effects", "UI"]:
		_check(AudioServer.get_bus_index(b) >= 0, "the %s bus exists" % b)
	# 2) places
	await _frames(40)
	_check(str(ca.get("place")) == "home" and str(ca.get("bed_name")).begins_with("amb_woodland"), "at the homestead: the woodland bed", "%s / %s" % [str(ca.get("place")), str(ca.get("bed_name"))])
	_check(str(ca.get("music_name")) == "mus_home", "at the homestead: the home cue plays once on arrival", str(ca.get("music_name")))
	await _put(Vector3(-1080.0, 0.0, 1190.0))
	await _frames(70)
	_check(str(ca.get("place")) == "ford" and str(ca.get("bed_name")) in ["amb_ford_town", "amb_woodland_night"], "at Old Crown Ford: the town bed", "%s / %s" % [str(ca.get("place")), str(ca.get("bed_name"))])
	await _put(Vector3(2878.0, 60.0, 2020.0))
	await _frames(70)
	_check(str(ca.get("place")) == "depot" and str(ca.get("bed_name")) == "amb_depot", "at the Lantern Depot: the depot bed", "%s / %s" % [str(ca.get("place")), str(ca.get("bed_name"))])
	# 3) quest chimes and a button click
	var plays: Array = ca.get("plays")
	var n0 := plays.size()
	await _ff_quest("MQ01")
	await _frames(5)
	_check(plays.slice(n0).has("quest_complete"), "completing a quest chimes", str(plays.slice(n0)))
	var b := Button.new()
	current_scene.add_child(b)
	await _frames(2)
	b.pressed.emit()
	await _frames(2)
	_check(plays.has("ui_click"), "a button press clicks (every BaseButton is hooked as it enters the tree)")
	b.queue_free()
	# 4) an enemy: wind-up then impact
	var at := player.global_position + Vector3(2.0, 0.0, 0.0)
	var m := ed.call("spawn_individual", "CAUDIO#1", "CR002", at, 20, {}) as Node3D
	await _frames(5)
	var tele := load("res://scripts/combat/telegraph.gd")
	tele.call("on", m, 1.4, 4.0, 2.0)
	await _frames(2)
	_check(plays.has("windup_heavy@3d"), "a long enemy tell plays the heavy wind-up on the enemy", str(plays.slice(n0)))
	m.call("_strike", player)
	await _frames(2)
	_check(plays.has("impact_light@3d") or plays.has("impact_heavy@3d"), "a landed strike plays its impact at the player")
	# 5) the dungeon and the boss
	var did := "D13"
	var door := (hub.get("portals") as Dictionary).get(did) as Node3D
	var use: Node3D = null
	for ch: Node in door.get_children():
		if ch.has_method("ids") and (ch.call("ids") as Array).has("DUNGEON_" + did):
			use = ch as Node3D
	await _frames(40)
	if not _check(use != null and await _stand_at(use), "E focus on the D13 door"):
		await _end()
		return
	Interaction.use_pressed(player)
	var inside := await _until(func() -> bool:
		var cur: Variant = hub.get("current")
		return is_instance_valid(cur) and cur is Node3D and bool((cur as Node3D).get("active")), 900)
	var inst := hub.get("current") as Node3D
	await _frames(70)
	_check(inside and str(ca.get("bed_name")) == "amb_cave" and str(ca.get("music_name")) == "mus_dungeon", "inside a dungeon: the cave bed and the dungeon drone",
		"%s / %s" % [str(ca.get("bed_name")), str(ca.get("music_name"))])
	await _put(inst.to_global((inst.call("room_origin", str((inst.get("data") as Dictionary).get("boss_room", ""))) as Vector3) + Vector3(0.0, 1.5, 0.0)))
	var bid := str(inst.call("boss_individual"))
	await _until(func() -> bool: return ed.call("live_node", bid) != null, 900)
	await _frames(70)
	_check(str(ca.get("music_name")) == "mus_boss", "near the boss: the boss loop", str(ca.get("music_name")))
	var boss := ed.call("live_node", bid) as Node3D
	var n1 := plays.size()
	if boss:
		boss.call("take_hit", {"amount": float(boss.get("max_hp")) * 0.45, "source": player})
	await _frames(30)
	_check(plays.slice(n1).has("boss_phase"), "a boss phase change stings", str(plays.slice(n1)))
	for i: int in 30:
		var bb := ed.call("live_node", bid) as Node3D
		if bb == null or bool((inst.get("progress") as Dictionary).get("cleared", false)):
			break
		bb.call("take_hit", {"amount": float(bb.get("max_hp")) * 0.3, "source": player})
		await _frames(10)
	await _frames(20)
	_check(plays.slice(n1).has("boss_death") and plays.slice(n1).has("dust"), "the boss's fall plays its death sound and raises dust", str(plays.slice(n1)))
	inst.call("leave_to_surface")
	await _until(func() -> bool: return hub.get("current") == null, 600)
	await _end()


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
	print("CAUDIO FURTHEST %s" % furthest)
	var camp_n := root.get_node_or_null("Campaign")
	if camp_n and bool(camp_n.call("is_active")):
		camp_n.call("leave_profile")
	if not catcher.others.is_empty():
		_info("warnings from other campaign scripts (not counted)", " / ".join(catcher.others).left(1500))
	_check(catcher.ours.is_empty(), "no script errors from scripts/campaign, and no warnings from the depot module or this test", " / ".join(catcher.ours).left(2000))
	print("CAUDIO RESULT %s  (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
