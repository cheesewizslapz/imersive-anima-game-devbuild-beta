extends SceneTree
## C2 Old Crown Ford (build-1-40, 2026-10-20). Suite job "cford", prefix CFORD, tier core.
##   python -I tests/run_suite.py --job cford
## Loads a new adventure into the real hub, mounts scripts/campaign/settlement_ford.gd with the one line hub_main should
## carry (Ford.mount(hub); until that line lands this test mounts it, then rebuilds the story-NPC spawner so the NPCs
## settle against the town's colliders as they will when the module is mounted before the spawner), then:
##   1) the town: art buildings on dry plots with door ramps, Dena's art inn on the canon floor with the greybox retired,
##      the stair well open (no floor over the stair, head room on the ramp), the bed upstairs on a floor, every SET01
##      story NPC station and quest object settled dry and outside the buildings, the graves' rest points, flora and
##      street counts (INFO);
##   2) the opening fast-forwarded with QuestRunner.complete_record (receipts; the director's own after-record work runs),
##      then MQ03 offered (the C2 main-quest offer state) and played by the REAL E path (Interaction.use_pressed and
##      DialogueRunner.choose): Elda's offer, the escaped animal (the encounter this module starts on dry ground, struck
##      with take_hit), the three deliveries, Elda, Jory and Ketta, the two joints with a checkpoint save / reload between
##      them, the kitchen supplies choice, Eris, Iven's account and Elda; class XP 6038 and copper 21600 exactly once;
##   3) the town side quests of the 8-17 band in canon order through QuestRunner.notify (talk / interact / goto / kill /
##      collect / deliver / escort; S76's pack by the real encounter), each target present in the world, each paid once;
##   4) D13 entered by E at its door, its boss struck through its phases, the first clear paid once;
##   5) the class level: 17 or more (if the quests and D13 fall short, ordinary R01 kills are added and counted);
##   6) OPEN_GRAVE_REST: 8 s heals to full; a hit stops it.
## Moves are teleports (stated speed-up); NPC walks between stations run at 40 m/s (stated speed-up); the player is
## invulnerable except in part 6. Saves, roster, inventory and profiles live in a scratch user:// folder.

const DIR := "user://cford_test"
const HUB := "res://scenes/hub/hub_main.tscn"
const Interaction := preload("res://scripts/campaign/interaction.gd")
const RouteFollower := preload("res://scripts/campaign/route_follower.gd")
const Ford := preload("res://scripts/campaign/settlement_ford.gd")
const WATCHED: Array[String] = ["scripts/campaign/", "tests/campaign/test_cford.gd"]
const OPENING: Array[String] = ["OPEN01", "OPEN02", "OPEN03", "OPEN04", "OPEN05", "OPEN06", "OPEN07", "OPEN08", "OPEN09",
	"OPEN10", "OPEN11", "OPEN12", "OPEN13", "OPEN14", "OPEN15", "OPEN16", "OPEN17"]
const OPTIONS := {"OPEN03": "letter", "OPEN06": "supplied", "OPEN13": "food"}
const SIDES: Array[String] = ["S25", "S26", "S76", "S01", "S03", "S05", "S07", "S09", "S11", "S15", "S29", "S28", "S06", "S16"]
const TOWN := Rect2(Vector2(-1420.0, 1000.0), Vector2(720.0, 580.0))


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
var camp: Node
var qr: Node
var runner: Node
var player: CharacterBody3D
var ford: Node3D
var sp: Node
var ed: Node
var uid := ""


