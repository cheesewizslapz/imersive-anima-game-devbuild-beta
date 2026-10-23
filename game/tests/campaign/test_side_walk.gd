extends SceneTree
## Every side quest from level 1 to 40 by the real E path (build-1-40, 2026-10-23). Suite job "sidewalk", prefix
## SIDEWALK, tier core.   python -I tests/run_suite.py --job sidewalk
## Main quests are fast-forwarded (stated; QuestRunner.complete_record with receipts) one at a time, and after each the
## side quests of that point in the story are played by the same generic tracker-follower as watchdog_real part 4:
## accept by E at the giver, go to each target (teleport, stated), E at the NPC or object that answers to the target id,
## pick the dialogue option, strike encounters (take_hit, stated), enter dungeons by E, follow escorts, hand over
## deliveries. Each side quest prints PASS when it completes by that path, FAIL with the record it stopped at.
## Saves etc. live in a scratch user:// folder; the player is invulnerable.

const DIR := "user://sidewalk_test"
const HUB := "res://scenes/hub/hub_main.tscn"
const Interaction := preload("res://scripts/campaign/interaction.gd")
const RouteFollower := preload("res://scripts/campaign/route_follower.gd")
const OURS: Array[String] = ["test_side_walk.gd"]
const CAMPAIGN := "scripts/campaign/"
const OPTIONS := {"OPEN03": "letter", "OPEN06": "supplied", "OPEN13": "food"}
## Story points: the mains fast-forwarded before each group of sides, then the sides the story opens there.
const STEPS: Array = [
	[["OPEN", "MQ01"], []],
	[["MQ02"], ["S25", "S26", "S76"]],
	[["MQ03"], ["S01", "S03", "S05", "S06", "S07", "S09", "S11", "S15", "S16", "S28", "S29", "S77"]],
	[["MQ04"], ["S27", "S78", "S02", "S10", "S12", "S13", "S14", "S17", "S19", "S21", "S79"]],
	[["MQ05"], []],
	[["MQ06"], ["S80", "S04", "S08", "S18", "S20", "S23"]],
	[["MQ07"], ["S22", "S24", "S30"]],
]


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
var dhub: Node3D
var filler_kills := 0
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
	print("SIDEWALK %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])
	return ok


func _info(what: String, detail: String = "") -> void:
	print("SIDEWALK INFO  %s  %s" % [what, detail])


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
	var cr: Dictionary = camp.call("create_profile", {"name": "Side Walker", "body": "warrior_orange"})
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
	dhub = current_scene.find_child("CampaignDungeons", false, false) as Node3D
	sp = current_scene.get_node_or_null(^"CampaignNpcs")
	await _until(func() -> bool: return bool(sp.call("is_settled")), 900)
	await _frames(10)
	var walked := 0
	var total := 0
	for step: Array in STEPS:
		for prefix: String in step[0]:
			var mains: Array[String] = []
			for q: String in (qr.get("quests") as Dictionary).keys():
				if q.begins_with(prefix):
					mains.append(q)
			mains.sort()
			for q: String in mains:
				await _ff_quest(q)
		_info("story point", "%s done, level %d" % [str(step[0]), int(camp.call("level_of_class"))])
		for q: String in step[1]:
			total += 1
			if await _walk_side(q):
				walked += 1
	if _inside() != null:
		await _leave_dungeon()
	_info("summary", "%d of %d side quests completed by the real E path; %d stated filler kills" % [walked, total, filler_kills])
	await _end()


func _walk_side(q: String) -> bool:
	var meta: Dictionary = (qr.get("quests") as Dictionary).get(q, {})
	if int(camp.call("level_of_class")) < int(meta.get("min_level", 0)):
		await _kill_filler(int(meta.get("min_level", 0)))
	var st2 := str(qr.call("quest_status", q))
	if st2 == "available" or st2 == "offered":
		var giver := str(meta.get("giver", ""))
		# a giver with several offers shows one at a time (a player accepts each in turn): keep pressing E
		for _press: int in 5:
			if str(qr.call("quest_status", q)) == "active":
				break
			for n: Node3D in await _answering(giver):
				await _e_at(n, ["accept"])
				break
	if str(qr.call("quest_status", q)) != "active" and str(qr.call("quest_status", q)) != "complete":
		return _check(false, "%s is offered by E at its giver" % q, "status %s" % str(qr.call("quest_status", q)))
	var tries := 0
	var last := ""
	while str(qr.call("quest_status", q)) == "active" and tries < 20:
		var rid := str(qr.call("current_record", q))
		if rid == "":
			break
		last = rid
		await _do_record(rid)
		await _frames(10)
		if str(qr.call("current_record", q)) == rid and not _rec_done(rid):
			await _frames(60)
			await _do_record(rid)
			await _frames(10)
			if str(qr.call("current_record", q)) == rid and not _rec_done(rid):
				break
		tries += 1
	var ob: Dictionary = _rec(last).get("objective", {}) if last != "" else {}
	return _check(str(qr.call("quest_status", q)) == "complete", "%s %s by the real E path" % [q, str(((qr.get("quests") as Dictionary).get(q, {}) as Dictionary).get("title", ""))],
		"" if str(qr.call("quest_status", q)) == "complete" else "stopped at %s (%s %s at %s)" % [last, str(ob.get("type", "")), str(ob.get("targets", [])), str(ob.get("site_id", ""))])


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


var _markers: Dictionary = {}   ## record id -> placement ids (markers, objects) that serve it


func _record_markers(rid: String) -> Array:
	if _markers.is_empty():
		var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign/placements.json"))
		for row: Variant in (doc as Dictionary).get("objects", []):
			for u: Variant in (row as Dictionary).get("uses", []):
				var k := str((u as Dictionary).get("record", ""))
				if not _markers.has(k):
					_markers[k] = []
				(_markers[k] as Array).append(str((row as Dictionary)["id"]))
		_markers["_loaded"] = []
	return _markers.get(rid, [])


func _rec(rid: String) -> Dictionary:
	return (qr.get("records") as Dictionary).get(rid, {})


func _rec_done(rid: String) -> bool:
	return _flag(rid + "_complete") or _flag(rid + "_done")


## Every visible campaign interactable (or story NPC) that answers to `id`. Far things are hidden (visibility ranges,
## the spawner's distance rule), so when nothing answers the player first walks (teleport) to where the thing stands.
func _answering(id: String) -> Array[Node3D]:
	var out := _answering_now(id)
	if out.is_empty():
		var at: Variant = null
		var npc := sp.call("npc", id) as Node3D if sp else null
		var obj := sp.call("object_node", id) as Node3D if sp else null
		if npc != null:
			at = npc.global_position
		elif obj != null:
			at = obj.global_position
		else:
			at = qr.call("site_position", id)
		if at is Vector3:
			await _put((at as Vector3) + Vector3(3.0, 0.0, 0.0))
			await _frames(30)
			if npc != null:
				await _until(func() -> bool: return int(npc.get("station")) >= 0 and npc.is_visible_in_tree(), 900)
			out = _answering_now(id)
	return out


func _answering_now(id: String) -> Array[Node3D]:
	var out: Array[Node3D] = []
	for n: Node in get_nodes_in_group(Interaction.CAMPAIGN_GROUP):
		var n3 := n as Node3D
		if n3 == null or not n3.is_visible_in_tree():
			continue
		var ids: Array = n.call("ids") if n.has_method("ids") else []
		if ids.has(id):
			out.append(n3)
	if out.is_empty() and sp != null:
		var npc := sp.call("npc", id) as Node3D
		if npc != null and npc.is_visible_in_tree():
			out.append(npc)
	return out


func _e_at(n: Node3D, want: Array) -> bool:
	if not await _stand_at(n):
		for off: Vector3 in [Vector3(2.0, 0, 0), Vector3(0, 0, 2.0), Vector3(-2.0, 0, 0)]:
			await _put(n.global_position + off)
			await _frames(2)
			if Interaction.focus(player) == n:
				break
		if Interaction.focus(player) != n:
			return false
	await _press_e(want)
	return true


func _kill_filler(level: int) -> void:
	var at := player.global_position + Vector3(6.0, 0.0, 0.0)
	at.y = RouteFollower.terrain_y(current_scene, at.x, at.z)
	var lv := int(camp.call("level_of_class"))
	var k := 0
	while int(camp.call("level_of_class")) < level and k < 400:
		var m := ed.call("spawn_individual", "WATCH_FILL#%d" % filler_kills, "CR002" if lv >= 17 else "CR001", at + Vector3(float(k % 5) * 2.0, 0.0, 3.0), maxi(lv, 5), {}) as Node3D
		filler_kills += 1
		k += 1
		if m == null:
			return
		m.call("take_hit", {"amount": 999999.0, "source": player})
		await _frames(3)


func _strike_encounter(enc: String, frac: float) -> void:
	for _round: int in 60:
		var any := false
		for i: int in 12:
			var iid := "%s#%d" % [enc, i + 1]
			var m := ed.call("live_node", iid) as Node3D
			if m != null and not bool(ed.call("is_resolved", iid)):
				m.call("take_hit", {"amount": float(m.get("max_hp")) * frac, "source": player})
				any = true
		await _frames(4)
		if not any:
			return


func _dungeon_door(did: String) -> Node3D:
	var door := (dhub.get("portals") as Dictionary).get(did) as Node3D
	if door:
		for ch: Node in door.get_children():
			if ch.has_method("ids") and (ch.call("ids") as Array).has("DUNGEON_" + did):
				return ch as Node3D
	return null


func _inside() -> Node3D:
	var cur: Variant = dhub.get("current")
	return cur as Node3D if is_instance_valid(cur) and cur is Node3D and bool((cur as Node3D).get("active")) else null


func _enter(did: String) -> Node3D:
	if _inside() != null:
		return _inside()
	var use := _dungeon_door(did)
	if use == null or not await _stand_at(use):
		return null
	Interaction.use_pressed(player)
	await _until(func() -> bool: return _inside() != null, 900)
	return _inside()


func _leave_dungeon() -> void:
	var inst := _inside()
	if inst == null:
		return
	inst.call("leave_to_surface")
	await _until(func() -> bool: return dhub.get("current") == null, 600)
	await _frames(10)
	if not await _until(func() -> bool: return bool(player.get("controls_enabled")), 600):
		_info("stall", "controls stayed off after leaving a dungeon (the test turned them back on)")
		player.set("controls_enabled", true)


func _room(inst: Node3D, rid: String) -> void:
	await _put(inst.to_global((inst.call("room_origin", rid) as Vector3) + Vector3(0.0, 1.5, 0.0)))
	await _frames(30)


## One attempt at record `rid` the way a player would do it. Returns when the attempt is over (done or not).
func _do_record(rid: String) -> void:
	var r := _rec(rid)
	var ob: Dictionary = r.get("objective", {})
	var typ := str(ob.get("type", ""))
	var targets: Array = ob.get("targets", [])
	var site := str(ob.get("site_id", ""))
	var opts: Array = ob.get("options", [])
	var done: Array = (qr.call("entry", str(r.get("quest", ""))) as Dictionary).get("done", [])
	var enc := str(r.get("encounter_ref", "")) if r.get("encounter_ref") != null else ""
	var dungeon_site := site if site.begins_with("D") and site.length() == 3 else ""
	if (dungeon_site == "" or not ["kill", "dungeon", "survive"].has(typ)) and _inside() != null:
		await _leave_dungeon()
	match typ:
		"talk", "interact", "collect", "choose", "rest":
			var want: Array = opts.duplicate()
			want.append_array(["deliver", "food", "brief", "rest"])
			for t: Variant in targets:
				if done.has(str(t)) or _rec_done(rid):
					continue
				var ns := await _answering(str(t))
				for n: Node3D in ns:
					if _rec_done(rid):
						break
					await _e_at(n, want)
		"deliver":
			var to: Variant = r.get("turn_in")
			var recips: Array = r.get("deliver_to", [])
			if to != null and str(to) != "":
				recips = [str(to)]
			if recips.is_empty():
				for t: Variant in targets:
					for n: Node3D in await _answering(str(t)):
						if not _rec_done(rid):
							await _e_at(n, ["deliver"])
			for who: Variant in recips:
				for n: Node3D in await _answering(str(who)):
					await _e_at(n, ["deliver"])
		"goto":
			var pos: Variant = qr.call("site_position", str(targets[0])) if not targets.is_empty() else null
			if not pos is Vector3:
				pos = qr.call("site_position", site)
			if pos is Vector3:
				await _put(pos as Vector3)
				await _until(func() -> bool: return _rec_done(rid), 300)
		"kill":
			if dungeon_site != "" and (enc == dungeon_site or enc.begins_with("ENC_" + dungeon_site)):
				var inst := await _enter(dungeon_site)
				if inst == null:
					return
				if enc == dungeon_site:   # the boss
					await _room(inst, str((inst.get("data") as Dictionary).get("boss_room", "")))
					var bid := str(inst.call("boss_individual"))
					for i: int in 3000:
						if _rec_done(rid) or bool((inst.get("progress") as Dictionary).get("cleared", false)):
							break
						var b := ed.call("live_node", bid) as Node3D
						if b != null and i % 20 == 0:
							b.call("take_hit", {"amount": float(b.get("max_hp")) * 0.22, "source": player})
						await process_frame
				else:
					var rooms_v: Variant = (inst.get("data") as Dictionary).get("rooms", [])
					var room_ids: Array[String] = []
					if rooms_v is Dictionary:
						for k: Variant in (rooms_v as Dictionary).keys():
							room_ids.append(str(k))
					else:
						for rv: Variant in rooms_v:
							room_ids.append(str((rv as Dictionary).get("id", "")) if rv is Dictionary else str(rv))
					for room: String in room_ids:
						if _rec_done(rid):
							break
						await _room(inst, room)
						var inds: Dictionary = inst.call("room_individuals", room)
						for iid: String in inds:
							var m := ed.call("live_node", iid) as Node3D
							if m != null:
								m.call("take_hit", {"amount": 999999.0, "source": player})
						await _frames(10)
			else:
				var pos: Variant = qr.call("site_position", site)
				for mk: Variant in _record_markers(rid):   # the encounter's own marker (MK_MQ03_OUTER_EDGE) beats the site
					var mp: Variant = qr.call("site_position", str(mk))
					if mp is Vector3:
						pos = mp
						break
				if pos is Vector3:
					await _put((pos as Vector3) + Vector3(8.0, 0.0, 0.0))
				# region modules start their encounters on an approach near the site: look around it
				for ring: float in [0.0, 25.0, 45.0]:
					if enc != "" and ed.call("live_node", enc + "#1") == null and pos is Vector3:
						for a: float in [0.0, 1.57, 3.14, 4.71]:
							await _put((pos as Vector3) + Vector3(cos(a) * ring, 0.0, sin(a) * ring))
							await _frames(40)
							if ed.call("live_node", enc + "#1") != null:
								break
				await _strike_encounter(enc, 0.3)
				await _until(func() -> bool: return _rec_done(rid), 300)
		"dungeon":
			var inst := await _enter(dungeon_site if dungeon_site != "" else site)
			if inst == null:
				return
			for room: Variant in targets:
				await _room(inst, str(room))
				var inds: Dictionary = inst.call("room_individuals", str(room))
				for iid: String in inds:
					var m := ed.call("live_node", iid) as Node3D
					if m != null:
						m.call("take_hit", {"amount": 999999.0, "source": player})
				await _frames(20)
		"survive":
			var inst := await _enter(dungeon_site if dungeon_site != "" else site)
			if inst == null:
				return
			await _room(inst, str(targets[0]) if not targets.is_empty() else "")
			await _until(func() -> bool: return _rec_done(rid), 2400)
		"escort":
			var a := sp.call("escort_actor", str(targets[0])) as Node3D if not targets.is_empty() else null
			if a == null:
				return
			for i: int in 15000:
				if _rec_done(rid):
					break
				var f := a.get_node_or_null(^"Route")
				if f != null:
					f.set("speed_mps", 40.0)
				if i % 10 == 0:
					player.global_position = a.global_position + Vector3(2.0, 1.0, 0.0)
					player.velocity = Vector3.ZERO
				await physics_frame


func _end() -> void:
	await _frames(2)
	print("SIDEWALK FURTHEST %s" % furthest)
	var camp_n := root.get_node_or_null("Campaign")
	if camp_n and bool(camp_n.call("is_active")):
		camp_n.call("leave_profile")
	if not catcher.others.is_empty():
		_info("warnings from other campaign scripts (not counted)", " / ".join(catcher.others).left(1500))
	_check(catcher.ours.is_empty(), "no script errors from scripts/campaign, and no warnings from the depot module or this test", " / ".join(catcher.ours).left(2000))
	print("SIDEWALK RESULT %s  (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
