extends SceneTree
## Opening playthrough (build-1-40 C1, 2026-10-20). Suite job "opening", prefix OPENING, tier core.
##   python -I tests/run_suite.py --job opening
## A scripted player plays OPEN01 to OPEN17 headless in the real hub, from the homestead to the saved town morning, with
## every press going through the same entry points the game uses (Interactable.act / Interaction.use_pressed, the
## DialogueRunner's advance and choose, QuestRunner's goto poll, the EncounterDirector's hit path, the opening
## director's clash and wagon). Save/reload (SaveManager.load_slot("checkpoint"), the real path) at four checkpoints:
## after packing, during the clash debris passes, during wagon leg B and at the town morning.
## It also runs the canon opening release contract cases that can execute headless and writes, per case, whether it
## ran and its result (pass / fail / partial / not_run / not_runnable / not_applicable) to
## user://opening_playthrough_test/opening_acceptance_results.json and to the log ("OPENING CASE ..."). A case that
## did not run, or ran only in part, is never reported as passed.
## Speed-ups (stated): the director's clash and wagon clocks run 3x (time_scale), the player is moved by teleport,
## scavengers are struck with debug damage through their real take_hit; nothing else is shortened.
## Saves, roster, inventory and profiles live in a scratch user:// folder.

const DIR := "user://opening_playthrough_test"
const HUB := "res://scenes/hub/hub_main.tscn"
const RESULTS := DIR + "/opening_acceptance_results.json"
const Interaction := preload("res://scripts/campaign/interaction.gd")
const RouteFollower := preload("res://scripts/campaign/route_follower.gd")
const OURS: Array[String] = ["scripts/campaign/opening_director.gd", "scripts/campaign/opening_ford.gd",
	"scripts/homestead/opening_staging.gd", "scripts/homestead/homestead_site.gd", "tests/campaign/test_opening_playthrough.gd"]
const MQ01: Array[String] = ["OPEN01", "OPEN02", "OPEN03", "OPEN04", "OPEN05", "OPEN06", "OPEN07", "OPEN08", "OPEN09"]
const MQ02: Array[String] = ["OPEN10", "OPEN11", "OPEN12", "OPEN13", "OPEN14", "OPEN15", "OPEN16", "OPEN17"]
const SPEED := 3.0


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
var ford: Node3D
var sp: Node
var runner: Node
var reward_offers := 0
var player: CharacterBody3D
var uid := ""
var cases: Dictionary = {}
var shown: Array[String] = []