func _initialize() -> void:
	catcher.files = WATCHED
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> bool:
	if not ok:
		fails += 1
	print("CFORD %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])
	return ok


func _info(what: String, detail: String = "") -> void:
	print("CFORD INFO  %s  %s" % [what, detail])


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


func _copper() -> int:
	var eco := root.get_node_or_null("Economy")
	return int(eco.call("copper", uid)) if eco else 0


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


func _ray_down(at: Vector3, len_m: float) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(at, at - Vector3(0, len_m, 0))
	if player:
		q.exclude = [player.get_rid()]
	return (current_scene as Node3D).get_world_3d().direct_space_state.intersect_ray(q)


func _ray_up(at: Vector3, len_m: float) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(at, at + Vector3(0, len_m, 0))
	if player:
		q.exclude = [player.get_rid()]
	return (current_scene as Node3D).get_world_3d().direct_space_state.intersect_ray(q)


func _floor_y(x: float, z: float, near_y: float) -> float:
	var hit := _ray_down(Vector3(x, near_y + 1.5, z), 8.0)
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


## The real E path: Interaction.use_pressed; lines continue with E, choices are clicked (first matching `want`).
func _press_e(want: Array = []) -> void:
	Interaction.use_pressed(player)
	var idle := 0
	for _i: int in 200:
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


## E at a story NPC of the spawner once it stands at its station (a walk between stations runs at 40 m/s).
func _talk(npc_id: String, want: Array = []) -> bool:
	var n: Node3D = sp.call("npc", npc_id) as Node3D
	if n == null:
		return _check(false, "%s exists" % npc_id)
	var f: Node = n.get("follower") as Node
	if f:
		f.set("speed_mps", 40.0)
	await _until(func() -> bool: return int(n.get("station")) >= 0 and n.is_visible_in_tree() and not (f != null and bool(f.get("active"))), 900)
	if not await _stand_at(n):
		var fo := Interaction.focus(player)
		return _check(false, "E focus on %s" % npc_id, "focus %s, npc at %s station %d" % [str(fo.name) if fo else "nothing", str(n.global_position), int(n.get("station"))])
	await _press_e(want)
	return true


func _use(n: Node3D, want: Array = []) -> bool:
	if n == null:
		return false
	if not await _stand_at(n):
		var fo := Interaction.focus(player)
		return _check(false, "E focus on %s" % str(n.name), "focus %s at %s" % [str(fo.name) if fo else "nothing", str(n.global_position)])
	await _press_e(want)
	return true


func _obj(id: String) -> Node3D:
	return sp.call("object_node", id) as Node3D


func _cur(q: String) -> String:
	return str(qr.call("current_record", q))


func _run() -> void:
	await process_frame
	camp = root.get_node_or_null("Campaign")
	qr = root.get_node_or_null("QuestRunner")
	if not _check(camp != null and qr != null, "the Campaign and QuestRunner autoloads exist"):
		return _end()
	_isolate()
	var cr: Dictionary = camp.call("create_profile", {"name": "Ford Watch", "body": "warrior_orange"})
	var ok_start: bool = await root.get_node("Loader").call("start_game", {"profile": str(cr.get("profile", "")), "uid": str(cr.get("uid", "")), "spawn": "opening_home"})
	await _until(func() -> bool: return current_scene != null and current_scene.scene_file_path == HUB and get_first_node_in_group(&"player") != null, 3000)
	await _frames(30)
	player = get_first_node_in_group(&"player") as CharacterBody3D
	uid = str(camp.call("character_uid"))
	if not _check(bool(cr.get("ok", false)) and ok_start and player != null, "a new adventure is playing in the real hub", str(cr)):
		return _end()
	var cmb: Node = player.get_node_or_null(^"combat")
	if cmb:
		cmb.set("_invuln_until", 1.0e9)
	runner = Interaction.runner(self)
	ed = root.get_node("Drops").call("encounters") as Node
	# the hub_main line (C2): Ford.mount(hub) after the homestead, before the spawner; the spawner is rebuilt here
	var t0 := Time.get_ticks_msec()
	ford = Ford.mount(current_scene)
	var mount_ms := Time.get_ticks_msec() - t0
	sp = current_scene.get_node_or_null(^"CampaignNpcs")
	if not _check(ford != null and bool(ford.get("built")) and sp != null, "the Ford module builds in the real hub and the spawner exists", "%d ms" % mount_ms):
		return _end()
	sp.call("_rebuild")
	await _until(func() -> bool: return bool(sp.call("is_settled")), 900)
	await _frames(10)
	_town()
	await _opening()
	if _check(str(qr.call("quest_status", "MQ03")) == "offered", "after the opening, MQ03 waits in the offer state (C2 main-quest offer)", str(qr.call("quest_status", "MQ03"))):
		var feed: Array = qr.call("tracker")
		var row := ""
		for f: Variant in feed:
			if str((f as Dictionary).get("id", "")) == "MQ03":
				row = str(((f as Dictionary).get("objectives", [{}]) as Array)[0])
		_check(row.contains("Offered"), "the tracker shows the MQ03 offer and who gives it", row)
	await _mq03()
	await _sides()
	await _d13()
	await _levels()
	await _grave_rest()
	_end()


# --- 1) the town ---------------------------------------------------------------------------------------------------------

func _town() -> void:
	var st: Dictionary = ford.get("stats")
	_info("build", JSON.stringify(st))
	_info("missing assets", str(ford.get("missing_assets")))
	var b: Dictionary = ford.get("buildings")
	var art := 0
	var ramps_dry := 0
	var bad_ramps: Array[String] = []
	for id: String in b.keys():
		var rec: Dictionary = b[id]
		if bool(rec.get("art", false)):
			art += 1
		if rec.has("front"):
			var f: Vector3 = rec["front"]
			if is_finite(float(ford.call("_dry", f.x, f.z, 89.0))):
				ramps_dry += 1
			else:
				bad_ramps.append(id)
		_info("building %s" % id, "%s at %s yaw %.0f" % [str(rec.get("asset", "")), str(rec.get("origin", "")), rad_to_deg(float(rec.get("yaw", 0.0)))])
	_check(art >= 11 and int(st.get("plots_failed", 0)) <= 2, "the SET01 blocks stand with the art track's buildings (13 planned)", "%d art buildings, %d plots failed" % [art, int(st.get("plots_failed", 0))])
	_check(bad_ramps.is_empty(), "every door's ramp ends on dry ground", "%d dry, wet or missing: %s" % [ramps_dry, str(bad_ramps)])
	_check(int(st.get("flora_giant", 0)) + int(st.get("flora_tall", 0)) >= 60 and int(st.get("flora_shrub", 0)) >= 300 and int(st.get("flora_mid", 0)) >= 60,
		"the town is enclosed by layered flora (giant / tall, mid, understory)", "giant %d tall %d mid %d shrub %d ground %d rock %d log %d" % [int(st.get("flora_giant", 0)),
		int(st.get("flora_tall", 0)), int(st.get("flora_mid", 0)), int(st.get("flora_shrub", 0)), int(st.get("flora_ground", 0)), int(st.get("flora_rock", 0)), int(st.get("flora_log", 0))])
	_check(int(st.get("street_m", 0)) > 600 and int(st.get("edge_stones", 0)) > 200, "the canon streets and lanes are laid with edge stones", "street %d m, boardwalk %d m, stones %d" % [int(st.get("street_m", 0)), int(st.get("boardwalk_m", 0)), int(st.get("edge_stones", 0))])
	# Dena's inn
	var inn: Dictionary = ford.get("inn")
	_check(bool(inn.get("art", false)) and bool(inn.get("greybox_hidden", false)) and int(inn.get("greybox_colliders_disabled", 0)) > 10,
		"the art inn replaces the greybox inn (greybox meshes hidden, colliders off)", str(inn.keys()))
	_check(int(inn.get("well_collider_removed", 0)) == 1 and int(inn.get("well_cut_tris", 0)) > 0, "the upper floor over the stair is opened (collider and floor triangles)",
		"collider %d, triangles %d" % [int(inn.get("well_collider_removed", 0)), int(inn.get("well_cut_tris", 0))])
	var n := inn.get("node") as Node3D
	if n:
		var xf := n.global_transform
		var fl := float(inn["floor_y"])
		var up := float(inn["upper_y"])
		var dena := _ray_down(Vector3(-1024.0, fl + 1.2, 1188.0), 3.0)
		_check(not dena.is_empty() and absf((dena["position"] as Vector3).y - fl) < 0.12, "Dena's spot stands on the inn floor at the canon finished floor",
			"hit %s, canon %.3f" % [str(dena.get("position", "none")), fl])
		var well := _ray_down(xf * Vector3(5.09, 3.72 + 1.0, 1.0), 4.0)
		var wy := (well["position"] as Vector3).y if not well.is_empty() else INF
		_check(wy < up - 0.6, "the stair well is open: a ray from above the upper floor reaches the stair", "hit y %.2f, upper floor %.2f" % [wy, up])
		var low_head := INF
		for k: int in 6:
			var t := (float(k) + 0.5) / 6.0
			var z := lerpf(2.72, -0.68, t)
			var y := lerpf(1.26, 3.72, t)
			var hit := _ray_up(xf * Vector3(5.09, y + 0.05, z), 2.2)
			if not hit.is_empty():
				low_head = minf(low_head, (hit["position"] as Vector3).y - (xf * Vector3(5.09, y, z)).y)
		_check(low_head > 2.0, "head room over the stair is at least 2 m all the way up", "lowest %.2f m" % low_head)
		var bed: Variant = qr.call("site_position", "OPEN_INN_BED")
		var bed_ok := false
		if bed is Vector3:
			for off: Vector3 in [Vector3(1.2, 0, 0), Vector3(-1.2, 0, 0), Vector3(0, 0, 1.4), Vector3(0, 0, -1.4)]:
				var h := _ray_down((bed as Vector3) + off + Vector3(0, 1.5, 0), 3.0)
				if not h.is_empty() and absf((h["position"] as Vector3).y - up) < 0.15:
					bed_ok = true
		_check(bed_ok, "the bed upstairs has floor beside it at the art upper floor", "upper %.2f (canon bed floor %.2f: the art storey is 2.46 m)" % [up, float(bed.y) if bed is Vector3 else 0.0])
	# story NPC stations and quest objects of the town
	var bad: Array[String] = []
	var moved: Array[String] = []
	var inside: Array[String] = []
	var checked := 0
	var rows: Dictionary = sp.get("object_rows")
	for id: String in rows.keys():
		var row: Dictionary = rows[id]
		var p: Array = row.get("pos", [0, 0, 0])
		if not TOWN.has_point(Vector2(float(p[0]), float(p[2]))):
			continue
		var r: Dictionary = sp.call("object_report", id)
		checked += 1
		_spot_check(id, r, bad, moved, inside)
	var nrows: Dictionary = sp.get("npc_rows")
	for id: String in nrows.keys():
		for r: Dictionary in sp.call("station_report", id):
			var h: Vector3 = r["hint"]
			if not TOWN.has_point(Vector2(h.x, h.z)):
				continue
			checked += 1
			_spot_check("%s#%d" % [id, int(r["index"])], r, bad, moved, inside)
	_check(bad.is_empty(), "every town NPC station and quest object settles on dry, walkable ground", "%d checked; bad %s" % [checked, str(bad)])
	_check(inside.is_empty(), "no town NPC or quest object stands inside a building", str(inside))
	_info("spots moved more than 3 m by the spawner", str(moved))
	var dr: Array = sp.call("station_report", "NPC323")
	_check(not dr.is_empty() and bool((dr[0] as Dictionary).get("floor", false)), "Dena stands on the inn's authored floor", str(dr[0] if not dr.is_empty() else {}))
	for oid: String in ["OBJ_S26_CUPBOARD", "MK_S26_SIGN_2"]:
		var orp: Dictionary = sp.call("object_report", oid)
		_check(bool(orp.get("floor", false)), "%s stands on the inn floor (authored)" % oid, str(orp))
	_check((ford.get("grave_rests") as Dictionary).size() == 5 and (ford.get("parcels") as Array).size() == 3 and (ford.get("choose_points") as Dictionary).size() == 2,
		"the graves' rest points, the three MQ03 deliveries and the two MQ03_04 choice points exist", "%d / %d / %d" % [(ford.get("grave_rests") as Dictionary).size(), (ford.get("parcels") as Array).size(), (ford.get("choose_points") as Dictionary).size()])


func _spot_check(id: String, r: Dictionary, bad: Array[String], moved: Array[String], inside: Array[String]) -> void:
	var pos: Vector3 = r.get("pos", Vector3.ZERO)
	if not bool(r.get("ok", false)) or bool(r.get("wet", false)):
		bad.append("%s(%s)" % [id, str(r.get("why", ""))])
	if float(r.get("moved_m", 0.0)) > 3.0:
		moved.append("%s %.1f m" % [id, float(r.get("moved_m", 0.0))])
	if not bool(r.get("floor", false)) and bool(ford.call("_in_rects", Vector2(pos.x, pos.z), -0.4)):
		inside.append(id)


# --- 2) the opening (fast-forward) and MQ03 by E -------------------------------------------------------------------------

func _opening() -> void:
	for rid: String in OPENING:
		var data := {"option": OPTIONS[rid]} if OPTIONS.has(rid) else {}
		var ok := bool(qr.call("complete_record", rid, data))
		await _frames(4)
		if not ok:
			_check(false, "fast-forward %s" % rid, str(qr.get("last_error")))
			return
	await _until(func() -> bool: return _flag("mq03_offered"), 120)
	_check(_flag("first_inn_rest") and _flag("MQ02_06_complete") and _flag("mq03_offered"), "the opening fast-forward ends at the town morning with MQ03 offered",
		"xp %d level %d" % [_xp(), int(camp.call("level_of_class"))])


func _mq03() -> void:
	var xp0 := _xp()
	var cu0 := _copper()
	# Elda's offer (the yard), accepted by E
	await _talk("NPC004", ["accept"])
	if str(qr.call("quest_status", "MQ03")) == "offered":   # 2026-10-23: a waiting reward choice is offered first
		await _talk("NPC004", ["accept"])
	if not _check(str(qr.call("quest_status", "MQ03")) == "active" and _cur("MQ03") == "MQ03_01_A", "E at Elda offers MQ03; accepting makes it active", str(qr.call("quest_status", "MQ03"))):
		return
	# MQ03_01_A: the escaped animal at the outer edge (started by the Ford module on dry ground, not in the ford)
	var edge: Variant = qr.call("site_position", "MK_MQ03_OUTER_EDGE")
	if not _check(edge is Vector3, "the outer-edge marker has a position"):
		return
	await _put((edge as Vector3) + Vector3(8.0, 0.0, 0.0))
	await _until(func() -> bool: return ed.call("live_node", "ENC_MQ03_01_OUTER_EDGE#1") != null, 600)
	var beast := ed.call("live_node", "ENC_MQ03_01_OUTER_EDGE#1") as Node3D
	var spot: Variant = (ford.get("encounter_spots") as Dictionary).get("ENC_MQ03_01_OUTER_EDGE")
	var p01: Variant = qr.call("site_position", "P01")
	if not _check(beast != null and spot is Vector3, "the escaped animal appears at the outer edge when MQ03_01_A is active", str(spot)):
		return
	var bp := beast.global_position
	_check(is_finite(float(ford.call("_dry", bp.x, bp.z, 89.0))) and p01 is Vector3 and RouteFollower._flat(bp, p01 as Vector3) > 30.0,
		"it stands on dry ground away from the ford water at canon P01", "at %s, %.0f m from P01" % [str(bp), RouteFollower._flat(bp, p01 as Vector3) if p01 is Vector3 else -1.0])
	beast.call("take_hit", {"amount": 99999.0, "source": player})
	await _until(func() -> bool: return _flag("MQ03_01_A_done"), 600)
	_check(_flag("MQ03_01_A_done") and _cur("MQ03") == "MQ03_01_B", "striking it resolves MQ03_01_A (it retreats; canon retreat resolves the objective)", str(ed.call("outcome", "ENC_MQ03_01_OUTER_EDGE#1")))
	# MQ03_01_B: the three deliveries by E
	await _frames(40)
	var parcels: Array = ford.get("parcels")
	for i: int in parcels.size():
		var pn := parcels[i] as Node3D
		await _until(func() -> bool: return pn.is_visible_in_tree(), 120)
		await _use(pn)
	_check(_flag("MQ03_01_B_done") and _cur("MQ03") == "MQ03_01_C", "E at the three parcels returns the deliveries (MQ03_01_B)", "%s %s" % [_cur("MQ03"), str((qr.call("entry", "MQ03") as Dictionary))])
	_check(not bool(ford.call("deliver_parcel", 0)), "a parcel never counts twice")
	# MQ03_01_C: Elda at the gathering green; MQ03_02 Jory and Ketta
	await _talk("NPC004", ["continue"])
	_check(_flag("MQ03_01_complete"), "E at Elda on the green completes MQ03_01", _cur("MQ03"))
	await _talk("NPC002", ["continue"])
	await _talk("NPC003", ["continue"])
	_check(_flag("MQ03_02_complete"), "E at Jory and Ketta completes MQ03_02", _cur("MQ03"))
	# MQ03_03: joint A, a checkpoint, joint B, reload, joint A again (no count), joint B (no second XP)
	await _use(_obj("OBJ_MQ03_SHELTER_JOINT_A"))
	var e3: Dictionary = qr.call("entry", "MQ03")
	_check(_cur("MQ03") == "MQ03_03" and int(e3.get("count", 0)) == 1, "E at Jory's joint: MQ03_03 1 / 2", str(e3))
	var saved_ok := bool(camp.call("critical_save", "cford MQ03_03"))
	var file: Dictionary = root.get_node("SaveManager").call("read_save", "checkpoint")
	var saved_state: Dictionary = ((file.get("data", {}) as Dictionary).get("quests", {}) as Dictionary).get("campaign", {})
	var xp_mid := _xp()
	await _use(_obj("OBJ_MQ03_SHELTER_JOINT_B"))
	var paid := _xp() - xp_mid
	_check(saved_ok and _flag("MQ03_03_complete") and paid == 1035, "E at Ketta's joint completes MQ03_03 (+1035)", "+%d" % paid)
	var loaded := bool(camp.call("load_state", saved_state))
	await _frames(10)
	e3 = qr.call("entry", "MQ03")
	_check(loaded and _cur("MQ03") == "MQ03_03" and int(e3.get("count", 0)) == 1 and not _flag("MQ03_03_complete"), "reloading the MQ03_03 checkpoint returns to 1 / 2", str(e3))
	await _use(_obj("OBJ_MQ03_SHELTER_JOINT_A"))
	_check(int((qr.call("entry", "MQ03") as Dictionary).get("count", 0)) == 1, "the same joint does not count twice after the reload")
	var xp_re := _xp()
	await _use(_obj("OBJ_MQ03_SHELTER_JOINT_B"))
	_check(_flag("MQ03_03_complete") and _xp() == xp_re, "finishing MQ03_03 again after the reload pays no XP twice", "+%d" % (_xp() - xp_re))
	# MQ03_04: the public supplies at the kitchen (Elda moved there)
	var cp: Dictionary = ford.get("choose_points")
	await _use(cp.get("SET01_BLOCK05") as Node3D, ["public_supplies"])
	_check(_flag("MQ03_04_complete") and _flag("gathering_prepared"), "E at the kitchen supplies and choosing public supplies completes MQ03_04",
		str(((camp.get("state") as Dictionary).get("choices", {}) as Dictionary).get("MQ03_04", "")))
	# MQ03_05 Eris, MQ03_06 Iven's account and Elda
	await _talk("NPC203", ["continue"])
	_check(_flag("MQ03_05_complete"), "E at Eris completes MQ03_05", _cur("MQ03"))
	await _use(_obj("OBJ_MQ03_IVEN_ACCOUNT"))
	_check(_flag("MQ03_06_A_done"), "E at Iven's account (MQ03_06_A)", _cur("MQ03"))
	await _talk("NPC004", ["continue"])
	var done := str(qr.call("quest_status", "MQ03")) == "complete"
	var dxp := _xp() - xp0
	var dcu := _copper() - cu0
	var eq: Dictionary = qr.call("pending_equipment")
	_check(done and dxp == 6038 and dcu == 21600, "MQ03 completes by the real E path and pays the canon budget once (6038 XP, 21600 copper)", "xp +%d copper +%d" % [dxp, dcu])
	_check(not eq.is_empty(), "MQ03_06 leaves the C, level-10 equipment choice", str(eq).left(200))
	_info("after MQ03", "xp %d level %d" % [_xp(), int(camp.call("level_of_class"))])


# --- 3) the town side quests through QuestRunner.notify ------------------------------------------------------------------

func _present(t: String) -> bool:
	if sp.call("npc", t) != null or sp.call("object_node", t) != null:
		return true
	return (ford.get("choose_points") as Dictionary).has(t)


func _sides() -> void:
	var recs: Dictionary = qr.get("records")
	var quests: Dictionary = qr.get("quests")
	var missing: Array[String] = []
	var finished: Array[String] = []
	var stuck: Array[String] = []
	for q: String in SIDES:
		var st := str(qr.call("quest_status", q))
		# a giver met during MQ03 may already have offered it (status "offered"): accept takes all three
		if st == "available" or st == "abandoned" or st == "offered":
			qr.call("accept", q)
		if str(qr.call("quest_status", q)) != "active":
			stuck.append("%s %s" % [q, str(qr.call("quest_status", q))])
			continue
		var giver := str((quests[q] as Dictionary).get("giver", ""))
		if not _present(giver):
			missing.append("%s giver %s" % [q, giver])
		var cu0 := _copper()
		for _guard: int in 12:
			var rid := _cur(q)
			if rid == "":
				break
			var r: Dictionary = recs[rid]
			var ob: Dictionary = r["objective"]
			var typ := str(ob.get("type", ""))
			var targets: Array = ob.get("targets", [])
			var need := maxi(int(ob.get("count", 1)), 1)
			for t: Variant in targets:
				var ts := str(t)
				if typ != "kill" and typ != "goto" and not ts.begins_with("CR") and not _present(ts):
					missing.append("%s %s" % [rid, ts])
			match typ:
				"kill":
					if str(r.get("encounter_ref", "")) == "ENC_S76_PASTURE_PACK":
						await _s76_pack()
					else:
						for i: int in need:
							qr.call("notify", "kill", {"creature": str(targets[0]), "actor_id": "cford-%s-%d" % [rid, i]})
				"goto":
					qr.call("notify", "goto", {"site": str(ob.get("site_id", "")), "marker": str(targets[0]) if not targets.is_empty() else ""})
				"deliver":
					qr.call("notify", "deliver", {"item": targets, "npc": str(r.get("turn_in", "")), "role": str(r.get("turn_in", "")), "count": need})
				"escort":
					qr.call("notify", "escort", {"target": str(targets[0]), "site": str(ob.get("site_id", ""))})
				"choose":
					qr.call("notify", "choose", {"option": str((ob.get("options", [""]) as Array)[0]), "target": str(targets[0]) if not targets.is_empty() else ""})
				_:
					if targets.size() > 1:
						for t2: Variant in targets:
							qr.call("notify", typ, {"target": str(t2), "npc": str(t2)})
					else:
						for _k: int in need:
							qr.call("notify", typ, {"target": str(targets[0]) if not targets.is_empty() else "", "npc": str(targets[0]) if not targets.is_empty() else "", "count": 1})
			await _frames(2)
			if _cur(q) == rid:
				stuck.append("%s (%s %s) did not move" % [rid, typ, str(targets)])
				break
		if str(qr.call("quest_status", q)) == "complete":
			finished.append("%s+%dcu" % [q, _copper() - cu0])
			# a repeat completion pays nothing
			var last: Array = (quests[q] as Dictionary)["records"]
			if bool(qr.call("complete_record", str(last[last.size() - 1]))):
				stuck.append("%s paid twice" % q)
	_check(stuck.is_empty() and finished.size() == SIDES.size(), "the 14 town side quests of the 8-17 band complete in canon order through QuestRunner.notify, each once",
		"done %s; stuck %s" % [str(finished), str(stuck)])
	_check(missing.is_empty(), "every giver, NPC and quest object those quests name is in the world", str(missing))
	_info("after the sides", "xp %d level %d" % [_xp(), int(camp.call("level_of_class"))])


## S76_2: the pasture pack, started by the Ford module at the den marker, struck dead (three CR001).
func _s76_pack() -> void:
	var den: Variant = qr.call("site_position", "MK_S76_DEN")
	if not (den is Vector3):
		_check(false, "the S76 den marker has a position")
		return
	await _put((den as Vector3) + Vector3(10.0, 0.0, 0.0))
	await _until(func() -> bool: return ed.call("live_node", "ENC_S76_PASTURE_PACK#1") != null, 600)
	var n := 0
	for i: int in 3:
		var m := ed.call("live_node", "ENC_S76_PASTURE_PACK#%d" % (i + 1)) as Node3D
		if m:
			m.call("take_hit", {"amount": 99999.0, "source": player})
			n += 1
	await _until(func() -> bool: return _flag("S76_2_done"), 300)
	_check(n == 3 and _flag("S76_2_done"), "S76's pasture pack comes at the den on dry ground and three kills resolve S76_2", "%d struck, spot %s" % [n, str((ford.get("encounter_spots") as Dictionary).get("ENC_S76_PASTURE_PACK"))])


# --- 4) D13 --------------------------------------------------------------------------------------------------------------

func _d13() -> void:
	var hub := current_scene.find_child("CampaignDungeons", false, false) as Node3D
	if not _check(hub != null, "the dungeon doors are mounted"):
		return
	await _frames(40)
	var door := (hub.get("portals") as Dictionary).get("D13") as Node3D
	var use: Node3D = null
	if door:
		for ch: Node in door.get_children():
			if ch.has_method("ids") and (ch.call("ids") as Array).has("DUNGEON_D13"):
				use = ch as Node3D
	if not _check(use != null and await _stand_at(use), "E focus on the D13 door at the canon entrance", str(door.global_position) if door else "no door"):
		return
	Interaction.use_pressed(player)
	var inside := await _until(func() -> bool:
		var cur: Variant = hub.get("current")
		return is_instance_valid(cur) and cur is Node3D and bool((cur as Node3D).get("active")), 900)
	if not _check(inside, "E at the D13 door enters Rootshelter Grotto"):
		return
	var inst := hub.get("current") as Node3D
	var xp0 := _xp()
	var boss_id := str(inst.call("boss_individual"))
	var boss_room := str((inst.get("data") as Dictionary).get("boss_room", ""))
	var centre: Vector3 = inst.call("room_origin", boss_room)
	await _put(inst.to_global(centre + Vector3(0.0, 1.5, 0.0)))
	var seen := await _until(func() -> bool: return ed.call("live_node", boss_id) != null, 900)
	_info("D13 boss", "%s in %s, seen %s" % [boss_id, boss_room, seen])
	var hits := 0
	for _i: int in 3000:
		if bool((inst.get("progress") as Dictionary).get("cleared", false)):
			break
		var b := ed.call("live_node", boss_id) as Node3D
		if b != null and _i % 20 == 0:
			b.call("take_hit", {"amount": float(b.get("max_hp")) * 0.22, "source": player})
			hits += 1
		await process_frame
	var cleared := bool((inst.get("progress") as Dictionary).get("cleared", false))
	var key := str(camp.call("receipt_key", "dungeon_clear:D13"))
	var gained := _xp() - xp0
	_check(cleared and bool(camp.call("has_receipt", key)) and gained > 0, "the D13 boss falls through its phases and the first clear is paid",
		"%d hits, outcome %s, +%d XP" % [hits, str((inst.get("progress") as Dictionary).get("boss_outcome", "")), gained])
	var eco := root.get_node_or_null("Economy")
	var wl_axe := int(eco.call("count_item", "EQ_WL_BATTLE_AXE", str(camp.call("character_uid")))) if eco else 0
	var wl_blades := int(eco.call("count_item", "EQ_WL_CHAIN_BLADES", str(camp.call("character_uid")))) if eco else 0
	_check(wl_axe == 1 and wl_blades == 0 and _flag("woodland_set_d13_first_clear"),
		"Tyler's woodland set: the D13 boss's first clear drops the battle-axe for a Warrior (and sets the first-clear flag)", "axe %d, blades %d" % [wl_axe, wl_blades])
	var xp1 := _xp()
	var again: Dictionary = inst.call("mark_cleared", "killed")
	_check(again.is_empty() and _xp() == xp1, "a second clear pays nothing")
	inst.call("leave_to_surface")
	await _until(func() -> bool: return hub.get("current") == null, 600)
	_info("after D13", "xp %d level %d" % [_xp(), int(camp.call("level_of_class"))])


# --- 5) class level 17 ---------------------------------------------------------------------------------------------------

func _levels() -> void:
	var quest_xp := _xp()
	var kills := 0
	var at := Vector3(-1180.0, 0.0, 1150.0)
	at.y = RouteFollower.terrain_y(current_scene, at.x, at.z)
	while int(camp.call("level_of_class")) < 17 and kills < 60:
		var id := "CFORD_R01#%d" % kills
		var m := ed.call("spawn_individual", id, "CR001", at + Vector3(float(kills % 5) * 2.0, 0.0, 3.0), 15, {}) as Node3D
		kills += 1
		if m == null:
			break
		m.call("take_hit", {"amount": 99999.0, "source": player})
		await _frames(3)
	var lvl := int(camp.call("level_of_class"))
	_check(lvl >= 17, "the class level reaches 17 with the canon XP sums (MQ01-03, the 14 sides, D13) plus ordinary R01 kills",
		"level %d, %d XP from quests and D13, %d ordinary level-15 kills added (+%d XP)" % [lvl, quest_xp, kills, _xp() - quest_xp])


# --- 6) OPEN_GRAVE_REST --------------------------------------------------------------------------------------------------

func _grave_rest() -> void:
	var rests: Dictionary = ford.get("grave_rests")
	var it := rests.get("GRAVE_R01") as Node3D
	var cmb: Node = player.get_node_or_null(^"combat")
	if not _check(it != null and cmb != null, "GRAVE_R01 has a rest point"):
		return
	cmb.set("_invuln_until", -1.0)
	await _put(it.global_position + Vector3(1.0, 0.0, 0.0))
	await _frames(30)
	cmb.set("hp", float(cmb.get("max_hp")) * 0.3)
	cmb.set("_last_combat", float(cmb.get("_clock")) - 10.0)
	await _stand_at(it)
	var done0 := int(ford.get("rests_completed"))
	Interaction.use_pressed(player)
	var started := bool(ford.call("is_resting"))
	await _until(func() -> bool: return not bool(ford.call("is_resting")), 700)
	var full := float(cmb.get("hp")) >= float(cmb.get("max_hp")) - 0.5
	_check(started and full and int(ford.get("rests_completed")) == done0 + 1, "OPEN_GRAVE_REST: E at the grave, 8 s of rest complete and heal to full",
		"started %s, completed %d, hp %.0f / %.0f" % [started, int(ford.get("rests_completed")) - done0, float(cmb.get("hp")), float(cmb.get("max_hp"))])
	cmb.set("hp", float(cmb.get("max_hp")) * 0.3)
	cmb.set("_last_combat", float(cmb.get("_clock")) - 10.0)
	Interaction.use_pressed(player)
	await _frames(60)
	var before := float(cmb.get("hp"))
	cmb.call("take_hit", {"amount": 1.0, "source": player})
	await _frames(5)
	_check(not bool(ford.call("is_resting")) and float(cmb.get("hp")) < float(cmb.get("max_hp")) * 0.5, "a hit stops the rest (no heal)", "hp %.0f -> %.0f" % [before, float(cmb.get("hp"))])
	cmb.set("_invuln_until", 1.0e9)


func _end() -> void:
	await _frames(2)
	var camp_n := root.get_node_or_null("Campaign")
	if camp_n and bool(camp_n.call("is_active")):
		camp_n.call("leave_profile")
	_check(catcher.ours.is_empty(), "no script errors or warnings from scripts/campaign or this test", " / ".join(catcher.ours).left(2000))
	print("CFORD RESULT %s  (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
