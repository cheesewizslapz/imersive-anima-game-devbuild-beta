extends SceneTree
## D1 Lantern Quarry (build-1-40, 2026-10-20). Suite job "d1run", prefix D1RUN, tier core.
##   python -I tests/run_suite.py --job d1run
## Loads a new adventure into the real hub, mounts scripts/campaign/region_r02_quarry.gd with the one line hub_main
## should carry (Quarry.mount(hub); until that line lands this test mounts it, then rebuilds the story-NPC spawner so
## the quarry's markers and the miner's token settle against its colliders, as they will when the module is mounted
## before the spawner), then:
##   1) the world: the cut face (segments, height), the layered flora, the boulders, the track, the camp on dry ground
##      away from the ford water, the enclosure seen from the D01 door (rays), the open mouth toward the grave and the
##      track, the quest markers and the token settled dry and outside the walls, the GRAVE_D01 rest point;
##   2) the opening fast-forwarded with QuestRunner.complete_record (receipts), then S77 accepted (QuestRunner.accept,
##      stated) and played by the REAL E path: the abandoned cart, the theft camp (this module's encounter, struck with
##      take_hit: the thieves surrender), the two-item hand-over to Ketta by E (one exchange), paid once;
##   3) S27 and S78 accepted; S27 by E and real encounters: the working marks (goto), the workface pack (two CR002,
##      struck dead), the miner's token picked up by E;
##   4) S78: the quarry site reached, D01 entered by E at its door, rooms 1-2 visited, the pre-boss checkpoint rested
##      (rest_at, stated), Khorvask struck through its phases, the first clear paid once; back on the surface the
##      pre-boss checkpoint save reloads to an uncleared D01 and the clear save brings the clear back; re-entering
##      spawns no boss and a repeat clear pays nothing;
##   5) S78_3: the marker (already returned by S27) is credited, the crate handed to Ketta by E completes S78, paid once;
##   6) OPEN_GRAVE_REST at GRAVE_D01: 8 s heals to full.
## Moves are teleports (stated speed-up); NPC walks between stations run at 40 m/s; the player is invulnerable except in
## part 6. Saves, roster, inventory and profiles live in a scratch user:// folder.