func _initialize() -> void:
	catcher.files = OURS
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> bool:
	if not ok:
		fails += 1
	print("OPENING %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])
	return ok


func _info(what: String, detail: String = "") -> void:
	print("OPENING INFO  %s  %s" % [what, detail])


func _case(id: String, status: String, evidence: String) -> void:
	cases[id] = {"id": id, "ran": status == "pass" or status == "fail" or status == "partial", "status": status, "evidence": evidence}


func _frames(n: int) -> void:
	for _i in n:
		await process_frame


func _phys(n: int) -> void:
	for _i in n:
		await physics_frame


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


# --- small helpers -------------------------------------------------------------------------------------------------

func _beat() -> String:
	return str((camp.get("state") as Dictionary).get("active_beat", ""))


func _flag(f: String) -> bool:
	return bool(camp.call("flag", f))


func _choice(k: String) -> String:
	return str(((camp.get("state") as Dictionary).get("choices", {}) as Dictionary).get(k, ""))


func _count(id: String) -> int:
	return int(root.get_node("Economy").call("count_item", id, uid))


func _canon(id: String) -> Vector3:
	var v: Variant = qr.call("site_position", id)
	return v if v is Vector3 else Vector3.ZERO


func _ground(x: float, z: float, fallback: float) -> float:
	var t := RouteFollower.terrain_y(current_scene, x, z)
	return t if is_finite(t) else fallback


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


## Puts the player at a spot (on the ground unless y is given) and lets physics settle.
func _put(at: Vector3, on_ground: bool = true) -> void:
	var y := _ground(at.x, at.z, at.y) if on_ground else at.y
	player.global_position = Vector3(at.x, y + 0.15, at.z)
	player.velocity = Vector3.ZERO
	await _phys(6)


func _ray_down(at: Vector3, depth: float) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(at, at - Vector3(0, depth, 0))
	q.exclude = [player.get_rid()]
	return (current_scene as Node3D).get_world_3d().direct_space_state.intersect_ray(q)


## Waits (frames) until cond is true; false on timeout.
func _until(cond: Callable, max_frames: int) -> bool:
	for _i in max_frames:
		if bool(cond.call()):
			return true
		await process_frame
	return bool(cond.call())


## Runs the open conversation to its end: lines are advanced (E), choices take the option whose value (or act) is in
## `want`, else the first. Every shown text is kept in `shown`.
func _converse(want: Array = []) -> void:
	var idle := 0
	for _i in 120:
		await process_frame
		if not bool(runner.call("is_open")):
			idle += 1
			if idle >= 3:
				return
			continue
		idle = 0
		var st: Dictionary = runner.call("current_step")
		if st.is_empty():
			continue
		shown.append(str(st.get("text", "")))
		if str(st.get("t", "")) == "line":
			runner.call("advance")
		else:
			var opts: Array = st.get("options", [])
			var pick := 0
			if not opts.is_empty() and str((opts[0] as Dictionary).get("act", "")) == "claim":
				reward_offers += 1
				pick = opts.size() - 1   # "Decide later": this test claims explicitly (full-bag case)
			for i: int in opts.size():
				var o: Dictionary = opts[i]
				if want.has(str(o.get("value", ""))) or want.has(str(o.get("act", ""))):
					pick = i
					break
			runner.call("choose", pick)


func _act(node: Node3D, want: Array = []) -> void:
	node.call("act", player)
	await _converse(want)
	await _frames(3)


func _use(id: String) -> Node3D:
	for h: Node3D in [staging, ford]:
		if (h.get("uses") as Dictionary).has(id):
			return (h.get("uses") as Dictionary)[id] as Node3D
	return null


func _npc(id: String) -> Node3D:
	return sp.call("npc", id) as Node3D


func _near(n: Node3D, off: Vector3 = Vector3(1.2, 0, 0)) -> void:
	await _put(n.global_position + off)


func _reload(why: String) -> bool:
	var saves := root.get_node("SaveManager")
	var got: Array = []
	var cb := func(id: String, good: bool, _from: String) -> void: got.append([id, good])
	saves.connect("loaded", cb)
	var ok := bool(saves.call("load_slot", "checkpoint"))
	await _until(func() -> bool: return not got.is_empty(), 600)
	saves.disconnect("loaded", cb)
	await _frames(10)
	return _check(ok and not got.is_empty() and bool((got[0] as Array)[1]), "reload %s: SaveManager.load_slot(checkpoint) succeeds" % why, str(got))


## The director's events logged after index `base` (one clash attempt's own events).
func _since(base: int) -> Array:
	return (dir.get("events") as Array).slice(base)


func _protect(on: bool) -> void:
	var cmb: Node = player.get_node_or_null(^"combat")
	if cmb:
		cmb.set("_invuln_until", 1.0e9 if on else 0.0)


# --- the run -------------------------------------------------------------------------------------------------------

func _run() -> void:
	await process_frame
	camp = root.get_node_or_null("Campaign")
	qr = root.get_node_or_null("QuestRunner")
	if not _check(camp != null and qr != null, "the Campaign and QuestRunner autoloads exist"):
		return _end()
	_isolate()
	var cr: Dictionary = camp.call("create_profile", {"name": "Opening Tester", "body": "warrior_orange"})
	uid = str(cr.get("uid", ""))
	var ok_start: bool = await root.get_node("Loader").call("start_game", {"profile": str(cr.get("profile", "")), "uid": uid, "spawn": "opening_home"})
	await _until(func() -> bool: return current_scene != null and current_scene.scene_file_path == HUB and get_first_node_in_group(&"player") != null, 3000)
	await _frames(30)
	player = get_first_node_in_group(&"player") as CharacterBody3D
	if not _check(bool(cr.get("ok", false)) and ok_start and player != null, "a new adventure is playing in the hub", str(cr)):
		return _end()
	_protect(true)
	var homes: Array[Node] = current_scene.find_children("Homestead", "Node3D", false, false)
	var home: Node = homes[0] if homes.size() == 1 else null
	await _frames(2)
	dir = home.get("opening_director") as Node if home else null
	staging = home.get("opening_staging") as Node3D if home else null
	if not _check(dir != null and staging != null, "the homestead mounts the opening staging and director"):
		return _end()
	ford = dir.get("ford") as Node3D
	if dir.call("spawner") == null:
		_info("hub_main.gd does not mount npc_spawner.gd yet; the test mounts it (as test_npcs does)")
		current_scene.add_child((load("res://scripts/campaign/npc_spawner.gd") as GDScript).new() as Node)
	await _until(func() -> bool:
		sp = dir.call("spawner")
		return sp != null and bool(sp.call("is_settled")), 900)
	_check(sp != null and bool(sp.call("is_settled")), "story NPCs are spawned and settled")
	if sp == null:
		return _end()
	runner = Interaction.runner(self)
	await _frames(5)
	await _layout_and_staging()
	await _home()
	await _trail_and_camp()
	await _clash()
	await _road()
	await _wagon()
	await _town()
	await _totals_and_morning_reload()
	_record_static_cases()
	_end()


func _layout_and_staging() -> void:
	# the canon chapter 55 positions (terrain_fit survey)
	var spots: Dictionary = staging.get("spots")
	var off: Array[String] = []
	for id: String in ["OPEN_PACK", "OPEN_KEEPSAKE_SHELF", "OPEN_HOME_TABLE", "OPEN_HOME_GATE", "OPEN_CAMP_WATER", "OPEN_CAMP_SHELTER",
			"OPEN_CAMP_FIRE", "OPEN_CAMP_SUPPLIES", "OPEN_CLASH_SAFE", "OPEN_CARGO_A", "OPEN_CARGO_B", "OPEN_CARGO_C", "OPEN_WAGON_BAY_A", "OPEN_WAGON_BAY_B"]:
		if not spots.has(id) or _flat(spots[id] as Vector3, _canon(id)) > 0.01:
			off.append(id)
	_check(off.is_empty(), "every chapter 55 woodland object stands at its terrain_fit survey position", str(off))
	var fire := _canon("OPEN_CAMP_FIRE")
	var safe := _canon("OPEN_CLASH_SAFE")
	_check(_flat(fire, safe) <= 16.0, "the shelter is within 16 m of the hearth", "%.1f m" % _flat(fire, safe))
	var clear := true
	var worst := INF
	for id: String in ["OPEN_DEBRIS_A", "OPEN_DEBRIS_B", "OPEN_DEBRIS_C", "OPEN_FINAL_IMPACT"]:
		var p := _canon(id)
		var ab := Vector2(safe.x - fire.x, safe.z - fire.z)
		var ap := Vector2(p.x - fire.x, p.z - fire.z)
		var t := clampf(ap.dot(ab) / ab.length_squared(), 0.0, 1.0)
		var d := (ap - ab * t).length()
		worst = minf(worst, d)
		if d < 1.5 + 1.0:
			clear = false
	_check(clear, "every debris footprint and the final impact stay outside the 3 m hearth-to-shelter corridor", "closest %.1f m" % worst)
	# the inn: upper floor at floor + 3 m, the bed on it, Dena on the ground floor
	var bed: Vector3 = (ford.get("spots") as Dictionary).get("OPEN_INN_BED", Vector3.ZERO)
	var hit := _ray_down(bed + Vector3(1.0, 1.5, 0.0), 3.0)
	var top := (hit["position"] as Vector3).y if not hit.is_empty() else NAN
	# 2026-10-23: when the art track's inn stands (settlement_ford.gd), its upper floor (art storey 2.46 m) replaces the
	# greybox's canon floor + 3 m and the bed spot follows it (DECISION-LOG); the greybox keeps the canon height.
	var sf := current_scene.get_node_or_null(^"OldCrownFord")
	var art_inn: Dictionary = sf.get("inn") if sf != null and sf.get("inn") is Dictionary else {}
	var want_y := float(art_inn["bed_floor_y"]) if bool(art_inn.get("greybox_hidden", false)) and art_inn.has("bed_floor_y") else -22.982
	_check(absf(bed.y - want_y) < 0.01 and absf(top - want_y) < 0.05, "Dena's inn has its upper floor at the bed height (canon floor + 3 m, or the art inn's storey)", "bed %.3f, floor hit %.3f, want %.3f" % [bed.y, top, want_y])
	if art_inn.get("greybox_hidden", false):
		_check(art_inn.get("node") is Node3D and (art_inn["node"] as Node3D).find_child("InnStairRamp", true, false) != null, "a public stair climbs from the hall to the upper floor (the art inn's ramp)")
	else:
		var io: Vector3 = ford.get("inn_origin")
		var stair_mid := Vector3(io.x + 1.8, -22.0, io.z - 5.15)
		var sh := _ray_down(stair_mid, 6.0)
		_check(not sh.is_empty() and (sh["position"] as Vector3).y > -25.0 and (sh["position"] as Vector3).y < -23.0, "a public stair climbs from the hall to the upper floor", str(sh.get("position")))
	var dena := _npc("NPC323")
	_check(dena != null and absf(dena.global_position.y - (-25.982)) < 0.2, "Dena stands on the inn's ground floor", str(dena.global_position) if dena else "null")
	# the World Tree: concealed after the layout pass has placed it
	var lw: Node = null
	for n: Node in current_scene.find_children("*", "Node3D", true, false):
		var s := n.get_script() as Script
		if s and s.resource_path == "res://scripts/world/layout_world.gd":
			lw = n
			break
	await _until(func() -> bool: return lw == null or not lw.is_processing(), 1200)
	var conc: Array = dir.get("concealed")
	var vis := int(dir.call("visible_world_trees"))
	_check(vis == 0 and conc.size() >= 1, "the World Tree is concealed during the opening (layout holder hidden, no islands or flora)", "%d visible, %d concealed" % [vis, conc.size()])
	_case("OPEN_TEST08", "not_runnable", "Headless: %d visible World Tree nodes and %d concealed holder(s) through the opening; the camera-turn views and the forest reference comparison need a play session." % [vis, conc.size()])


func _home() -> void:
	# OPEN01: breakfast with the family (talk to a parent)
	var pa := _npc("ROLE_PARENT_A")
	await _until(func() -> bool: return pa != null and pa.is_visible_in_tree(), 120)
	var fam: Array[String] = []
	for r: String in ["ROLE_PARENT_A", "ROLE_PARENT_B", "ROLE_BROTHER", "ROLE_SISTER"]:
		var n := _npc(r)
		if n != null and n.is_visible_in_tree():
			fam.append("%s=%s" % [r, str(n.get("npc_id"))])
	var origin := str(sp.get("origin"))
	_check(fam.size() == 4, "the chosen origin's four relatives are at home", "%s: %s" % [origin, str(fam)])
	_case("OPEN_TEST02[%s]" % origin, "partial" if fam.size() == 4 else "fail", "Origin %s: four family roles visible with actors %s (headless; faces/appearance not reviewed)." % [origin, str(fam)])
	_case("OPEN_TEST02[other six origins]", "not_run", "Only the chosen origin was exercised.")
	await _near(pa, Vector3(0.0, 0.0, 1.3))
	await _act(pa)
	await _frames(3)
	_check(_beat() == "OPEN02" and _flag("home_morning_seen") and _choice("dialogue_branch") == "breakfast", "OPEN01 breakfast conversation finishes the family morning",
		"beat %s, branch %s" % [_beat(), _choice("dialogue_branch")])
	# OPEN02: the pack, with the real E path (Interaction.use_pressed)
	var pack := _use("OPEN_PACK")
	await _put(Vector3(pack.global_position.x + 1.0, -14.0, pack.global_position.z), false)
	var claimed := Interaction.use_pressed(player)
	await _converse()
	await _frames(3)
	var swords := _count("EQ_01_LONGSWORD")
	_check(claimed and _beat() == "OPEN03" and swords == 1 and _count("M_COOKING_01") == 2, "OPEN02 E at the pack grants the Warrior starter kit once",
		"E claimed %s, beat %s, longswords %d, stew %d" % [claimed, _beat(), swords, _count("M_COOKING_01")])
	# checkpoint 1: reload right after packing, then use the pack again
	var bag_before := (root.get_node("Inventory").call("bag", uid) as Array).size()
	if await _reload("after packing"):
		await _put(Vector3(pack.global_position.x + 1.0, -14.0, pack.global_position.z), false)
		pack.call("act", player)
		await _converse()
		await _frames(3)
		var after := (root.get_node("Inventory").call("bag", uid) as Array).size()
		var ok := _check(_beat() == "OPEN03" and _count("EQ_01_LONGSWORD") == 1 and after == bag_before and bool(camp.call("has_receipt", str(camp.call("receipt_key", "OPEN02")))),
			"after the reload the pack grants nothing more (one kit; inventory and receipt agree)", "beat %s, longswords %d, bag %d -> %d" % [_beat(), _count("EQ_01_LONGSWORD"), bag_before, after])
		_case("OPEN_TEST04", "pass" if ok else "fail", "Reloaded checkpoint after OPEN02, pressed the pack again: %d longsword, bag %d -> %d cards, receipt present, beat %s." % [_count("EQ_01_LONGSWORD"), bag_before, after, _beat()])
	# OPEN03: keepsake (the letter)
	var shelf := _use("OPEN_KEEPSAKE_SHELF")
	await _near(shelf, Vector3(0.0, 0.0, 1.0))
	await _act(shelf, ["letter"])
	var ks := _count("ITEM_HOME_KEEPSAKE")
	_check(_beat() == "OPEN04" and _flag("keepsake_decided") and _choice("OPEN03") == "letter" and ks == 1, "OPEN03 choosing the letter keeps one keepsake", "beat %s, keepsakes %d" % [_beat(), ks])
	_case("OPEN_TEST03", "partial", "The letter branch ran (one keepsake saved, beat moved on); tool, token and decline on fresh runs did not run.")
	# OPEN04: walk out through the garden gate (the short farewell plays on the way)
	var gate: Vector3 = (staging.get("spots") as Dictionary)["OPEN_HOME_GATE"]
	for i: int in 14:
		var z := gate.z - 3.0 + 0.5 * float(i)
		await _put(Vector3(gate.x, maxf(_ground(gate.x, z, -14.0), -14.0) + 0.1, z), false)
		await _frames(4)
	await _until(func() -> bool: return _beat() == "OPEN05", 120)
	_check(_beat() == "OPEN05" and _flag("farewell_seen") and _flag("home_departed") and _flag("MQ01_01_complete") and bool(staging.get("gate_open")),
		"OPEN04 the farewell resolves at the gate and crossing it commits MQ01_01", "beat %s, farewell %s (%s)" % [_beat(), _flag("farewell_seen"), _choice("farewell")])


func _trail_and_camp() -> void:
	# OPEN05: both trail inspections, each persisted at once
	var cps := int(camp.get("checkpoints_written"))
	var water := _use("OPEN_CAMP_WATER")
	await _near(water, Vector3(1.6, 0, 0))
	await _act(water)
	await _frames(3)
	var cps_mid := int(camp.get("checkpoints_written"))
	var mark := _use("OPEN_CAMP_SHELTER")
	await _near(mark, Vector3(1.2, 0, 0))
	await _act(mark)
	_check(_beat() == "OPEN06" and cps_mid > cps, "OPEN05 both inspections finish the camp search; the first one is saved at once", "beat %s, checkpoints %d -> %d" % [_beat(), cps, cps_mid])
	# OPEN06: the supplied meal (one stew is actually eaten)
	var stew := _count("M_COOKING_01")
	var sup := _use("OPEN_CAMP_SUPPLIES")
	await _near(sup, Vector3(1.2, 0, 0))
	await _act(sup, ["supplied"])
	await _frames(4)
	var ok6 := _check(_beat() == "OPEN07" and _choice("meal_route") == "supplied" and _count("M_COOKING_01") == stew - 1 and _choice("meal_receipt") != "",
		"OPEN06 the supplied meal is eaten (meal_route and meal_receipt saved)", "beat %s, route %s, stew %d -> %d" % [_beat(), _choice("meal_route"), stew, _count("M_COOKING_01")])
	var gs: Dictionary = (camp.get("state") as Dictionary).get("general_skills", {})
	var gxp := 0
	for k: Variant in gs.keys():
		gxp += int(gs[k])
	_case("OPEN_TEST05", "pass" if ok6 and gxp == 0 else "fail", "With %d general-skill XP, the supplied meal completed preparation (route %s); no gathering, hunting or profession step was needed." % [gxp, _choice("meal_route")])
	# OPEN07: rest until evening at the hearth
	var fire := _use("OPEN_CAMP_FIRE")
	await _near(fire, Vector3(1.6, 0, 0))
	await _act(fire, ["rest"])
	await _frames(4)
	_check(_beat() == "OPEN08" and _flag("evening_confirmed") and str((camp.get("state") as Dictionary).get("time_segment", "")) == "evening",
		"OPEN07 rest until evening (time segment evening)", "beat %s" % _beat())


func _clash() -> void:
	dir.set("time_scale", SPEED)
	var fire := _canon("OPEN_CAMP_FIRE")
	await _put(fire + Vector3(1.5, 0, 0))
	var started := await _until(func() -> bool: return str(dir.get("clash_phase")) == "warning", 1200)
	var ev: Array = dir.get("events")
	_check(started and ev.has("creature:OPEN_ASSET_DRAGON") and ev.has("creature:OPEN_ASSET_DEMON"), "OPEN08 the clash warning starts after the quiet moment, with the dragon and demon stand-ins overhead",
		str(ev.slice(maxi(ev.size() - 6, 0))))
	var targets := 0
	for t: Node in get_nodes_in_group(&"combat_target"):
		if dir.is_ancestor_of(t):
			targets += 1
	_check(targets == 0, "neither manifestation is a combat target", "%d" % targets)
	# checkpoint 2: reload during the debris passes
	await _until(func() -> bool: return str(dir.get("clash_phase")) == "passes", 600)
	var hp_before := float(player.get_node("combat").get("hp"))
	var att1 := int(dir.get("clash_attempt"))
	if await _reload("during the debris passes"):
		var vols := int(dir.call("active_hit_volumes"))
		var ph := str(dir.get("clash_phase"))
		var ok := _check((ph == "idle" or ph == "quiet") and vols == 0 and _beat() == "OPEN08" and _count("EQ_01_LONGSWORD") == 1,
			"a reload during the passes restarts from the camp-ready checkpoint with no live hit volume", "phase %s, volumes %d, beat %s" % [ph, vols, _beat()])
		_case("OPEN_EXTRA_04", "partial" if ok else "fail", "Reload during the debris passes: phase %s, %d live hit volumes, no duplicate kit, warning restarts. Reloads during the warning and during the final hold were not run; cooldown deadlines not exercised here." % [ph, vols])
	await _put(fire + Vector3(1.5, 0, 0))
	await _until(func() -> bool: return str(dir.get("clash_phase")) == "warning" and int(dir.get("clash_attempt")) > att1, 1200)
	_check(int(dir.get("clash_attempt")) == att1 + 1, "the warning restarts as a new attempt", "attempt %d -> %d" % [att1, int(dir.get("clash_attempt"))])
	# stand on debris A's footprint for its hit, then step clear for B and C
	var base := (dir.get("events") as Array).size()
	await _until(func() -> bool: return _since(base).has("debris:A:warn"), 600)
	var a: Vector3 = dir.call("debris_position", "A")
	_protect(false)
	await _put(a)
	var cmb: Node = player.get_node("combat")
	var hp0 := float(cmb.get("hp"))
	var mx := float(cmb.get("max_hp"))
	await _until(func() -> bool:
		var e := _since(base)
		return e.has("debris:A:hit") or e.has("debris:A:miss"), 600)
	var hp1 := float(cmb.get("hp"))
	await _put(fire + Vector3(1.5, 0, 0))
	await _until(func() -> bool: return str(dir.get("clash_phase")) == "await_shelter", 900)
	_protect(true)
	var hits := int(dir.get("debris_hits"))
	_check(absf((hp0 - hp1) - mx * 0.1) < 0.6 and hits == 1, "a debris hit takes 10% of maximum health once; standing clear of B and C takes none",
		"%.1f -> %.1f of %.1f, registered hits %d (hp before the reload %.1f)" % [hp0, hp1, mx, hits, hp_before])
	# no more debris after 18 s: wait outside, then enter, leave during the hold (reset), enter again
	var n_ev := (dir.get("events") as Array).size()
	await _frames(240)
	var later: Array = (dir.get("events") as Array).slice(n_ev)
	var no_more := true
	for e: Variant in later:
		if str(e).begins_with("debris:"):
			no_more = false
	var waited := str(dir.get("clash_phase")) == "await_shelter"
	var safe: Vector3 = staging.get("shelter_centre")
	await _put(Vector3(safe.x, safe.y - 1.5, safe.z))
	await _until(func() -> bool: return str(dir.get("clash_phase")) == "final_hold", 60)
	await _frames(30)
	var held := float(dir.get("hold_t"))
	await _put(fire + Vector3(1.5, 0, 0))
	await _frames(5)
	var reset := str(dir.get("clash_phase")) == "await_shelter" and float(dir.get("hold_t")) == 0.0
	var ok3 := _check(no_more and waited and held > 0.5 and reset, "after the passes no more debris falls; the wait is unbounded and leaving the shelter resets only the 4 s hold",
		"no new debris %s, waiting %s, held %.2f s then reset %s" % [no_more, waited, held, reset])
	_case("OPEN_EXTRA_03", "pass" if ok3 else "fail", "Stayed outside 4 s (sim) after the passes: no new debris events, phase await_shelter; entered (hold %.2f s), left: hold reset to 0, phase await_shelter. No forced death." % held)
	await _put(Vector3(safe.x, safe.y - 1.5, safe.z))
	await _until(func() -> bool: return _beat() == "OPEN09", 600)
	await _frames(4)
	var enc: Dictionary = ((camp.call("section", "encounter") as Dictionary).get("OPEN_ENCOUNTER_CLASH", {}) as Dictionary)
	var ok8 := _check(_beat() == "OPEN09" and _flag("clash_shelter_reached") and str(enc.get("phase", "")) == "done" and bool(enc.get("final_shelter_hold", false))
		and str((camp.get("state") as Dictionary).get("time_segment", "")) == "dawn", "OPEN08 the 4 s shelter hold commits the clash once and the camp wakes at dawn", "enc %s" % str(enc))
	_case("OPEN_TEST06", "partial" if ok8 else "fail", "warrior_orange body only: the warned footprints, a clear 3 m corridor and the shelter %.1f m from the hearth gave a route with no ability used (teleported moves, clocks at %.0fx). Other body sizes not run." % [_flat(fire, _canon("OPEN_CLASH_SAFE")), SPEED])
	_case("OPEN_TEST07", "not_run", "Death during the clash was not exercised here (the grave path is covered by the defeat job, not in this playthrough).")
	_case("OPEN_EXTRA_16", "not_runnable", "Stand-in copies spawned and stayed non-targets (%d combat targets under the director); motion, materials and cues at game camera distance need a play session with the approved creatures." % targets)
	# OPEN09: dawn, the owned pack (no second kit), MQ01 rewards
	var copper0 := int(root.get_node("Economy").call("copper", uid))
	var sup := _use("OPEN_CAMP_SUPPLIES")
	await _near(sup, Vector3(1.2, 0, 0))
	await _act(sup)
	await _frames(4)
	# 2026-10-23: MQ01 ends on an object, so its reward choice opens by itself; _act answers "Decide later" (the
	# full-bag claim is tested at OPEN10)
	_check(reward_offers >= 1, "MQ01's reward choice opens by itself when the quest ends on an object", "offers %d" % reward_offers)
	var copper1 := int(root.get_node("Economy").call("copper", uid))
	_check(_beat() == "OPEN10" and copper1 - copper0 == 12000 and _count("EQ_01_LONGSWORD") == 1 and _flag("pack_recovered") and _flag("dawn_inspected")
		and (qr.call("pending_equipment") as Dictionary).size() == 1, "OPEN09 the recovered pack ends MQ01: 12,000 copper, one pending C/T1 equipment choice, no second kit",
		"copper %d -> %d, pending %d" % [copper0, copper1, (qr.call("pending_equipment") as Dictionary).size()])


func _road() -> void:
	# OPEN10: Bartle at the wagon bend
	var bartle := _npc("NPC001")
	await _until(func() -> bool: return bartle != null and int(bartle.get("station")) == 0, 120)
	await _near(bartle, Vector3(0.0, 0.0, 1.4))
	await _frames(10)
	await _act(bartle)
	_check(_beat() == "OPEN11" and _flag("bartle_offer_accepted"), "OPEN10 Bartle's offer is accepted at the wagon bay", "beat %s" % _beat())
	# OPEN11: the three scavengers (one, then two after the regroup)
	var ed: Node = root.get_node("Drops").call("encounters")
	var road := _canon("SITE_OPEN_ROAD")
	await _put(road + Vector3(-3.0, 0.0, -2.0))
	var a_live := await _until(func() -> bool: return ed.call("live_node", "OPEN_SCAVENGER_A") != null, 600)
	var b_early := ed.call("live_node", "OPEN_SCAVENGER_B") != null
	_check(a_live and not b_early, "OPEN11 the first scavenger comes alone", "A %s, B early %s" % [a_live, b_early])
	if a_live:
		(ed.call("live_node", "OPEN_SCAVENGER_A") as Node).call("take_hit", {"amount": 9999.0, "source": player})
	var pair := await _until(func() -> bool: return ed.call("live_node", "OPEN_SCAVENGER_B") != null and ed.call("live_node", "OPEN_SCAVENGER_C") != null, 900)
	if pair:
		(ed.call("live_node", "OPEN_SCAVENGER_B") as Node).call("take_hit", {"amount": 9999.0, "source": player})
		var c := ed.call("live_node", "OPEN_SCAVENGER_C") as Node
		c.call("take_hit", {"amount": float(c.get("hp")) - float(c.get("max_hp")) * 0.15, "source": player})
	await _until(func() -> bool: return _beat() == "OPEN12", 300)
	# Workaround while B4's EncounterDirector.live_node still tests `n is Node3D` before is_instance_valid: the first freed
	# corpse would break a --debug run, so the resolved bodies are despawned now. Once B4 reorders that check, the
	# workaround switches itself off and the real corpse and retreat lifetimes run.
	var ed_src := FileAccess.get_file_as_string("res://scripts/campaign/encounter_director.gd")
	if ed_src.contains("n is Node3D and is_instance_valid(n)"):
		_info("EncounterDirector.live_node still checks `is` before is_instance_valid; resolved scavengers despawned (workaround)")
		ed.call("despawn_all")
	else:
		_info("EncounterDirector.live_node is fixed; corpses and the retreat keep their real lifetimes")
	var outs := "%s/%s/%s" % [ed.call("outcome", "OPEN_SCAVENGER_A"), ed.call("outcome", "OPEN_SCAVENGER_B"), ed.call("outcome", "OPEN_SCAVENGER_C")]
	var rk := func(id: String) -> bool: return bool(camp.call("has_receipt", str(camp.call("receipt_key", "kill:" + id))))
	_check(pair and _beat() == "OPEN12" and outs == "killed/killed/retreated" and rk.call("OPEN_SCAVENGER_A") and rk.call("OPEN_SCAVENGER_B") and not rk.call("OPEN_SCAVENGER_C"),
		"OPEN11 two defeats and one retreat resolve the approach; only the defeated pay kill XP", outs)
	_case("OPEN_TEST11", "not_runnable", "Wave order verified (A alone, then B and C after the regroup), but the members were struck with debug damage; a solo fight in starting gear needs a play session.")
	_case("OPEN_TEST12", "not_run", "Retry after defeating one member was not exercised.")
	# OPEN12: cargo into escrow with every bag slot full; the same cargo twice counts once
	var inv := root.get_node("Inventory")
	var rules: Dictionary = inv.get("rules")
	var saved_rules := rules.duplicate()
	var bag_n := (inv.call("bag", uid) as Array).size()
	rules["mode"] = "slots"
	rules["max_slots"] = bag_n
	var full := not bool(inv.call("fits", uid, "M_FORAGING_01", 1))
	var cargo_a := _use("OPEN_CARGO_A")
	await _near(cargo_a, Vector3(1.0, 0, 0))
	await _act(cargo_a)
	dir.call("use", "OPEN_CARGO_A", player)   # the same cargo event again
	await _frames(3)
	var cnt := int((qr.call("entry", "MQ02") as Dictionary).get("count", -1))
	var ok14 := _check(cnt == 1, "a repeated cargo interaction counts once", "count %d" % cnt)
	_case("OPEN_TEST14", "pass" if ok14 else "fail", "Cargo A used twice: MQ02 collect count %d (bounded 0..3), one escrow entry." % cnt)
	for id: String in ["OPEN_CARGO_B", "OPEN_CARGO_C"]:
		var cg := _use(id)
		await _near(cg, Vector3(1.0, 0, 0))
		await _act(cg)
	await _frames(3)
	var cargo: Dictionary = camp.call("section", "cargo")
	var esc := 0
	for id: String in ["OPEN_CARGO_A", "OPEN_CARGO_B", "OPEN_CARGO_C"]:
		if str((cargo.get(id, {}) as Dictionary).get("state", "")) == "escrow":
			esc += 1
	var ok13 := _check(full and _beat() == "OPEN13" and esc == 3 and (inv.call("bag", uid) as Array).size() == bag_n,
		"OPEN12 with every bag slot full, all three marked loads go into quest escrow", "full %s, escrow %d, beat %s" % [full, esc, _beat()])
	_case("OPEN_TEST13", "pass" if ok13 else "fail", "Bag rule set to slots with max = current cards (full: %s); A, B, C entered Campaign cargo escrow (%d), bag unchanged at %d cards, quest moved to %s." % [full, esc, bag_n, _beat()])
	# equipment choice with a full bag: the claim waits in pending_rewards
	var pend: Dictionary = qr.call("pending_equipment")
	var rec := str(pend.keys()[0]) if not pend.is_empty() else ""
	var item := str(((pend.get(rec, {}) as Dictionary).get("items", [""]) as Array)[0]) if rec != "" else ""
	var cl: Dictionary = qr.call("claim_equipment", rec, item) if rec != "" else {}
	var waiting: Dictionary = (camp.get("state") as Dictionary).get("pending_rewards", {})
	var ok17 := _check(bool(cl.get("ok", false)) and waiting.has(rec + ":equipment"), "claiming equipment with a full bag keeps it pending (no loss)", "%s -> %s" % [item, str(waiting.keys())])
	_case("OPEN_TEST17", "partial" if ok17 else "fail", "MQ01 choice %s claimed with a full bag: held in pending_rewards; currency and XP were granted once by the stage receipt. Reload with the pending claim and the later delivery when space frees were not run." % item)
	_case("OPEN_EXTRA_11", "not_run", "Only one of the final equipment options was claimed, once.")
	rules["mode"] = str(saved_rules.get("mode", "none"))
	rules["max_slots"] = int(saved_rules.get("max_slots", 60))
	# OPEN13: load order (food first)
	var bartle2 := _npc("NPC001")
	await _near(bartle2, Vector3(0.0, 0.0, 1.4))
	await _act(bartle2, ["food"])
	await _frames(4)
	cargo = camp.call("section", "cargo")
	var loaded := 0
	for id: String in ["OPEN_CARGO_A", "OPEN_CARGO_B", "OPEN_CARGO_C"]:
		if str((cargo.get(id, {}) as Dictionary).get("state", "")) == "loaded":
			loaded += 1
	var said := shown.has(str((dir.call("line", "OPEN13", "load:food") as Dictionary).get("line", "?")))
	var ok15 := _check(_beat() == "OPEN14" and _choice("OPEN13") == "food" and loaded == 3 and str(cargo.get("load_order", "")) == "food" and said,
		"OPEN13 food first: Bartle answers and all three loads go aboard", "loaded %d, line shown %s" % [loaded, said])
	_case("OPEN_TEST15", "partial" if ok15 else "fail", "The food-first choice ran (its line shown, all loads aboard, no food consumed). Lamps and fittings on fresh runs did not run.")


func _wagon() -> void:
	var w := sp.call("escort_actor", "OPEN_WAGON") as Node3D
	await _frames(3)
	_check(w != null and w.has_meta(&"director_owned"), "OPEN14 the director takes the wagon from the spawner")
	if w == null:
		return
	var leg_a := await _follow_wagon(w, "wagon:leg:1", 4000)
	var bartle := _npc("NPC001")
	var beside := bartle != null and bartle.global_position.distance_to(w.global_position) < 3.0
	_check(leg_a and int(((camp.call("section", "wagon") as Dictionary).get("leg", 0))) == 1 and str((camp.call("section", "wagon") as Dictionary).get("safe_bay_id", "")) == "OPEN_WAGON_BAY_A",
		"leg A ends at bay A and is saved (wagon leg 1, safe bay A)", "Bartle beside the wagon %s" % beside)
	# checkpoint 3: reload during leg B
	await _frames(240)
	var mid := w.global_position
	var bay_a := _canon("OPEN_WAGON_BAY_A")
	if await _reload("during wagon leg B"):
		await _frames(20)
		var legs := 0
		for e: Variant in dir.get("events"):
			if str(e) == "wagon:leg:1":
				legs += 1
		var ok16 := _check(_flat(w.global_position, bay_a) < 4.0 and int(dir.get("wagon_leg")) == 1 and legs == 1 and _beat() == "OPEN14",
			"a reload during leg B returns the wagon to bay A without replaying leg A", "was %.0f m past bay A, now %.1f m from it" % [_flat(mid, bay_a), _flat(w.global_position, bay_a)])
		_case("OPEN_TEST16", "partial" if ok16 else "fail", "Reload during leg B: wagon back at its last safe bay (A), leg A not replayed, player not blocked. Reload during leg A did not run.")
	var leg_b := await _follow_wagon(w, "wagon:leg:2", 4000)
	await _until(func() -> bool: return _beat() == "OPEN15", 120)
	_check(leg_b and _beat() == "OPEN15" and _flag("wagon_leg_a_done") and _flag("wagon_leg_b_done") and not w.has_meta(&"director_owned"),
		"OPEN14 both legs finish at bay B (the trading-yard entrance) and the wagon goes back to the spawner", "beat %s" % _beat())
	_case("OPEN_EXTRA_12", "not_run", "The wagon was never blocked in this run, so Regroup was not exercised.")


## Keeps the player 6 m behind the wagon until the director logs `target_event` (false on timeout).
func _follow_wagon(w: Node3D, target_event: String, max_frames: int) -> bool:
	for i: int in max_frames:
		if i % 6 == 0:
			var fwd := Vector3(sin(w.rotation.y), 0.0, cos(w.rotation.y))
			var at := w.global_position - fwd * 6.0
			player.global_position = Vector3(at.x, _ground(at.x, at.z, w.global_position.y) + 0.15, at.z)
			player.velocity = Vector3.ZERO
		await process_frame
		if (dir.get("events") as Array).has(target_event):
			return true
	return false


func _town() -> void:
	# OPEN15: the trading yard, canopy first, market after
	var town := _canon("SITE_OPEN_TOWN")
	await _put(town + Vector3(-6.0, 0.0, -4.0))
	await _until(func() -> bool: return _beat() == "OPEN16", 120)
	await _until(func() -> bool: return _choice("arrival_cursor") == "market", 600)
	_check(_beat() == "OPEN16" and _flag("ford_arrived") and _choice("arrival_cursor") == "market" and str((camp.get("state") as Dictionary).get("time_segment", "")) == "town_evening",
		"OPEN15 entering the trading yard: arrival cursor canopy then market", "beat %s" % _beat())
	# OPEN16: Ketta, then Elda (the brief road report)
	var ketta := _npc("NPC003")
	await _near(ketta, Vector3(0.0, 0.0, 1.4))
	await _act(ketta)
	var elda := _npc("NPC004")
	await _near(elda, Vector3(0.0, 0.0, 1.4))
	await _act(elda, ["brief"])
	await _frames(4)
	_check(_beat() == "OPEN17" and _flag("ketta_met") and _flag("inn_invitation_received") and _choice("OPEN16_clash") == "brief",
		"OPEN16 Ketta's wheel exchange and Elda's brief road report lead to the inn invitation", "beat %s, report %s" % [_beat(), _choice("OPEN16_clash")])
	# OPEN17: up the stair to the bed; the bed offers the brief toast first, then rest
	var bed := _use("OPEN_INN_BED")
	var bedp: Vector3 = (ford.get("spots") as Dictionary)["OPEN_INN_BED"]
	await _put(bedp + Vector3(1.2, 0.0, 0.0), false)
	await _phys(20)
	var upstairs := player.is_on_floor() and absf(player.global_position.y - bedp.y) < 0.2
	_check(upstairs, "the player stands on the inn's upper floor beside the bed", str(player.global_position))
	player.get_node("combat").set("hp", float(player.get_node("combat").get("max_hp")) * 0.5)
	await _act(bed, ["rest"])
	await _frames(6)
	var cmb: Node = player.get_node("combat")
	var st: Dictionary = camp.get("state")
	var ok17 := _check(_flag("toast_seen") and _flag("first_inn_rest") and _flag("opening_slice_complete") and _flag("MQ02_06_complete") and _flag("mq03_offered")
		and str(st.get("time_segment", "")) == "town_morning" and absf(float(cmb.get("hp")) - float(cmb.get("max_hp"))) < 0.5,
		"OPEN17 the brief toast, the bed and a saved ordinary town morning (health restored)", "toast %s (%s), segment %s, hp %.0f/%.0f" % [_flag("toast_seen"), _choice("toast_route"), str(st.get("time_segment", "")), float(cmb.get("hp")), float(cmb.get("max_hp"))])
	_case("OPEN_EXTRA_14", "pass" if ok17 else "fail", "Bed used before any optional town talk or supper: the brief toast path ran, the town morning and the MQ03 hook persisted, no fee or profession step.")


func _totals_and_morning_reload() -> void:
	# OPEN_TEST18: twelve stage receipts carry exactly 774 and 2044 class XP (and 12,000 + 16,000 copper)
	var rc: Dictionary = (camp.get("state") as Dictionary).get("receipts", {})
	var sums := [0, 0, 0, 0]
	for rid: String in MQ01 + MQ02:
		var r: Dictionary = rc.get(str(camp.call("receipt_key", rid)), {})
		var i := 0 if MQ01.has(rid) else 2
		sums[i] += int(r.get("class_xp", 0))
		sums[i + 1] += int(r.get("copper", 0))
	var ok_sums := _check(sums == [774, 12000, 2044, 16000], "the stage receipts total exactly MQ01 774 XP / 12,000 copper and MQ02 2,044 XP / 16,000 copper", str(sums))
	# ... and no other class XP: every class XP point of the run sits in a stage receipt or a kill receipt, no whole-quest
	# (MQ01 / MQ02) receipt exists, and the character's class XP total equals those receipts (combat XP kept separate).
	var stage_keys: Array[String] = []
	for rid: String in MQ01 + MQ02:
		stage_keys.append(str(camp.call("receipt_key", rid)))
	var kill_xp := 0
	var all_xp := 0
	var stray: Array[String] = []
	var quest_level: Array[String] = []
	for k: Variant in rc:
		var key := str(k)
		var r: Dictionary = rc[k] if rc[k] is Dictionary else {}
		var xp := int(r.get("class_xp", 0)) + int(r.get("class_xp_floor", 0))
		all_xp += xp
		if key.ends_with(":MQ01") or key.ends_with(":MQ02"):
			quest_level.append(key)
		if xp <= 0 or stage_keys.has(key):
			continue
		if key.contains(":kill:"):
			kill_xp += xp
		else:
			stray.append("%s=%d" % [key, xp])
	var total := int(camp.call("class_xp_total"))
	var ok_sep := _check(quest_level.is_empty() and stray.is_empty() and kill_xp > 0 and total == all_xp and total == sums[0] + sums[2] + kill_xp,
		"no whole-quest XP: class XP total = the stage receipts + the scavenger kill receipts, nothing else",
		"total %d, stage %d, kill %d, all receipts %d, quest-level %s, other %s" % [total, sums[0] + sums[2], kill_xp, all_xp, str(quest_level), str(stray)])
	var ok18 := ok_sums and ok_sep
	_case("OPEN_TEST18", "pass" if ok18 else "fail", "Stage receipts: MQ01 %d XP %d copper, MQ02 %d XP %d copper. Class XP total %d = stage %d + kill receipts %d; quest-level receipts %s; other XP receipts %s." % [sums[0], sums[1], sums[2], sums[3], total, sums[0] + sums[2], kill_xp, str(quest_level), str(stray)])
	# checkpoint 4: reload the morning, revisit Dena
	var mq3_before := str(qr.call("quest_status", "MQ03"))
	if await _reload("at the town morning"):
		var st: Dictionary = camp.get("state")
		var e3: Dictionary = qr.call("entry", "MQ03")
		var dena_ids: Array[String] = ["NPC323"]
		var talk: Dictionary = runner.call("build_talk", dena_ids)
		var texts: Array[String] = []
		for s: Variant in talk.get("steps", []):
			texts.append(str((s as Dictionary).get("text", "")))
		var toast := str((dir.call("line", "OPEN17", "toast") as Dictionary).get("line", "?"))
		var ok21 := _check(str(st.get("time_segment", "")) == "town_morning" and _flag("opening_slice_complete") and str(qr.call("quest_status", "MQ03")) != "complete"
			and int(e3.get("step", -1)) == 0 and int(e3.get("count", -1)) == 0 and not texts.has(toast),
			"after the morning reload: an ordinary town morning, MQ03 next and untouched, Dena does not replay the toast", "MQ03 %s -> %s, step %d, Dena says %s" % [mq3_before, str(qr.call("quest_status", "MQ03")), int(e3.get("step", -1)), str(texts)])
		_case("OPEN_TEST21", "partial" if ok21 else "fail", "Slept, saved, reloaded the checkpoint in the running game (not a process restart); morning state, MQ03 at step 0 (QuestRunner shows main quests as active, there is no main-quest offer state: see the C1 report), Dena's talk has no toast.")
		var e: Dictionary = ((camp.call("section", "encounters") as Dictionary).get("OPEN_SCAVENGER_C", {}) as Dictionary)
		var okx := _check(str(e.get("state", "")) == "retreated" and not bool(camp.call("has_receipt", str(camp.call("receipt_key", "kill:OPEN_SCAVENGER_C")))),
			"the retreated scavenger stays resolved across reloads with no loot or kill XP", str(e))
		_case("OPEN_EXTRA_10", "partial" if okx else "fail", "C retreated at 15% health: resolved, no kill receipt, still resolved after three reloads. 'Other unresolved members remain fightable' did not apply (both others were already defeated).")
		_check(int(dir.call("visible_world_trees")) == 0, "the World Tree is still concealed at the town morning")


func _record_static_cases() -> void:
	var notes := {
		"OPEN_TEST01": "not_run|Covered by the campaign_profile and watchdog_start jobs, not by this playthrough.",
		"OPEN_TEST09": "not_runnable|Click, Tab and camera-turn targeting needs a play session (hud_targeting job covers parts).",
		"OPEN_TEST10": "not_run|Main slots 11 and 12 are the HUD job's scope.",
		"OPEN_TEST19": "not_run|The public bench here only explains itself; REC_ASSEMBLY_01 belongs to the professions job.",
		"OPEN_TEST20": "not_run|The personal workbench preview belongs to the professions job.",
		"OPEN_TEST22": "not_runnable|Menu interruption and focus recovery need a play session.",
		"OPEN_TEST23": "not_run|Disk failure and backup recovery are the save jobs' scope.",
		"OPEN_TEST24": "not_applicable|Solo-only candidate: co-op is not implemented.",
		"OPEN_EXTRA_01": "not_run|Process termination between two beats was not exercised.",
		"OPEN_EXTRA_02": "not_runnable|A modal menu before Rest until evening needs a play session (the director defers the start while a menu or conversation is open).",
		"OPEN_EXTRA_05": "not_run|Spending the food before camp (cache route) did not run.",
		"OPEN_EXTRA_06": "not_run|Warrior ability cadence is the class_combat job's scope.",
		"OPEN_EXTRA_07": "not_run|Shield Turn is the class_combat job's scope.",
		"OPEN_EXTRA_08": "not_run|Iron Guard facing is the class_combat job's scope.",
		"OPEN_EXTRA_09": "not_run|Rank investment is the class_combat / HUD jobs' scope.",
		"OPEN_EXTRA_13": "not_run|Grave rest is the defeat job's scope.",
		"OPEN_EXTRA_15": "not_run|Covered by the campaign_profile job, not by this playthrough.",
		"OPEN_EXTRA_17": "not_runnable|HUD tabs and unimplemented actions need a play session.",
		"OPEN_EXTRA_18": "not_run|Interrupted reward writes were not exercised."}
	for k: String in notes.keys():
		if not cases.has(k):
			var parts := str(notes[k]).split("|")
			_case(k, parts[0], parts[1])


func _end() -> void:
	await _frames(2)
	var camp_n := root.get_node_or_null("Campaign")
	if camp_n and bool(camp_n.call("is_active")):
		camp_n.call("leave_profile")
	_check(catcher.ours.is_empty(), "no script errors or warnings from the opening director, ford, staging, homestead or this test", " / ".join(catcher.ours).left(1200))
	var ids := cases.keys()
	ids.sort()
	var out: Array = []
	for id: Variant in ids:
		var c: Dictionary = cases[id]
		out.append(c)
		print("OPENING CASE %s  %s  ran=%s  %s" % [str(id), str(c["status"]), str(c["ran"]), str(c["evidence"])])
	var doc := {"suite_job": "opening", "test": "res://tests/campaign/test_opening_playthrough.gd", "class": "CL01", "body": "warrior_orange",
		"mode": "solo", "headless": true, "playthrough_failures": fails, "cases": out}
	var f := FileAccess.open(RESULTS, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(doc, " "))
		f.close()
	print("OPENING RESULTS_JSON " + JSON.stringify(doc))
	print("OPENING RESULT %s  (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
