extends SceneTree
## Stage-B end watchdog: how far a REAL player gets (build-1-40, 2026-10-20). Suite job "watchdog_real", prefix WATCHREAL, tier core.
##   python -I tests/run_suite.py --job watchdog_real
## Unlike the "opening" job, this test adds NOTHING to the hub: it uses only what scenes/hub/hub_main.tscn and its
## modules mount for a real player (no test-mounted npc_spawner). Every press goes through the real E path
## (Interaction.use_pressed: conversation first, then the nearest campaign interactable, then gathering); conversation
## choices go through DialogueRunner.choose (the click). Moves are teleports next to the target (stated speed-up), the
## clash clock runs 3x and the player is invulnerable during the clash (stated speed-ups).
## Part 1 lists which stage-B modules the real hub mounts (INFO lines, "WATCHREAL MODULE <name> mounted=<bool>").
## Part 2 plays OPEN01-OPEN09 by the bespoke route, then (C0, 2026-10-20) MQ02 OPEN10-OPEN17 by the real E path: Bartle,
## the scavengers (struck through take_hit, a stated speed-up), the three loads, the load order, the wagon followed 6 m
## behind (teleported along), the trading yard, Ketta and Elda, the inn bed. A generic probe takes over at any beat left.
## It prints "WATCHREAL FURTHEST <beat>" and "WATCHREAL STALL <beat> <reason>".
## Part 3 (C0): a public station, the family hearth and a field node are the player's E target where they stand; E at the
## D13 door enters the instance (the grave service follows it) and leaving puts the player back outside.
## Hard checks: the hub loads a new adventure; the opening completes (the saved town morning, OPEN17) by the real E path
## with nothing mounted by the test; part 3; no script errors or warnings from scripts/campaign or scripts/homestead.
## Saves, roster, inventory and profiles live in a scratch user:// folder.

const DIR := "user://watchdog_real_play_test"
const HUB := "res://scenes/hub/hub_main.tscn"
const Interaction := preload("res://scripts/campaign/interaction.gd")
const RouteFollower := preload("res://scripts/campaign/route_follower.gd")
const WATCHED: Array[String] = ["scripts/campaign/", "scripts/homestead/", "tests/campaign/test_watchdog_real_play.gd"]
const ORDER: Array[String] = ["OPEN01", "OPEN02", "OPEN03", "OPEN04", "OPEN05", "OPEN06", "OPEN07", "OPEN08", "OPEN09",
	"OPEN10", "OPEN11", "OPEN12", "OPEN13", "OPEN14", "OPEN15", "OPEN16", "OPEN17"]
## Module scripts the stage-B tasks expect hub_main (or the homestead) to mount for real play.
const MODULES := {
	"npc_spawner (B3, story NPCs + wagon)": "res://scripts/campaign/npc_spawner.gd",
	"profession_actions mount (B9, field nodes + stations)": "res://scripts/campaign/profession_actions.gd",
	"dungeon_instance mount (B8, entrance doors)": "res://scripts/campaign/dungeon_instance.gd",
	"opening_director (C1)": "res://scripts/campaign/opening_director.gd",
	"opening_staging (C1)": "res://scripts/homestead/opening_staging.gd",
	"homestead_site (A3)": "res://scripts/homestead/homestead_site.gd",
	"starter_resources (A3 gathering)": "res://scripts/homestead/starter_resources.gd",
}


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
var dir: Node
var staging: Node3D
var runner: Node
var player: CharacterBody3D
var furthest := ""
var stalls: Array[String] = []


