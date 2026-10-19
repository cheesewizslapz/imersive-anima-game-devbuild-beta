extends SceneTree
## Skills and combat audit test (skills audit helper, Oct 13, 2026). Runs every ability of data/abilities/abilities.json,
## every projectile, the guard / combo / heavy / special / roll moves, the combat skill effects and the data's own
## consistency, in the hub with a scratch roster. Caught: Stone Guard dropped after one frame, a refused roll or move was
## counted as used, every gather node shared one seed.
##   godot --headless --debug --fixed-fps 60 --path <proj> --script res://tests/test_skills_combat_audit.gd
const SCENE := "res://scenes/hub/hub_main.tscn"
const DIR := "user://skills_audit_test"
var fails := 0
var ads: Node
var player: CharacterBody3D
var sk: Node
var comb: Node
var reg: Node


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("SKAUDIT %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _frames(n: int) -> void:
	for _i in n * maxi(roundi(Engine.physics_ticks_per_second / 60.0), 1):
		await physics_frame


func _land_at(p: Vector3) -> void:
	var god := player.get_node("god_mode")
	if not bool(god.get("flying")):
		god.call("set_flying", true)
	player.global_position = p + Vector3.UP * 0.5
	await _frames(2)
	god.call("set_flying", false)
	await _frames(45)


func _clear_side(t: Node3D, dist: float) -> Vector3:
	var c := Vector3.ZERO
	var n := 0
	for o: Node in get_nodes_in_group(&"combat_target"):
		if o != t and (o as Node3D).global_position.distance_to(t.global_position) < 60.0:
			c += (o as Node3D).global_position
			n += 1
	var dir := Vector3(0, 0, 1)
	if n > 0:
		dir = t.global_position - c / n
		dir.y = 0.0
		dir = dir.normalized() if dir.length() > 0.1 else Vector3(0, 0, 1)
	return t.global_position + dir * dist


func _face(t: Node3D) -> void:
	player.look_at(Vector3(t.global_position.x, player.global_position.y, t.global_position.z), Vector3.UP)


## Waits until the combat node has no move running (or `max_f` frames pass).
func _idle(max_f: int = 400) -> void:
	for _i in max_f:
		if str(comb.get("move_id")) == "":
			return
		await _frames(1)


func _run() -> void:
	await process_frame
	root.get_node("Settings").call("set_v", "show_test_bodies", true)
	var roster := root.get_node("CharacterRoster")
	var inv := root.get_node("Inventory")
	ads = root.get_node("AdventureSkills")
	var saves := root.get_node("SaveManager")
	reg = root.get_node("SettingsRegistry")
	var gd := ProjectSettings.globalize_path(DIR)
	DirAccess.make_dir_recursive_absolute(gd + "/saves")
	roster.set("path", DIR + "/roster.json")
	roster.call("load_roster")
	inv.set("path", DIR + "/inventory.json")
	inv.set("bags", {})
	saves.set("save_dir", DIR + "/saves/")
	saves.set("autosave_enabled", false)
	root.get_node("GamePhotos").set("folder_override", gd + "/photos/")
	reg.call("set_value", "adventure_xp_mult", "10")
	reg.call("set_value", "auto_loot_walk", false)
	reg.call("set_value", "auto_bar_switch", false)
	reg.call("set_value", "adventure_combat", true)

	# --- the data's own consistency (no scene needed) -------------------------------------------------------------------
	var skill_ids: Array = ads.get("skill_ids")
	var projs: Dictionary = ads.get("projectiles")
	var bad: Array = []
	for a: Dictionary in ads.call("ability_list"):
		var id := str(a["id"])
		if not skill_ids.has(str(a.get("skill", ""))):
			bad.append(id + ": unknown skill")
		if int(a.get("unlock_level", 1)) < 1 or int(a.get("unlock_level", 1)) > int(ads.call("max_level")):
			bad.append(id + ": unlock level out of range")
		var icon := str(a.get("icon", ""))
		if icon == "" or not ResourceLoader.exists(icon):
			bad.append(id + ": icon missing")
		var does: Dictionary = a.get("does", {})
		if str(does.get("kind", "")) == "projectile" and not projs.has(str(does.get("projectile", ""))):
			bad.append(id + ": unknown projectile")
		if not ["move", "projectile", "gather", "later"].has(str(does.get("kind", ""))):
			bad.append(id + ": unknown does.kind")
	_check(bad.is_empty(), "every ability has a real skill, icon, unlock level and projectile", str(bad))
	var bar_bad: Array = []
	for bs: Dictionary in ads.get("abilities_data").get("bar_sets", []):
		for s: Variant in bs.get("slots", []):
			if str(s) != "" and (ads.call("ability", str(s)) as Dictionary).is_empty():
				bar_bad.append(str(s))
	_check(bar_bad.is_empty(), "every default bar slot names a real ability", str(bar_bad))
	var prev := -1
	var mono := true
	for lv: int in range(1, 100):
		var x := int(ads.call("xp_for_level", lv))
		mono = mono and x > prev
		prev = x
	_check(mono, "the XP table rises at every level 1-99")
	var later: Array = []
	for a: Dictionary in ads.call("ability_list"):
		if str((a.get("does", {}) as Dictionary).get("kind", "")) == "later":
			later.append(str(a["id"]))
	print("SKAUDIT info: abilities still marked 'later' (no move yet): ", later)

	# --- the combat skill effects as numbers ------------------------------------------------------------------------------
	for s: String in ["attack", "strength", "defence", "magic", "ranged"]:
		ads.call("set_level", s, 1)
	_check(is_equal_approx(float(ads.call("damage_taken_mult")), 1.0) and is_equal_approx(float(ads.call("melee_damage_mult", 0.0)), 1.0), "level 1 combat skills change nothing")
	for s: String in ["attack", "strength", "defence", "magic", "ranged"]:
		ads.call("set_level", s, 99)
	var taken := float(ads.call("damage_taken_mult"))
	var clean := float(ads.call("melee_damage_mult", 0.0))
	var glance := float(ads.call("melee_damage_mult", 0.995))
	var eff: Dictionary = ads.get("effects")
	_check(is_equal_approx(taken, maxf(1.0 - float(eff["taken_per_defence_level"]) * 98.0, float(eff["taken_min_mult"]))), "defence 99 lowers damage taken by the data's number", "%.3f" % taken)
	_check(is_equal_approx(clean, 1.0 + float(eff["damage_per_strength_level"]) * 98.0) and is_equal_approx(glance, clean * float((eff["accuracy"] as Dictionary)["glance_mult"])), "strength 99 raises damage; a glancing roll halves it", "%.3f / %.3f" % [clean, glance])
	reg.call("set_value", "adventure_combat", false)
	_check(is_equal_approx(float(ads.call("damage_taken_mult")), 1.0) and is_equal_approx(float(ads.call("melee_damage_mult", 0.995)), 1.0) and is_equal_approx(float(ads.call("projectile_damage_mult", "magic")), 1.0), "the 'affect combat' setting off turns all three effects off")
	reg.call("set_value", "adventure_combat", true)

	# --- the hub ------------------------------------------------------------------------------------------------------------
	var hub: Node3D = (load(SCENE) as PackedScene).instantiate()
	hub.set_meta(&"flora_density", 0.25)
	root.add_child(hub)
	current_scene = hub
	player = get_first_node_in_group(&"player") as CharacterBody3D
	await _frames(90)
	sk = player.get_node_or_null(^"skills")
	comb = player.get_node_or_null(^"combat")
	_check(sk != null and comb != null, "the player has skills and combat nodes")
	if sk == null or comb == null:
		print("SKAUDIT failures: %d" % (fails + 1))
		print("SKAUDIT RESULT FAIL")
		quit(1)
		return

	# gather nodes: separate seeds (before the fix every node of a kind rolled the same number of actions)
	var by_kind: Dictionary = {}
	for n: Node in get_nodes_in_group(&"gather_node"):
		var l: Array = (n.get("def") as Dictionary).get("logs", [1, 1])
		if int(l[l.size() - 1]) > int(l[0]):
			var k := str(n.get("kind"))
			if not by_kind.has(k):
				by_kind[k] = {}
			(by_kind[k] as Dictionary)[int(n.get("left"))] = true
	var varied := false
	for k: String in by_kind:
		varied = varied or (by_kind[k] as Dictionary).size() > 1
	_check(varied, "nodes of one kind do not all start with the same number of actions", str(by_kind))
	var tree: Node3D = null
	for n: Node in get_nodes_in_group(&"gather_node"):
		if str(n.get("skill")) == "woodcutting" and bool(n.get("is_depleted")) == false:
			tree = n as Node3D
			break
	if tree:
		tree.set("left", 1)
		var used := bool(tree.call("harvest", player.global_position))
		_check(used and bool(tree.get("is_depleted")), "harvest(from where the chopper stands) uses the node up", str(tree.name))

	# a sparring target to fight
	var dummy: Node3D = null
	for t: Node in get_nodes_in_group(&"combat_target"):
		if str(t.get("section_name")) == "dummy":
			dummy = t as Node3D
			break
	if dummy == null:
		for t: Node in get_nodes_in_group(&"combat_target"):
			dummy = t as Node3D
			break
	_check(dummy != null, "a sparring target exists")
	if dummy == null:
		print("SKAUDIT failures: %d" % fails)
		print("SKAUDIT RESULT FAIL")
		quit(1)
		return
	# the hub picks its own active character, so the levels are set now, for that one
	for s: String in ["attack", "strength", "defence", "magic", "ranged"]:
		ads.call("set_level", s, 99)
	var rec: Dictionary = comb.get("record")
	var mv: Dictionary = rec.get("moves", {})
	await _land_at(_clear_side(dummy, 2.2))
	_face(dummy)
	await _frames(5)

	# --- later abilities are refused, quietly ----------------------------------------------------------------------------
	var later_ok := true
	for id: String in later:
		later_ok = later_ok and not bool(sk.call("run_ability", id)) and not bool(ads.call("set_slot", 0, 9, {"kind": "ability", "id": id}))
	_check(later_ok, "abilities with no move yet refuse to run and to sit on the bar", str(later))

	# --- Stone Guard holds the guard ---------------------------------------------------------------------------------------
	var g_ok := bool(sk.call("run_ability", "stone_guard"))
	await _frames(2)
	var up_early := bool(comb.get("guarding"))
	await _frames(30)
	var up_half := bool(comb.get("guarding"))
	var hp0 := float(comb.get("hp"))
	comb.call("take_hit", {"amount": 100.0, "kind": "light", "dir": Vector3.ZERO, "knockback": 0.0, "stagger": 0.0})
	var lost := hp0 - float(comb.get("hp"))
	var want := 100.0 * float((rec.get("stats", {}) as Dictionary).get("guard_taken", 0.3)) * float(ads.call("damage_taken_mult"))
	await _frames(100)
	var up_late := bool(comb.get("guarding"))
	_check(g_ok and up_early and up_half, "Stone Guard keeps the guard up for its time (a frame, then half a second later)", "ran %s, 2 frames %s, 0.5 s %s" % [g_ok, up_early, up_half])
	_check(absf(lost - want) < 0.5, "a hit during Stone Guard costs guard_taken x the defence number", "lost %.1f, expected %.1f" % [lost, want])
	_check(not up_late, "Stone Guard lets go after its 1.5 s")
	_check(not bool(sk.call("run_ability", "stone_guard")) and str(sk.call("blocked_reason", "stone_guard")) == "cooldown", "Stone Guard has its 6 s cooldown")

	# --- Storm Combo: three hits in a row ---------------------------------------------------------------------------------
	await _idle()
	var h0 := int(comb.get("hits_landed"))
	var starts := 0
	var last_id := ""
	var c_ok := bool(sk.call("run_ability", "storm_combo"))
	for _i in 200:
		await _frames(1)
		var mid := str(comb.get("move_id"))
		if mid != "" and mid != last_id:
			starts += 1
		last_id = mid
	_check(c_ok and starts >= 3, "Storm Combo swings three times", "%d swings, %d hits landed" % [starts, int(comb.get("hits_landed")) - h0])
	await _idle()

	# --- heavy, special, roll -----------------------------------------------------------------------------------------------
	_face(dummy)
	var e_ok := bool(sk.call("run_ability", "earth_breaker"))
	await _frames(3)
	_check(e_ok and str(comb.get("move_id")) == str(mv.get("heavy", "?")), "Earth Breaker starts the heavy move", str(comb.get("move_id")))
	await _idle()
	await _frames(70)
	var a_ok := bool(sk.call("run_ability", "aura_burst"))
	await _frames(3)
	_check(a_ok and str(comb.get("move_id")) == str(mv.get("special", "?")), "Aura Burst starts the special move", str(comb.get("move_id")))
	await _idle()
	_check(not bool(sk.call("run_ability", "aura_burst")) and str(sk.call("blocked_reason", "aura_burst")) == "cooldown", "Aura Burst waits for the special's cooldown")
	await _frames(20)
	var r_ok := bool(sk.call("run_ability", "blink_roll"))
	await _frames(3)
	_check(r_ok and str(comb.get("move_id")) == str(mv.get("roll", "roll")), "Blink Roll starts the roll", str(comb.get("move_id")))
	await _idle()
	# a refused move is not counted as used (a heavy swing is running; Blink Roll must say no and not burn anything)
	await _frames(40)
	comb.call("heavy")
	await _frames(3)
	var before_last := str(sk.get("last_ability"))
	var refused := not bool(sk.call("run_ability", "aura_burst"))
	_check(refused and str(sk.get("last_ability")) == before_last, "a special pressed during a heavy swing is refused and not counted as used")
	await _idle()
	await _frames(40)

	# --- every projectile ability hits and pays XP --------------------------------------------------------------------------
	var shots: Array = [["tide_bolt", "magic"], ["lotus_bloom", "magic"], ["wind_shot", "ranged"], ["thorn_throw", "ranged"]]
	for pair: Array in shots:
		var id := str(pair[0])
		var skill := str(pair[1])
		await _land_at(_clear_side(dummy, 12.0))
		sk.call("set_target", dummy)
		var x0 := float(ads.call("xp", skill))
		var ok := bool(sk.call("run_ability", id))
		var why := str(sk.call("blocked_reason", id))
		var pr: Node3D = (sk.get("fired") as Array).back() if ok else null
		var res := {"what": "", "hit": false, "dmg": -1.0}
		if pr != null:
			# read the result at the moment of impact (the shot frees itself soon after)
			pr.connect("impacted", func(what: String, _at: Vector3) -> void:
				res["what"] = what
				if what == "world":
					var q := PhysicsRayQueryParameters3D.create(pr.get("launch_point"), _at + (_at - (pr.get("launch_point") as Vector3)).normalized() * 0.3, 1)
					var wh := player.get_world_3d().direct_space_state.intersect_ray(q)
					print("SKAUDIT debug %s hit the world at %s from %s (dummy at %s): %s" % [id, str(_at), str(pr.get("launch_point")), str(dummy.global_position), str(wh.get("collider")) + " " + str((wh.get("collider") as Node).get_path()) if not wh.is_empty() and wh.get("collider") is Node else str(wh)])
				res["hit"] = pr.get("hit_target") == dummy
				res["dmg"] = float(pr.get("damage_dealt")))
		await _frames(90)
		var pd: Dictionary = projs.get(str((ads.call("ability", id) as Dictionary)["does"]["projectile"]), {})
		var want_dmg := float(pd.get("damage", 0.0)) * float(ads.call("projectile_damage_mult", skill))
		_check(ok and bool(res["hit"]) and float(ads.call("xp", skill)) > x0 and absf(float(res["dmg"]) - want_dmg) < 0.01, "%s fires, hits the target, pays %s XP and deals data damage x level bonus" % [id, skill], "ran %s (%s), ended %s, dmg %.2f want %.2f, xp +%.0f" % [ok, why, str(res["what"]), float(res["dmg"]), want_dmg, float(ads.call("xp", skill)) - x0])
		sk.call("clear_target")

	# --- the whole bar still survives a save record round trip -----------------------------------------------------------------
	var snap: Dictionary = ads.call("save_state")
	ads.call("set_slot", 1, 6, {"kind": "ability", "id": "stone_guard"})
	ads.call("load_state", snap)
	var back: Variant = (ads.call("bar_slots", 1) as Array)[6]
	_check(back == null, "load_state puts the saved bars back (an edit made after the snapshot is gone)", str(back))

	print("SKAUDIT failures: %d" % fails)
	print("SKAUDIT RESULT %s" % ("PASS" if fails == 0 else "FAIL"))
	quit(0 if fails == 0 else 1)