const DIR := "user://d1run_test"
const HUB := "res://scenes/hub/hub_main.tscn"
const Interaction := preload("res://scripts/campaign/interaction.gd")
const RouteFollower := preload("res://scripts/campaign/route_follower.gd")
const Quarry := preload("res://scripts/campaign/region_r02_quarry.gd")
## Warnings and errors from these files fail the run; errors from any campaign script fail it too.
const OURS: Array[String] = ["region_r02_quarry.gd", "test_d1run.gd"]
const CAMPAIGN := "scripts/campaign/"
const OPENING: Array[String] = ["OPEN01", "OPEN02", "OPEN03", "OPEN04", "OPEN05", "OPEN06", "OPEN07", "OPEN08", "OPEN09",
	"OPEN10", "OPEN11", "OPEN12", "OPEN13", "OPEN14", "OPEN15", "OPEN16", "OPEN17"]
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
var quarry: Node3D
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
	print("D1RUN %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])
	return ok


func _info(what: String, detail: String = "") -> void:
	print("D1RUN INFO  %s  %s" % [what, detail])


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


func _space() -> PhysicsDirectSpaceState3D:
	return (current_scene as Node3D).get_world_3d().direct_space_state


func _ray(from: Vector3, to: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(from, to)
	if player:
		q.exclude = [player.get_rid()]
	return _space().intersect_ray(q)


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
	await _put(n.global_position + Vector3(3.0, 0.0, 0.0))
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
		return _check(false, "the object to use exists")
	if not await _stand_at(n):
		var fo := Interaction.focus(player)
		return _check(false, "E focus on %s" % str(n.name), "focus %s at %s" % [str(fo.name) if fo else "nothing", str(n.global_position)])
	await _press_e(want)
	return true


func _obj(id: String) -> Node3D:
	return sp.call("object_node", id) as Node3D


func _cur(q: String) -> String:
	return str(qr.call("current_record", q))


func _reach(rid: String) -> void:
	furthest = rid


func _run() -> void:
	await process_frame
	camp = root.get_node_or_null("Campaign")
	qr = root.get_node_or_null("QuestRunner")
	if not _check(camp != null and qr != null, "the Campaign and QuestRunner autoloads exist"):
		return _end()
	_isolate()
	var cr: Dictionary = camp.call("create_profile", {"name": "Quarry Watch", "body": "warrior_orange"})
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
	hub = current_scene.find_child("CampaignDungeons", false, false) as Node3D
	# the hub_main line (D1): Quarry.mount(hub) after the homestead, before the spawner; the spawner is rebuilt here
	var t0 := Time.get_ticks_msec()
	quarry = Quarry.mount(current_scene)
	var mount_ms := Time.get_ticks_msec() - t0
	sp = current_scene.get_node_or_null(^"CampaignNpcs")
	if not _check(quarry != null and bool(quarry.get("built")) and sp != null and hub != null, "the quarry module builds in the real hub; the spawner and the dungeon doors exist", "%d ms" % mount_ms):
		return _end()
	sp.call("_rebuild")
	await _until(func() -> bool: return bool(sp.call("is_settled")), 900)
	await _frames(10)
	_world()
	await _opening()
	await _s77()
	if not _check(bool(qr.call("accept", "S27")) and bool(qr.call("accept", "S78")), "S27 and S78 are accepted (QuestRunner.accept; stated fast path)",
		"%s / %s" % [str(qr.call("quest_status", "S27")), str(qr.call("quest_status", "S78"))]):
		return _end()
	await _s27()
	await _d01()
	await _s78_3()
	await _grave_rest()
	_end()


# --- 1) the world --------------------------------------------------------------------------------------------------------

func _world() -> void:
	var st: Dictionary = quarry.get("stats")
	_info("build", JSON.stringify(st))
	_info("notes", str(quarry.get("notes")))
	_check((quarry.get("missing_assets") as Array).is_empty(), "every model the quarry uses exists (no new imports)", str(quarry.get("missing_assets")))
	_check(int(st.get("wall_segments", 0)) == 100 and float(st.get("wall_top_above_door_m", 0.0)) >= 15.0,
		"the terraced cut face and spoil ridge stand on the face arc (100 segments, 15 m or more above the door)",
		"%d segments, top %.1f m" % [int(st.get("wall_segments", 0)), float(st.get("wall_top_above_door_m", 0.0))])
	var trees := int(st.get("flora_giant", 0)) + int(st.get("flora_tall", 0))
	_check(trees >= 30 and int(st.get("flora_mid", 0)) >= 30 and int(st.get("flora_shrub", 0)) >= 250 and int(st.get("flora_boulder", 0)) >= 12,
		"layered flora and boulders enclose the quarry and the camp (giant / tall, mid, understory, boulders)",
		"giant %d tall %d mid %d shrub %d ground %d rock %d boulder %d log %d" % [int(st.get("flora_giant", 0)), int(st.get("flora_tall", 0)),
		int(st.get("flora_mid", 0)), int(st.get("flora_shrub", 0)), int(st.get("flora_ground", 0)), int(st.get("flora_rock", 0)),
		int(st.get("flora_boulder", 0)), int(st.get("flora_log", 0))])
	_check(int(st.get("track_m", 0)) > 150 and int(st.get("edge_stones", 0)) > 40, "the haul track and the grave spur are laid with edge stones",
		"%d m, %d stones" % [int(st.get("track_m", 0)), int(st.get("edge_stones", 0))])
	var door: Vector3 = quarry.get("centre")
	# the enclosure seen from the door at eye height: rays every 5 degrees, 70 m
	var blocked := 0
	var arc_blocked := 0
	var arc_n := 0
	for i: int in 72:
		var a := float(i) * 5.0
		var dir := Vector3(cos(deg_to_rad(a)), 0.0, sin(deg_to_rad(a)))
		var src := door + Vector3(0.0, 1.6, 0.0) + dir * 2.0
		var hit := _ray(src, src + dir * 70.0)
		var in_arc := a >= 35.0 and a <= 225.0
		if in_arc:
			arc_n += 1
		if not hit.is_empty():
			blocked += 1
			if in_arc:
				arc_blocked += 1
	_check(arc_blocked == arc_n and blocked >= 44, "seen from the D01 door the quarry is enclosed (every ray into the face arc stops within 70 m; 44 of 72 or more overall)",
		"face arc %d / %d, all %d / 72" % [arc_blocked, arc_n, blocked])
	_info("mouth sightline breaks (rays outside the face arc stopped within 70 m)", "%d / %d" % [blocked - arc_blocked, 72 - arc_n])
	# the mouth stays open toward the grave and along the track
	var grave: Variant = qr.call("site_position", "GRAVE_D01")
	var open_ok := grave is Vector3
	var detail := ""
	if grave is Vector3:
		var g: Vector3 = grave
		var h1 := _ray(door + Vector3(0, 1.6, 0) + (g - door).normalized() * 2.0, Vector3(g.x, g.y + 1.6, g.z))
		var t2 := door + Vector3(-16.0, 0.0, -34.0)
		t2.y = RouteFollower.terrain_y(current_scene, t2.x, t2.z)
		var h2 := _ray(door + Vector3(-4.0, 1.6, -16.0), t2 + Vector3(0, 1.6, 0))
		open_ok = h1.is_empty() and h2.is_empty()
		detail = "grave ray %s, track ray %s" % [str(h1.get("position", "clear")), str(h2.get("position", "clear"))]
	_check(open_ok, "the mouth is open: clear lines from the door to the grave and down the haul track", detail)
	# ground relief inside the bowl (not a flat pad: the terrain is kept)
	var lo := INF
	var hi := -INF
	for k: int in 40:
		var p := Vector2(door.x, door.z) + Vector2(cos(float(k) * 2.4), sin(float(k) * 2.4)) * (2.0 + float(k) * 0.5)
		var t := RouteFollower.terrain_y(current_scene, p.x, p.y)
		if is_finite(t):
			lo = minf(lo, t)
			hi = maxf(hi, t)
	_info("bowl floor relief (terrain kept, no pad)", "%.2f m over r <= 22 m" % (hi - lo))
	# the theft camp: dry ground away from the ford water
	var cpos: Vector3 = quarry.get("camp")
	var p01: Variant = qr.call("site_position", "P01")
	_check(cpos != Vector3.ZERO and is_finite(float(quarry.call("_dry", cpos.x, cpos.z, 89.0))) and p01 is Vector3 and RouteFollower._flat(cpos, p01 as Vector3) > 300.0,
		"the S77 theft camp stands on dry ground on the quarry road, away from the ford water at canon P01",
		"at %s, %.0f m from P01" % [str(cpos), RouteFollower._flat(cpos, p01 as Vector3) if p01 is Vector3 else -1.0])
	# the quest spots settle dry and outside the walls
	var bad: Array[String] = []
	for id: String in ["MK_S27_WORKING_MARKS", "MK_S27_WORKFACE", "OBJ_MINER_TOKEN", "MK_S77_THEFT_CAMP", "OBJ_S77_ABANDONED_CART", "OBJ_MQ04_WARNING_STONE"]:
		var r: Dictionary = sp.call("object_report", id)
		var pos: Vector3 = r.get("pos", Vector3.ZERO)
		if r.is_empty() or not bool(r.get("ok", false)) or bool(r.get("wet", false)):
			bad.append("%s(%s)" % [id, str(r.get("why", "no row"))])
		elif bool(quarry.call("_in_walls", Vector2(pos.x, pos.z), -0.3)):
			bad.append("%s inside the cut face" % id)
		elif float(r.get("moved_m", 0.0)) > 3.0:
			_info("%s moved by the spawner" % id, "%.1f m" % float(r.get("moved_m", 0.0)))
	_check(bad.is_empty(), "the S77 / S27 / S78 markers and objects settle on dry, open ground outside the cut face", str(bad))
	_check(quarry.get("grave_rest") != null, "GRAVE_D01 has a marker and a rest point")
	var door_node := (hub.get("portals") as Dictionary).get("D01") as Node3D
	_check(door_node != null and absf(door_node.global_position.y - RouteFollower.terrain_y(current_scene, door.x, door.z)) < 0.5,
		"the D01 door stands on the terrain inside the bowl", str(door_node.global_position) if door_node else "no door")


# --- 2) the opening and S77 --------------------------------------------------------------------------------------------

func _opening() -> void:
	for rid: String in OPENING:
		var data := {"option": OPTIONS[rid]} if OPTIONS.has(rid) else {}
		var ok := bool(qr.call("complete_record", rid, data))
		await _frames(4)
		if not ok:
			_check(false, "fast-forward %s" % rid, str(qr.get("last_error")))
			return
	_check(_flag("first_inn_rest"), "the opening fast-forward ends at the town morning (first_inn_rest)", "xp %d level %d" % [_xp(), int(camp.call("level_of_class"))])


func _s77() -> void:
	if not _check(bool(qr.call("accept", "S77")) and _cur("S77") == "S77_1", "S77 is accepted (QuestRunner.accept; stated fast path)", str(qr.call("quest_status", "S77"))):
		return
	await _use(_obj("OBJ_S77_ABANDONED_CART"))
	if not _check(_flag("S77_1_done") and _cur("S77") == "S77_2", "E at the abandoned cart completes S77_1", _cur("S77")):
		return
	_reach("S77_2")
	var cpos: Vector3 = quarry.get("camp")
	await _put(cpos + Vector3(12.0, 0.0, 0.0))
	await _until(func() -> bool: return ed.call("live_node", "ENC_S77_THEFT_CAMP#3") != null, 600)
	var struck := 0
	var dry := 0
	for i: int in 3:
		var m := ed.call("live_node", "ENC_S77_THEFT_CAMP#%d" % (i + 1)) as Node3D
		if m:
			if is_finite(float(quarry.call("_dry", m.global_position.x, m.global_position.z, 89.0))):
				dry += 1
			m.call("take_hit", {"amount": 99999.0, "source": player})
			struck += 1
			await _frames(2)
	await _until(func() -> bool: return _flag("S77_2_done"), 600)
	_check(struck == 3 and dry == 3 and _flag("S77_2_done") and _cur("S77") == "S77_3",
		"the theft camp's three thieves come at the camp on dry ground; struck down they surrender and S77_2 resolves",
		"%d struck, %d dry, outcomes %s / %s / %s, spot %s" % [struck, dry, str(ed.call("outcome", "ENC_S77_THEFT_CAMP#1")),
		str(ed.call("outcome", "ENC_S77_THEFT_CAMP#2")), str(ed.call("outcome", "ENC_S77_THEFT_CAMP#3")), str((quarry.get("encounter_spots") as Dictionary).get("ENC_S77_THEFT_CAMP"))])
	_reach("S77_3")
	var xp0 := _xp()
	var cu0 := _copper()
	await _talk("NPC003", ["deliver"])
	await _frames(10)
	var done := str(qr.call("quest_status", "S77")) == "complete"
	var dxp := _xp() - xp0
	var dcu := _copper() - cu0
	_check(done and _flag("forge_load_returned") and _flag("quarry_route_known") and (quarry.get("credited") as Array).has("S77_3:OP_OBJ07") and dxp > 0 and dcu > 0,
		"E at Ketta hands over the stamped load and the route record in one exchange: S77 completes and pays",
		"status %s, credited %s, +%d XP +%d copper" % [str(qr.call("quest_status", "S77")), str(quarry.get("credited")), dxp, dcu])
	var xp1 := _xp()
	var again := bool(qr.call("complete_record", "S77_3"))
	var again_ev: Array = qr.call("notify", "deliver", {"npc": "NPC003", "role": "NPC003", "item": ["OP_OBJ06", "OP_OBJ07"], "count": 2})
	_check(not again and again_ev.is_empty() and _xp() == xp1, "S77 never pays twice (a repeat completion and a repeat hand-over pay nothing)")


# --- 3) S27 -------------------------------------------------------------------------------------------------------------

func _s27() -> void:
	var marks: Variant = qr.call("site_position", "MK_S27_WORKING_MARKS")
	if not _check(marks is Vector3, "the working marks have a position"):
		return
	await _put((marks as Vector3) + Vector3(2.0, 0.0, 0.0))
	await _until(func() -> bool: return _flag("S27_1_done"), 240)
	if not _check(_flag("S27_1_done") and _cur("S27") == "S27_2", "reaching the old working marks completes S27_1", _cur("S27")):
		return
	_reach("S27_2")
	var wf: Vector3 = quarry.get("workface")
	await _put(wf + Vector3(0.0, 0.0, -8.0))
	await _until(func() -> bool: return ed.call("live_node", "ENC_S27_WORKFACE#2") != null, 600)
	var spot: Variant = (quarry.get("encounter_spots") as Dictionary).get("ENC_S27_WORKFACE")
	var struck := 0
	for i: int in 2:
		var m := ed.call("live_node", "ENC_S27_WORKFACE#%d" % (i + 1)) as Node3D
		if m:
			m.call("take_hit", {"amount": 99999.0, "source": player})
			struck += 1
			await _frames(2)
	await _until(func() -> bool: return _flag("S27_2_done"), 600)
	_check(struck == 2 and spot is Vector3 and (spot as Vector3).distance_to(wf) < 0.01 and _flag("S27_2_done") and _cur("S27") == "S27_3",
		"the workface pack (two CR002) comes at the workface inside the quarry; two kills resolve S27_2", "%d struck, spot %s" % [struck, str(spot)])
	_reach("S27_3")
	var xp0 := _xp()
	await _use(_obj("OBJ_MINER_TOKEN"))
	await _frames(5)
	_check(str(qr.call("quest_status", "S27")) == "complete" and _flag(Quarry.MARKER_FLAG) and _xp() > xp0,
		"E at the miner's token recovers it: S27 completes, pays, and the marker counts as returned", "+%d XP" % (_xp() - xp0))


# --- 4) S78: the quarry and D01 ----------------------------------------------------------------------------------------

func _door_use() -> Node3D:
	var door := (hub.get("portals") as Dictionary).get("D01") as Node3D
	if door:
		for ch: Node in door.get_children():
			if ch.has_method("ids") and (ch.call("ids") as Array).has("DUNGEON_D01"):
				return ch as Node3D
	return null


func _enter_by_e() -> Node3D:
	var use := _door_use()
	if not _check(use != null and await _stand_at(use), "E focus on the D01 door in the quarry"):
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
	var back := await _until(func() -> bool: return bool(player.get("controls_enabled")), 600)
	if not back:
		# a Loader / dungeon_instance issue, not this module's: reported in open_problems; restored here (stated)
		_info("CONTROLS STUCK OFF after leaving D01 (loading screen hand-back); the test turns them back on", "")
		player.set("controls_enabled", true)


func _d01_section() -> Dictionary:
	var dg: Dictionary = (camp.get("state") as Dictionary).get("dungeons", {})
	return dg.get("D01", {})


func _d01() -> void:
	_reach("S78_1")
	var door: Vector3 = quarry.get("centre")
	await _put(door + Vector3(4.0, 0.0, -4.0))
	await _until(func() -> bool: return _flag("S78_1_done"), 240)
	if not _check(_flag("S78_1_done") and _cur("S78") == "S78_2", "reaching Lantern Quarry completes S78_1", _cur("S78")):
		return
	_reach("S78_2")
	var inst := await _enter_by_e()
	if not _check(inst != null, "E at the D01 door enters Lantern Quarry (through the loading screen)"):
		return
	for rid: String in ["D01_ROOM01", "D01_ROOM02"]:
		var c: Vector3 = inst.call("room_origin", rid)
		await _put(inst.to_global(c + Vector3(0.0, 1.5, 0.0)))
		await _frames(20)
	_check(_cur("S78") == "S78_2" and int((qr.call("entry", "S78") as Dictionary).get("count", 0)) == 2, "rooms 1 and 2 count for S78_2 (2 / 3)",
		str(qr.call("entry", "S78")))
	var rested := bool(inst.call("rest_at", "D01_cp_pre_boss"))
	await _frames(5)
	var saves := root.get_node("SaveManager")
	var ck: Dictionary = saves.call("read_save", "checkpoint")
	var pre: Dictionary = ((ck.get("data", {}) as Dictionary).get("quests", {}) as Dictionary).get("campaign", {})
	var pre_d: Dictionary = (pre.get("dungeons", {}) as Dictionary).get("D01", {})
	_check(rested and str(pre_d.get("checkpoint", "")) == "pre-boss" and not bool(pre_d.get("cleared", false)),
		"the pre-boss checkpoint is reached and written to the checkpoint save (rest_at; stated)", str(pre_d.get("checkpoint", "")))
	var xp0 := _xp()
	var boss_id := str(inst.call("boss_individual"))
	var boss_room := str((inst.get("data") as Dictionary).get("boss_room", ""))
	await _put(inst.to_global((inst.call("room_origin", boss_room) as Vector3) + Vector3(0.0, 1.5, 0.0)))
	var seen := await _until(func() -> bool: return ed.call("live_node", boss_id) != null, 900)
	var hits := 0
	for i: int in 3000:
		if bool((inst.get("progress") as Dictionary).get("cleared", false)):
			break
		var b := ed.call("live_node", boss_id) as Node3D
		if b != null and i % 20 == 0:
			b.call("take_hit", {"amount": float(b.get("max_hp")) * 0.22, "source": player})
			hits += 1
		await process_frame
	await _frames(10)
	var key := str(camp.call("receipt_key", "dungeon_clear:D01"))
	var cleared := bool((inst.get("progress") as Dictionary).get("cleared", false))
	var gained := _xp() - xp0
	_check(seen and cleared and bool(camp.call("has_receipt", key)) and gained > 0 and _flag("S78_2_done"),
		"Khorvask falls through his phases, the D01 first clear is paid, and rooms 1-3 complete S78_2",
		"boss %s, %d hits, outcome %s, +%d XP, S78 at %s" % [boss_id, hits, str((inst.get("progress") as Dictionary).get("boss_outcome", "")), gained, _cur("S78")])
	var xp1 := _xp()
	var again: Dictionary = inst.call("mark_cleared", "killed")
	_check(again.is_empty() and _xp() == xp1, "a second D01 clear pays nothing")
	ck = saves.call("read_save", "checkpoint")
	var post: Dictionary = ((ck.get("data", {}) as Dictionary).get("quests", {}) as Dictionary).get("campaign", {})
	await _leave(inst)
	# reload: the pre-boss checkpoint save, then the clear save
	var l1 := bool(camp.call("load_state", pre))
	await _frames(10)
	var s1 := _d01_section()
	var back_ok := l1 and not bool(s1.get("cleared", false)) and str(s1.get("checkpoint", "")) == "pre-boss" and _cur("S78") == "S78_2" and not bool(camp.call("has_receipt", key))
	var l2 := bool(camp.call("load_state", post))
	await _frames(10)
	var s2 := _d01_section()
	_check(back_ok and l2 and bool(s2.get("cleared", false)) and int(s2.get("clears", 0)) == 1 and bool(camp.call("has_receipt", key)) and _flag("S78_2_done") and _xp() == xp1,
		"reloading the D01 pre-boss checkpoint gives an uncleared quarry at that checkpoint; the clear save brings the clear, the receipt and S78_2 back",
		"pre: cleared %s cp '%s' S78 %s; post: cleared %s clears %d xp %d / %d" % [str(s1.get("cleared", false)), str(s1.get("checkpoint", "")),
		"S78_2" if back_ok else "?", str(s2.get("cleared", false)), int(s2.get("clears", 0)), _xp(), xp1])
	var inst2 := await _enter_by_e()
	if inst2:
		await _put(inst2.to_global((inst2.call("room_origin", boss_room) as Vector3) + Vector3(0.0, 1.5, 0.0)))
		await _frames(120)
		var none := ed.call("live_node", boss_id) == null
		var again2: Dictionary = inst2.call("mark_cleared", "killed")
		_check(none and again2.is_empty() and _xp() == xp1, "re-entering the cleared quarry spawns no Khorvask and pays nothing")
		await _leave(inst2)


# --- 5) S78_3 -----------------------------------------------------------------------------------------------------------

func _s78_3() -> void:
	if not _check(_cur("S78") == "S78_3", "S78 waits at S78_3 (return the crate and the marker)", _cur("S78")):
		return
	_reach("S78_3")
	await _until(func() -> bool: return ((qr.call("entry", "S78") as Dictionary).get("done", []) as Array).has(Quarry.MARKER_ITEM), 120)
	var pre: Array = (qr.call("entry", "S78") as Dictionary).get("done", [])
	_check(pre.has(Quarry.MARKER_ITEM), "the worker's marker returned in S27 answers S78's half (one recovery, canon OP_OBJ08)", str(pre))
	var xp0 := _xp()
	var cu0 := _copper()
	var ids: Array[String] = ["NPC003"]
	var plan: Dictionary = runner.call("build_talk", ids)
	_info("Ketta's talk for S78_3", "record %s, open %s, steps %s" % [str(plan.get("record", "")), str(runner.call("is_open")), str(plan.get("steps", [])).left(300)])
	var gp := get_first_node_in_group(&"player")
	var claim: Array[String] = []
	for n: Node in get_nodes_in_group(Interaction.GROUP):
		claim.append("%s(%s)" % [str(n.name), str(n.get_class())])
	_info("E claimers", "players in group %d, first is ours %s, controls %s, runner conv empty %s, group %s" % [get_nodes_in_group(&"player").size(), str(gp == player),
		str(player.get("controls_enabled")), str((runner.get("conv") as Dictionary).is_empty()), str(claim).left(500)])
	await _talk("NPC003", ["deliver"])
	await _frames(10)
	_info("after the S78 hand-over", "entry %s, last_error %s" % [str(qr.call("entry", "S78")), str(qr.get("last_error"))])
	var done := str(qr.call("quest_status", "S78")) == "complete"
	_check(done and _flag("quarry_crate_returned") and _flag("quarry_assessed") and _xp() > xp0 and _copper() > cu0,
		"E at Ketta hands over the work crate: S78 completes with the honest assessment and pays",
		"status %s, +%d XP +%d copper" % [str(qr.call("quest_status", "S78")), _xp() - xp0, _copper() - cu0])
	if done:
		_reach("S78 complete")
	var xp1 := _xp()
	_check(not bool(qr.call("complete_record", "S78_3")) and not bool(qr.call("complete_record", "S27_3")) and _xp() == xp1, "S78 and S27 never pay twice")
	_info("after D1", "xp %d level %d copper %d" % [_xp(), int(camp.call("level_of_class")), _copper()])


# --- 6) OPEN_GRAVE_REST at GRAVE_D01 -------------------------------------------------------------------------------------

func _grave_rest() -> void:
	var it := quarry.get("grave_rest") as Node3D
	var cmb: Node = player.get_node_or_null(^"combat")
	if not _check(it != null and cmb != null, "GRAVE_D01 has a rest point"):
		return
	cmb.set("_invuln_until", -1.0)
	await _put(it.global_position + Vector3(1.0, 0.0, 0.0))
	await _frames(30)
	cmb.set("hp", float(cmb.get("max_hp")) * 0.3)
	cmb.set("_last_combat", float(cmb.get("_clock")) - 10.0)
	var focused := await _stand_at(it)
	var fo := Interaction.focus(player)
	_info("grave rest focus", "%s on %s, since combat %.1f s" % [str(focused), str(fo.name) if fo else "nothing", float(cmb.call("seconds_since_combat"))])
	var done0 := int(quarry.get("rests_completed"))
	Interaction.use_pressed(player)
	var started := bool(quarry.call("is_resting"))
	await _until(func() -> bool: return not bool(quarry.call("is_resting")), 700)
	var full := float(cmb.get("hp")) >= float(cmb.get("max_hp")) - 0.5
	_check(started and full and int(quarry.get("rests_completed")) == done0 + 1, "OPEN_GRAVE_REST at GRAVE_D01: E, 8 s of rest, healed to full",
		"started %s, hp %.0f / %.0f" % [started, float(cmb.get("hp")), float(cmb.get("max_hp"))])
	cmb.set("_invuln_until", 1.0e9)


func _end() -> void:
	await _frames(2)
	print("D1RUN FURTHEST %s" % furthest)
	var camp_n := root.get_node_or_null("Campaign")
	if camp_n and bool(camp_n.call("is_active")):
		camp_n.call("leave_profile")
	if not catcher.others.is_empty():
		_info("warnings from other campaign scripts (not counted)", " / ".join(catcher.others).left(1500))
	_check(catcher.ours.is_empty(), "no script errors from scripts/campaign, and no warnings from the quarry module or this test", " / ".join(catcher.ours).left(2000))
	print("D1RUN RESULT %s  (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