func _initialize() -> void:
	catcher.files = WATCHED
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> bool:
	if not ok:
		fails += 1
	print("WATCHREAL %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])
	return ok


func _info(what: String, detail: String = "") -> void:
	print("WATCHREAL INFO  %s  %s" % [what, detail])


func _frames(n: int) -> void:
	for _i in n:
		await process_frame


func _phys(n: int) -> void:
	for _i in n:
		await physics_frame


func _until(cond: Callable, max_frames: int) -> bool:
	for _i in max_frames:
		if bool(cond.call()):
			return true
		await process_frame
	return bool(cond.call())


func _beat() -> String:
	return str((camp.get("state") as Dictionary).get("active_beat", ""))


func _note_beat() -> void:
	var b := _beat()
	if ORDER.find(b) > ORDER.find(furthest):
		furthest = b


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


## Floor height under (x, z): a physics ray from above (house floors, props), else the terrain sample.
func _floor_y(x: float, z: float, near_y: float) -> float:
	var from := Vector3(x, near_y + 1.5, z)
	var q := PhysicsRayQueryParameters3D.create(from, from - Vector3(0, 8.0, 0))
	if player:
		q.exclude = [player.get_rid()]
	var hit := (current_scene as Node3D).get_world_3d().direct_space_state.intersect_ray(q)
	if not hit.is_empty():
		return (hit["position"] as Vector3).y
	var t := RouteFollower.terrain_y(current_scene, x, z)
	return t if is_finite(t) else near_y


func _put(at: Vector3) -> void:
	player.global_position = Vector3(at.x, _floor_y(at.x, at.z, at.y) + 0.1, at.z)
	player.velocity = Vector3.ZERO
	await _phys(6)


## Stands next to an interactable (four sides tried, within its range: the breakfast spot has a 1.2 m range) where E's
## focus is that node.
func _stand_at(n: Node3D) -> bool:
	var p: Vector3 = n.call("interact_position") if n.has_method("interact_position") else n.global_position
	var r := minf(1.2, maxf(float(n.get("range_m")) - 0.5, 0.5)) if n.get("range_m") != null else 1.2
	for off: Vector3 in [Vector3(r, 0, 0), Vector3(0, 0, r), Vector3(-r, 0, 0), Vector3(0, 0, -r)]:
		await _put(p + off)
		await _frames(2)
		if Interaction.focus(player) == n:
			return true
	return false


## The real E path: Interaction.use_pressed; lines continue with E, choices are clicked (first matching `want`).
func _press_e(want: Array = []) -> bool:
	var claimed := Interaction.use_pressed(player)
	var idle := 0
	for _i in 160:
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
	_note_beat()
	return claimed


func _use_node(id: String) -> Node3D:
	return (staging.get("uses") as Dictionary).get(id, null) as Node3D


## One bespoke beat by E at a staged object. Returns true when the beat moved on.
func _beat_by_e(beat: String, use_id: String, want: Array = [], expect_move: bool = true) -> bool:
	if _beat() != beat:
		return _beat() != "" and ORDER.find(_beat()) > ORDER.find(beat)
	var n := _use_node(use_id)
	if n == null:
		stalls.append("%s no staged object %s" % [beat, use_id])
		return false
	var focused := await _stand_at(n)
	if not focused:
		var f := Interaction.focus(player)
		stalls.append("%s E focus is not %s (it is %s)" % [beat, use_id, str(f.name) if f else "nothing"])
		return false
	await _press_e(want)
	if expect_move and _beat() == beat:
		stalls.append("%s E at %s did not move the beat" % [beat, use_id])
		return false
	return true


func _run() -> void:
	await process_frame
	camp = root.get_node_or_null("Campaign")
	qr = root.get_node_or_null("QuestRunner")
	if not _check(camp != null and qr != null, "the Campaign and QuestRunner autoloads exist"):
		return _end()
	_isolate()
	var cr: Dictionary = camp.call("create_profile", {"name": "Real Play Watch", "body": "warrior_orange"})
	var ok_start: bool = await root.get_node("Loader").call("start_game", {"profile": str(cr.get("profile", "")), "uid": str(cr.get("uid", "")), "spawn": "opening_home"})
	await _until(func() -> bool: return current_scene != null and current_scene.scene_file_path == HUB and get_first_node_in_group(&"player") != null, 3000)
	await _frames(30)
	player = get_first_node_in_group(&"player") as CharacterBody3D
	if not _check(bool(cr.get("ok", false)) and ok_start and player != null, "a new adventure is playing in the real hub", str(cr)):
		return _end()
	var cmb: Node = player.get_node_or_null(^"combat")
	if cmb:
		cmb.set("_invuln_until", 1.0e9)
	await _frames(60)
	_modules()
	var homes: Array[Node] = current_scene.find_children("Homestead", "Node3D", false, false)
	var home: Node = homes[0] if homes.size() == 1 else null
	dir = home.get("opening_director") as Node if home else null
	staging = home.get("opening_staging") as Node3D if home else null
	if not _check(dir != null and staging != null, "the real hub's homestead mounts the opening staging and director"):
		return _end()
	runner = Interaction.runner(self)
	await _frames(5)
	furthest = _beat()
	await _opening_bespoke()
	dir.set("time_scale", 1.0)   # the 3x clash clock ends with the clash
	if stalls.is_empty():
		await _mq02_real()
	await _generic_probe()
	var done := _opening_done()
	print("WATCHREAL FURTHEST %s%s" % [furthest, " complete (saved town morning)" if done else ""])
	for s: String in stalls:
		print("WATCHREAL STALL %s" % s)
	_check(ORDER.find(furthest) >= ORDER.find("OPEN09"), "a real player reaches at least OPEN09 by the E path (no test-mounted modules)", "furthest %s" % furthest)
	_check(done, "a real player completes the opening (OPEN17, the saved town morning) by the E path with no test-mounted modules", "furthest %s" % furthest)
	await _reach_world()
	_end()


func _modules() -> void:
	var found := {}
	for n: Node in current_scene.find_children("*", "", true, false):
		var s := n.get_script() as Script
		if s:
			found[s.resource_path] = int(found.get(s.resource_path, 0)) + 1
	for label: String in MODULES.keys():
		var path: String = MODULES[label]
		var mounted := found.has(path)
		if path.ends_with("profession_actions.gd"):
			mounted = current_scene.find_child("Professions", true, false) != null
		elif path.ends_with("dungeon_instance.gd"):
			mounted = current_scene.find_child("CampaignDungeons", true, false) != null
		print("WATCHREAL MODULE %s mounted=%s" % [label, mounted])
	var ed: Node = root.get_node("Drops").call("encounters") if root.has_node("Drops") else null
	print("WATCHREAL MODULE encounter_director (B4, Drops.encounters()) mounted=%s" % (ed != null))
	print("WATCHREAL MODULE grave_service (B7, /root/GraveService) present_now=%s" % root.has_node("GraveService"))
	print("WATCHREAL MODULE DialogueRunner autoload (B2) registered=%s" % ProjectSettings.has_setting("autoload/DialogueRunner"))
	print("WATCHREAL MODULE story NPCs in the world: %d; campaign interactables: %d" % [get_nodes_in_group(&"campaign_story_npc").size(), get_nodes_in_group(Interaction.CAMPAIGN_GROUP).size()])


func _opening_bespoke() -> void:
	# OPEN01: without story NPCs the family breakfast table is the only entry (brief branch)
	if not await _beat_by_e("OPEN01", "OPEN_HOME_TABLE"):
		return
	if not await _beat_by_e("OPEN02", "OPEN_PACK"):
		return
	if not await _beat_by_e("OPEN03", "OPEN_KEEPSAKE_SHELF", ["letter"]):
		return
	# OPEN04: walk out through the garden gate
	var gate: Vector3 = (staging.get("spots") as Dictionary).get("OPEN_HOME_GATE", Vector3.ZERO)
	for i: int in 14:
		await _put(Vector3(gate.x, gate.y, gate.z - 3.0 + 0.5 * float(i)))
		await _frames(4)
		if runner.call("is_open"):
			await _press_e()
	await _until(func() -> bool: return _beat() != "OPEN04", 180)
	_note_beat()
	if _beat() == "OPEN04":
		stalls.append("OPEN04 crossing the garden gate did not move the beat")
		return
	# OPEN05 needs both inspections: the water first (the beat stays), then the shelter mark
	if not await _beat_by_e("OPEN05", "OPEN_CAMP_WATER", [], false):
		return
	if _beat() == "OPEN05" and not await _beat_by_e("OPEN05", "OPEN_CAMP_SHELTER"):
		return
	if not await _beat_by_e("OPEN06", "OPEN_CAMP_SUPPLIES", ["supplied"]):
		return
	if not await _beat_by_e("OPEN07", "OPEN_CAMP_FIRE", ["rest"]):
		return
	# OPEN08: the clash (clock 3x, invulnerable): wait at the hearth, then hold the shelter
	dir.set("time_scale", 3.0)
	var fire: Vector3 = (staging.get("spots") as Dictionary).get("OPEN_CAMP_FIRE", Vector3.ZERO)
	await _put(fire + Vector3(1.5, 0, 0))
	var waited := await _until(func() -> bool: return str(dir.get("clash_phase")) == "await_shelter", 6000)
	if not waited:
		stalls.append("OPEN08 the clash never reached await_shelter (phase %s)" % str(dir.get("clash_phase")))
		return
	var safe: Vector3 = staging.get("shelter_centre")
	await _put(Vector3(safe.x, safe.y - 1.5, safe.z))
	await _until(func() -> bool: return _beat() != "OPEN08", 900)
	_note_beat()
	if _beat() == "OPEN08":
		stalls.append("OPEN08 the shelter hold did not commit the clash")
		return
	await _beat_by_e("OPEN09", "OPEN_CAMP_SUPPLIES")


## After the bespoke part: go to each record's site, wait for a goto poll, press E at the nearest interactable.
func _generic_probe() -> void:
	var recs: Dictionary = qr.get("records")
	if not stalls.is_empty():
		return
	for _step in 10:
		var b := _beat()
		if not ORDER.has(b):
			return
		var rec: Dictionary = recs.get(b, {})
		var obj: Dictionary = rec.get("objective", {})
		var site := str(obj.get("site_id", ""))
		var targets: Array = obj.get("targets", [])
		var pos: Variant = qr.call("site_position", site)
		if not pos is Vector3 and targets.size() > 0:
			pos = qr.call("site_position", str(targets[0]))
		if not pos is Vector3:
			stalls.append("%s (%s %s) no position for site %s" % [b, str(obj.get("type", "")), str(targets), site])
			return
		await _put(pos as Vector3)
		await _frames(40)
		_note_beat()
		if _beat() != b:
			continue
		# look for an interactable among the targets near the site
		var hit: Node3D = null
		for n: Node in get_nodes_in_group(Interaction.CAMPAIGN_GROUP):
			var n3 := n as Node3D
			if n3 == null or not n3.is_visible_in_tree():
				continue
			var ids: Array = n.call("ids") if n.has_method("ids") else []
			for t: Variant in targets:
				if ids.has(str(t)):
					hit = n3
			if hit:
				break
		if hit == null:
			stalls.append("%s (%s %s at %s) nothing in the world answers to the target: no campaign interactable with that id (%d story NPCs mounted)" % [
				b, str(obj.get("type", "")), str(targets), site, get_nodes_in_group(&"campaign_story_npc").size()])
			return
		if not await _stand_at(hit):
			stalls.append("%s cannot get E focus on %s" % [b, hit.name])
			return
		await _press_e(["food", "brief", "rest"])
		if _beat() == b:
			stalls.append("%s E at %s did not move the beat (bespoke director step not reproduced by this probe)" % [b, hit.name])
			return


# --- C0: MQ02 (OPEN10-OPEN17) by the real E path, then the world past the opening -------------------------------------

func _flag(f: String) -> bool:
	return bool(camp.call("flag", f))


func _choice(k: String) -> String:
	return str(((camp.get("state") as Dictionary).get("choices", {}) as Dictionary).get(k, ""))


func _canon(id: String) -> Vector3:
	var v: Variant = qr.call("site_position", id)
	return v if v is Vector3 else Vector3.ZERO


func _ground(x: float, z: float, fallback: float) -> float:
	var t := RouteFollower.terrain_y(current_scene, x, z)
	return t if is_finite(t) else fallback


## The opening is done: the inn rest committed the saved ordinary town morning.
func _opening_done() -> bool:
	return _flag("opening_slice_complete") and _flag("first_inn_rest") and str((camp.get("state") as Dictionary).get("time_segment", "")) == "town_morning"


func _staged(id: String) -> Node3D:
	var ford := dir.get("ford") as Node3D
	for h: Node3D in [staging, ford]:
		if h != null and (h.get("uses") as Dictionary).has(id):
			return (h.get("uses") as Dictionary)[id] as Node3D
	return null


## E at a story NPC of the real spawner (waits for it to stand at a station first).
func _talk(npc_id: String, beat: String, want: Array = []) -> bool:
	var sp: Node = dir.call("spawner")
	var n: Node3D = sp.call("npc", npc_id) as Node3D if sp else null
	await _until(func() -> bool: return n != null and int(n.get("station")) >= 0 and n.is_visible_in_tree(), 300)
	if n == null or not n.is_visible_in_tree():
		stalls.append("%s %s is not standing anywhere (station %s)" % [beat, npc_id, str(n.get("station")) if n else "no node"])
		return false
	if not await _stand_at(n):
		var f := Interaction.focus(player)
		stalls.append("%s E focus is not %s (it is %s)" % [beat, npc_id, str(f.name) if f else "nothing"])
		return false
	await _press_e(want)
	return true


func _use_e(id: String, beat: String, want: Array = []) -> bool:
	var n := _staged(id)
	if n == null:
		stalls.append("%s no staged object %s" % [beat, id])
		return false
	if not await _stand_at(n):
		var f := Interaction.focus(player)
		stalls.append("%s E focus is not %s (it is %s)" % [beat, id, str(f.name) if f else "nothing"])
		return false
	await _press_e(want)
	return true


func _moved(beat: String, why: String) -> bool:
	_note_beat()
	if _beat() == beat:
		stalls.append("%s %s" % [beat, why])
		return false
	return true


func _mq02_real() -> void:
	if _beat() != "OPEN10":
		return
	var sp: Node = dir.call("spawner")
	if sp == null:
		stalls.append("OPEN10 no npc_spawner (CampaignNpcs) in the real hub")
		return
	await _until(func() -> bool: return bool(sp.call("is_settled")), 900)
	# OPEN10: Bartle's offer at the wagon bend
	if not await _talk("NPC001", "OPEN10") or not _moved("OPEN10", "E at Bartle did not move the beat"):
		return
	# OPEN11: the scavengers come (A alone, then B and C); struck through take_hit (stated speed-up), C retreats at 15 %
	var ed: Node = root.get_node("Drops").call("encounters")
	var road := _canon("SITE_OPEN_ROAD")
	await _put(road + Vector3(-3.0, 0.0, -2.0))
	if not await _until(func() -> bool: return ed.call("live_node", "OPEN_SCAVENGER_A") != null, 900):
		stalls.append("OPEN11 scavenger A never came at SITE_OPEN_ROAD")
		return
	(ed.call("live_node", "OPEN_SCAVENGER_A") as Node).call("take_hit", {"amount": 9999.0, "source": player})
	if not await _until(func() -> bool: return ed.call("live_node", "OPEN_SCAVENGER_B") != null and ed.call("live_node", "OPEN_SCAVENGER_C") != null, 1200):
		stalls.append("OPEN11 scavengers B and C never came after A")
		return
	(ed.call("live_node", "OPEN_SCAVENGER_B") as Node).call("take_hit", {"amount": 9999.0, "source": player})
	var c := ed.call("live_node", "OPEN_SCAVENGER_C") as Node
	c.call("take_hit", {"amount": float(c.get("hp")) - float(c.get("max_hp")) * 0.15, "source": player})
	await _until(func() -> bool: return _beat() != "OPEN11", 600)
	var outs := "%s/%s/%s" % [ed.call("outcome", "OPEN_SCAVENGER_A"), ed.call("outcome", "OPEN_SCAVENGER_B"), ed.call("outcome", "OPEN_SCAVENGER_C")]
	if not _moved("OPEN11", "the scavenger approach did not resolve (%s)" % outs):
		return
	_info("OPEN11 outcomes (corpses keep their real lifetimes now)", outs)
	# OPEN12: the three marked loads by E
	for id: String in ["OPEN_CARGO_A", "OPEN_CARGO_B", "OPEN_CARGO_C"]:
		if not await _use_e(id, "OPEN12"):
			return
	if not _moved("OPEN12", "E at the three cargo loads did not move the beat"):
		return
	# OPEN13: load order at Bartle (food first)
	if not await _talk("NPC001", "OPEN13", ["food"]) or not _moved("OPEN13", "E at Bartle (food first) did not move the beat"):
		return
	# OPEN14: follow the wagon 6 m behind (teleported along, stated speed-up) through both legs
	var w := sp.call("escort_actor", "OPEN_WAGON") as Node3D
	if w == null:
		stalls.append("OPEN14 no wagon escort actor")
		return
	for i: int in 9000:
		if i % 6 == 0:
			var fwd := Vector3(sin(w.rotation.y), 0.0, cos(w.rotation.y))
			var at := w.global_position - fwd * 6.0
			player.global_position = Vector3(at.x, _ground(at.x, at.z, w.global_position.y) + 0.15, at.z)
			player.velocity = Vector3.ZERO
		await process_frame
		if _beat() != "OPEN14":
			break
	if not _moved("OPEN14", "the wagon escort did not finish (leg %s, events %s)" % [str(dir.get("wagon_leg")), str((dir.get("events") as Array).slice(-4))]):
		return
	# OPEN15: into the trading yard
	await _put(_canon("SITE_OPEN_TOWN") + Vector3(-6.0, 0.0, -4.0))
	await _until(func() -> bool: return _beat() != "OPEN15", 600)
	if not _moved("OPEN15", "entering the trading yard did not move the beat"):
		return
	await _until(func() -> bool: return _choice("arrival_cursor") == "market", 600)
	# OPEN16: Ketta, then Elda (the brief road report)
	if not await _talk("NPC003", "OPEN16"):
		return
	if not await _talk("NPC004", "OPEN16", ["brief"]) or not _moved("OPEN16", "E at Ketta and Elda did not move the beat"):
		return
	# OPEN17: the inn bed (the brief toast, then rest)
	var bed := _staged("OPEN_INN_BED")
	if bed == null:
		stalls.append("OPEN17 no inn bed")
		return
	if not await _stand_at(bed):
		var bedp: Vector3 = ((dir.get("ford") as Node3D).get("spots") as Dictionary).get("OPEN_INN_BED", bed.global_position)
		player.global_position = bedp + Vector3(1.2, 0.15, 0.0)
		player.velocity = Vector3.ZERO
		await _phys(20)
		if Interaction.focus(player) != bed:
			stalls.append("OPEN17 cannot get E focus on the inn bed")
			return
	await _press_e(["rest"])
	await _until(func() -> bool: return _opening_done(), 300)
	_note_beat()
	if not _opening_done():
		stalls.append("OPEN17 the bed did not commit the town morning (toast %s, rest %s)" % [_flag("toast_seen"), _flag("first_inn_rest")])
		return
	furthest = "OPEN17"
	var ck: Dictionary = root.get_node("SaveManager").call("read_save", "checkpoint")
	var ck_s := JSON.stringify(ck)
	_check(ck_s.contains("town_morning") and ck_s.contains("opening_slice_complete"), "the town morning is in the critical checkpoint save", "%d chars" % ck_s.length())


## Stands beside `n` (four sides) until the player's own usable search (E after the campaign claimers) picks it.
func _reach_usable(n: Node3D) -> bool:
	# z first: the public stations stand in a row 2.6 m apart along x
	for off: Vector3 in [Vector3(0, 0, 1.3), Vector3(0, 0, -1.3), Vector3(1.3, 0, 0), Vector3(-1.3, 0, 0), Vector3(0, 0, 2.0), Vector3(0, 0, -2.0)]:
		await _put(n.global_position + off)
		await _frames(2)
		if player.call("_find_usable") == n and Interaction.focus(player) == null:
			return true
	return false


## Past the opening: the profession stations and field nodes and the D13 door answer to E where they stand; E at the
## door enters the instance (the GraveService instance follows it) and leaving puts the player back outside.
func _reach_world() -> void:
	var prof := current_scene.find_child("Professions", false, false) as Node3D
	if not _check(prof != null, "hub_main mounts the professions (field nodes, stations)"):
		return
	var picks: Array[Node3D] = []
	for nm: String in ["Public_forge", "Family_hearth"]:
		var st := prof.find_child(nm, true, false) as Node3D
		if st:
			picks.append(st)
	var fh := prof.get_node_or_null(^"FieldNodes")
	if fh and fh.get_child_count() > 0:
		picks.append(fh.get_child(0) as Node3D)
	var reached: Array[String] = []
	var missed: Array[String] = []
	for s: Node3D in picks:
		if await _reach_usable(s):
			reached.append(str(s.name))
		else:
			missed.append(str(s.name))
	_check(picks.size() == 3 and missed.is_empty(), "a public station, the family hearth and a field node are the player's E target where they stand",
		"reached %s, missed %s (public stations %d, field nodes %d)" % [str(reached), str(missed), prof.find_children("Public_*", "", true, false).size(), fh.get_child_count() if fh else 0])
	# the D13 door
	var hub := current_scene.find_child("CampaignDungeons", false, false) as Node3D
	if not _check(hub != null, "hub_main mounts the dungeon doors"):
		return
	await _frames(40)   # the doors show and snap to the terrain on their 0.5 s poll
	var door := (hub.get("portals") as Dictionary).get("D13") as Node3D
	var use: Node3D = null
	if door:
		for ch: Node in door.get_children():
			if ch.has_method("ids") and (ch.call("ids") as Array).has("DUNGEON_D13"):
				use = ch as Node3D
	if not _check(use != null and use.is_visible_in_tree(), "the D13 door is shown in the adventure"):
		return
	if not _check(await _stand_at(use), "the D13 door is the E focus beside it", str(door.global_position)):
		return
	Interaction.use_pressed(player)
	var inside := await _until(func() -> bool:
		var cur: Variant = hub.get("current")
		return is_instance_valid(cur) and cur is Node3D and bool((cur as Node3D).get("active")), 900)
	var gs := root.get_node_or_null("GraveService")
	var gi: Dictionary = {}
	if gs:
		gi = gs.get("instance")
	_check(inside and str(gi.get("dungeon_id", "")) == "D13", "E at the D13 door enters the instance and the grave service follows it",
		"inside %s, grave instance %s" % [inside, str(gi.get("dungeon_id", "none"))])
	if inside:
		var inst := hub.get("current") as Node3D
		inst.call("leave_to_surface")
		await _until(func() -> bool: return hub.get("current") == null, 600)
		gi = gs.get("instance") if gs else gi
		var d_door := player.global_position.distance_to(door.global_position)
		_check(hub.get("current") == null and gi.is_empty() and d_door < 12.0,
			"leaving D13 puts the player outside its door and leaves the grave instance", "%.1f m from the door" % d_door)


func _end() -> void:
	await _frames(2)
	var camp_n := root.get_node_or_null("Campaign")
	if camp_n and bool(camp_n.call("is_active")):
		camp_n.call("leave_profile")
	_check(catcher.ours.is_empty(), "no script errors or warnings from scripts/campaign, scripts/homestead or this test", " / ".join(catcher.ours).left(1500))
	print("WATCHREAL RESULT %s  (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
