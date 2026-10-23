extends SceneTree
## Adventure skills test (skills helper, Oct 12, 2026). The hub at 25 % plants, a scratch roster, bag and saves.
## Checks: the Notify lanes (no overwrite, merging, queue order, the old Hud.flash callers); the XP table (levels 2, 10,
## 50, 92, 99) and the test multiplier; chopping a real hub tree (a log, XP, the tree falls and grows back), mining,
## foraging and fishing (a bite answered in time lands a fish, a missed one does not); the level requirement; the tool
## in the hand and back; combat XP to the chosen style; the magic bolt and the ranged shot hitting a
## training dummy (build-1-40 A1: the test stands its own on the old garage pad)
## for XP; the arc (a thrown shot rises and falls, a bolt barely drops, a shot stops at the ground); level-ups once per
## level; XP per character through a save and a load; O opens the Skills tab; right-click targets and left-drag still
## orbits; a left click on the target starts the loop and moving stops it; "Too far"; XBUTTON1 guards; Tab cycles;
## the ability bar (keys, cooldowns, drag, macro slots); the skill book (pages, locked rows, unlocks once); bar sets
## (Alt+1/2/3, kept after a reload, auto-switch); grab by target; the boss chest and its loot.
##   godot --headless --debug --fixed-fps 60 --path <proj> --script res://tests/test_adventure_skills.gd
const SCENE := "res://scenes/hub/hub_main.tscn"
const DIR := "user://adventure_test"
var fails := 0
var ads: Node
var notify: Node
var player: CharacterBody3D
var sk: Node
var g: Node
var inv: Node
var roster: Node


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("ADVSKILLS %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _frames(n: int) -> void:
	for _i in n * maxi(roundi(Engine.physics_ticks_per_second / 60.0), 1):
		await physics_frame


func _count(id: String) -> int:
	var n := 0
	for e: Dictionary in inv.call("bag"):
		if str(e["id"]) == id:
			n += int(e["count"])
	return n


func _node_of(kind: String) -> Node3D:
	for n: Node in get_nodes_in_group(&"gather_node"):
		if str(n.get("kind")) == kind and not bool(n.get("is_depleted")):
			return n as Node3D
	return null


## The node of a skill with the most room around it (so the right-click ray meets nothing else first).
func _isolated(skill: String) -> Node3D:
	var best: Node3D = null
	var best_gap := -1.0
	for n: Node in get_nodes_in_group(&"gather_node"):
		if str(n.get("skill")) != skill or int(n.get("level_needed")) > 1 or bool(n.get("is_depleted")):
			continue
		var gap := INF
		for m: Node in get_nodes_in_group(&"gather_node"):
			if m != n:
				gap = minf(gap, (m as Node3D).global_position.distance_to((n as Node3D).global_position))
		if gap > best_gap:
			best_gap = gap
			best = n as Node3D
	return best


## Lands the player at `p` (god mode holds a landing spot for a moment, so land first, then wait).
func _land_at(p: Vector3) -> void:
	var god := player.get_node("god_mode")
	if not bool(god.get("flying")):
		god.call("set_flying", true)
	player.global_position = p + Vector3.UP * 0.5
	await _frames(2)
	god.call("set_flying", false)
	await _frames(45)


## A spot `dist` m from `t` on the side away from the other combat targets (nothing in between).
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


## Stand next to a node (on its player side), flying so far-away ground does not matter.
func _stand_by(n: Node3D, dist: float = 1.2) -> void:
	var god := player.get_node("god_mode")
	if not bool(god.get("flying")):
		god.call("set_flying", true)
	var r := float(n.get("radius")) if n.get("radius") != null else 0.5
	var away := Vector3(1, 0, 0.3).normalized()
	var nearest: Node3D = null
	for m: Node in get_nodes_in_group(&"gather_node"):
		if m != n and (nearest == null or (m as Node3D).global_position.distance_to(n.global_position) < nearest.global_position.distance_to(n.global_position)):
			nearest = m as Node3D
	if nearest and nearest.global_position.distance_to(n.global_position) < 12.0:
		away = n.global_position - nearest.global_position   # stand on the far side from its nearest neighbour
		away.y = 0.0
		away = away.normalized()
	player.global_position = n.global_position + away * (r + dist)
	player.look_at(Vector3(n.global_position.x, player.global_position.y, n.global_position.z), Vector3.UP)
	player.set("_cam_yaw", 0.0)
	player.get("head").rotation.y = 0.0
	await _frames(2)


func _screen(p: Vector3) -> Vector2:
	var cam: Camera3D = player.call("active_camera")
	return cam.unproject_position(p)


func _click(button: MouseButton, at: Vector2) -> void:
	var down := InputEventMouseButton.new()
	down.button_index = button
	down.pressed = true
	down.position = at
	player.call("_unhandled_input", down)
	var up := InputEventMouseButton.new()
	up.button_index = button
	up.pressed = false
	up.position = at
	player.call("_unhandled_input", up)


func _action(name: String) -> void:
	var ev := InputEventAction.new()
	ev.action = name
	ev.pressed = true
	sk.call("_unhandled_input", ev)
	var up := InputEventAction.new()
	up.action = name
	up.pressed = false
	sk.call("_unhandled_input", up)


func _run() -> void:
	await process_frame
	root.get_node("Settings").call("set_v", "show_test_bodies", true)   # v4.0 (bugs40): these checks use the test bodies
	roster = root.get_node("CharacterRoster")
	inv = root.get_node("Inventory")
	ads = root.get_node("AdventureSkills")
	notify = root.get_node("Notify")
	var saves := root.get_node("SaveManager")
	var reg := root.get_node("SettingsRegistry")
	var gd := ProjectSettings.globalize_path(DIR)
	OS.execute("rm", ["-rf", gd])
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
	var hub: Node3D = (load(SCENE) as PackedScene).instantiate()
	hub.set_meta(&"flora_density", 0.25)
	root.add_child(hub)
	current_scene = hub
	player = get_first_node_in_group(&"player") as CharacterBody3D
	await _frames(90)
	sk = player.get_node_or_null(^"skills")
	g = sk.get("gathering") if sk else null
	_check(sk != null and g != null and hub.get_node_or_null(^"GatherNodes") != null, "the player has its skills node and the hub its gathering nodes",
		"%d nodes" % get_nodes_in_group(&"gather_node").size())
	var uid := str(roster.get("active_uid"))
	_check(uid != "", "a roster character is active", uid)

	# --- Notify ---------------------------------------------------------------------------------------------------
	notify.call("clear_all")
	for t: String in ["first message", "second message", "third message"]:
		var hud := hub.get_node("Hud")
		hud.call("flash", t, 1.0)
	await _frames(6)
	var sys: Array = notify.call("visible_texts", "system")
	_check(sys.size() == 3 and sys.has("first message") and sys.has("third message"), "the old Hud.flash callers still show, and no message overwrites another", str(sys))
	hub.get_node("Hud").call("flash", "fourth message", 1.0)
	await _frames(60)
	sys = notify.call("visible_texts", "system")
	_check(sys.has("first message") and not sys.has("fourth message") and (notify.call("queued", "system") as Array).size() == 1,
		"a full lane keeps what is being read (at least 2.5 s) and queues the new one", str(sys))
	await _frames(150)
	sys = notify.call("visible_texts", "system")
	_check(sys.has("fourth message") and not sys.has("first message"), "the queued message shows once the oldest has been read", str(sys))
	for i: int in 3:
		notify.call("post", "toast", "Into the Bag", {"key": "got_logs"})
	await _frames(2)
	var toasts: Array = notify.call("visible_texts", "toast")
	_check(toasts.size() == 1 and str(toasts[0]).ends_with("x3"), "duplicates within 2 s merge into one (x3)", str(toasts))
	notify.call("post", "xp", "Woodcutting", {"key": "xp_test", "amount": 25.0, "label": "Woodcutting"})
	notify.call("post", "xp", "Woodcutting", {"key": "xp_test", "amount": 25.0, "label": "Woodcutting"})
	await _frames(2)
	_check((notify.call("visible_texts", "xp") as Array).has("+50 Woodcutting"), "XP drops of the same skill add up", str(notify.call("visible_texts", "xp")))
	notify.call("clear_all")
	notify.call("post", "banner", "A", {"priority": 1})
	notify.call("post", "banner", "B", {"priority": 1})
	notify.call("post", "banner", "C", {"priority": 2})
	await _frames(2)
	var q: Array = (notify.call("queued", "banner") as Array).map(func(e: Dictionary) -> String: return str(e["text"]))
	_check((notify.call("visible_texts", "banner") as Array) == ["A"] and q == ["C", "B"], "banners show one at a time; a higher priority waits ahead in the queue", "%s then %s" % [str(notify.call("visible_texts", "banner")), str(q)])
	notify.call("clear_all")

	# --- the XP table and the multiplier --------------------------------------------------------------------------
	var want := {2: 83, 10: 1154, 50: 101333, 92: 6517253, 99: 13034431}
	var table_ok := true
	var got_t := []
	for l: int in want:
		got_t.append(int(ads.call("xp_for_level", l)))
		table_ok = table_ok and int(ads.call("xp_for_level", l)) == int(want[l]) and int(ads.call("level_for_xp", float(want[l]))) == l \
			and int(ads.call("level_for_xp", float(want[l]) - 1.0)) == l - 1
	_check(table_ok, "the XP table matches RuneScape's formula (levels 2, 10, 50, 92, 99)", str(got_t))
	var before := float(ads.call("xp", "woodcutting"))
	ads.call("add_xp", "woodcutting", 25.0, "", true)
	var x10 := float(ads.call("xp", "woodcutting")) - before
	reg.call("set_value", "adventure_xp_mult", "1")
	ads.call("add_xp", "woodcutting", 25.0, "", true)
	var x1 := float(ads.call("xp", "woodcutting")) - before - x10
	reg.call("set_value", "adventure_xp_mult", "10")
	_check(is_equal_approx(x10, 250.0) and is_equal_approx(x1, 25.0), "the test speed multiplies XP when earned (x10 default, x1)", "%.1f / %.1f" % [x10, x1])
	ads.call("set_level", "woodcutting", 1)

	# --- chopping a real tree -----------------------------------------------------------------------------------------
	var tree := _isolated("woodcutting")
	_check(tree != null and tree.get("chunk") != null, "a fan palm by the clearing is a woodcutting node bound to its plant", str(tree.get("kind")) if tree else "-")
	await _stand_by(tree)
	var hit0: Dictionary = sk.call("ray_pick", _screen(tree.global_position + Vector3.UP * 0.8))
	if hit0.get("collider") is Node:
		print("ADVSKILLS debug pick owner %s" % str((hit0["collider"] as Node).get_parent().name))
	print("ADVSKILLS debug tree %s at %s, player %s, ray hit %s shape %s at %s" % [tree.name, str(tree.global_position), str(player.global_position),
		str(hit0.get("collider")), str(hit0.get("shape")), str(hit0.get("position"))])
	_click(MOUSE_BUTTON_RIGHT, _screen(tree.global_position + Vector3.UP * 0.8))
	await _frames(2)
	_check(sk.get("target") == tree, "right-click (no drag) targets the tree", str(sk.get("target")))
	var yaw0 := float(player.get("_cam_yaw"))
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = Vector2(500, 400)
	player.call("_unhandled_input", press)
	var mv := InputEventMouseMotion.new()
	mv.position = Vector2(560, 400)
	mv.relative = Vector2(60, 0)
	player.call("_unhandled_input", mv)
	var rel := InputEventMouseButton.new()
	rel.button_index = MOUSE_BUTTON_LEFT
	rel.pressed = false
	rel.position = Vector2(560, 400)
	player.call("_unhandled_input", rel)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	await _frames(1)
	_check(absf(float(player.get("_cam_yaw")) - yaw0) > 0.05 and not bool(g.call("is_active")) and sk.get("target") == tree, "left-drag still orbits the camera (and acts on nothing)")
	var logs0 := _count("logs")
	var xp0 := float(ads.call("xp", "woodcutting"))
	g.set("force_roll", 0.0)
	_click(MOUSE_BUTTON_LEFT, _screen(tree.global_position + Vector3.UP * 0.8))
	await _frames(3)
	_check(bool(g.call("is_active")) and str(g.call("tool_in_hand")) == "woodcutting", "a left click on the target starts chopping with an axe in the hand", str(g.call("tool_in_hand")))
	await _frames(120)
	# the dummy renderer of a headless run keeps no MultiMesh transforms: read what the node set (the picture shows it)
	var xf_hidden := float(tree.get("instance_scale"))
	_check(_count("logs") == logs0 + 1 and is_equal_approx(float(ads.call("xp", "woodcutting")) - xp0, 250.0), "chopping gives a log and XP (25 x10)", "logs %d, xp +%.1f" % [_count("logs") - logs0, float(ads.call("xp", "woodcutting")) - xp0])
	_check(bool(tree.get("is_depleted")) and xf_hidden < 0.01 and not bool(g.call("is_active")) and str(g.get("last_stop")) == "ran out", "the small tree falls after one log (its plant is hidden) and the loop stops", "scale %.4f, stop %s" % [xf_hidden, str(g.get("last_stop"))])
	_check(str(g.call("tool_in_hand")) == "", "the tool goes back when the loop stops")
	tree.set("respawn_left", 0.05)
	await _frames(90)
	var xf_back := float(tree.get("instance_scale"))
	_check(not bool(tree.get("is_depleted")) and int(tree.get("times_respawned")) == 1 and xf_back > 0.3, "the tree grows back after its respawn time", "scale %.3f" % xf_back)

	# --- moving stops the loop; too far; the level requirement ---------------------------------------------------------
	var tree2 := _node_of("tree_fan_palm_b") if _node_of("tree_fan_palm_b") else _node_of("tree_fan_palm_a")
	await _stand_by(tree2)
	sk.call("set_target", tree2)
	g.set("force_roll", 0.99)
	sk.call("act")
	await _frames(3)
	var was_on := bool(g.call("is_active"))
	player.get_node("god_mode").call("set_flying", false)
	player.set("auto_dir", Vector3(0, 0, 1))
	await _frames(4)
	player.set("auto_dir", Vector3.ZERO)
	_check(was_on and not bool(g.call("is_active")) and str(g.get("last_stop")) == "moved", "moving stops the gathering loop", str(g.get("last_stop")))
	await _stand_by(tree2, 9.0)
	notify.call("clear_all")
	_click(MOUSE_BUTTON_LEFT, _screen(tree2.global_position + Vector3.UP * 0.8))
	await _frames(2)
	var hints: Array = notify.call("visible_texts", "hint")
	_check(not bool(g.call("is_active")) and hints.has("Too far"), "out of reach: a left click shows Too far and nothing happens", str(hints))
	var big := _node_of("tree_titan_buttress_a")
	if big:
		await _stand_by(big, 0.6)
		notify.call("clear_all")
		sk.call("set_target", big)
		var started := bool(sk.call("act"))
		await _frames(2)
		_check(not started and not bool(g.call("is_active")) and str(notify.call("visible_texts", "hint")).contains("level 60"), "the level requirement blocks a high node", str(notify.call("visible_texts", "hint")))
	else:
		_check(false, "the level requirement blocks a high node", "no titan buttress node")

	# --- mining and foraging ---------------------------------------------------------------------------------------------
	for pair: Array in [["boulder_round", "gold_ore", "mining", 17.5], ["flower_orb", "petals", "foraging", 10.0]]:
		var n := _node_of(str(pair[0]))
		if n == null:
			_check(false, "%s works" % pair[2], "no %s node" % pair[0])
			continue
		await _stand_by(n)
		var c0 := _count(str(pair[1]))
		var x0 := float(ads.call("xp", str(pair[2])))
		sk.call("set_target", n)
		g.set("force_roll", 0.0)
		sk.call("act")
		await _frames(110)
		_check(_count(str(pair[1])) > c0 and is_equal_approx(float(ads.call("xp", str(pair[2]))) - x0, float(pair[3]) * 10.0 * (_count(str(pair[1])) - c0)),
			"%s works: %s and XP" % [pair[2], pair[1]], "+%d, +%.1f XP" % [_count(str(pair[1])) - c0, float(ads.call("xp", str(pair[2]))) - x0])
		sk.call("stop_acting")
		if str(pair[2]) == "mining":
			n.call("deplete")
			_check(n.get("_copy") != null, "a mined-out rock goes dull (a grey copy over it) and recharges", str(n.get("_copy")))
			n.set("respawn_left", 0.05)
			await _frames(5)
			_check(not bool(n.get("is_depleted")) and n.get("_copy") == null, "the rock recharges")

	# --- fishing with bite timing --------------------------------------------------------------------------------------------
	var spot := _node_of("river")
	if spot:
		await _stand_by(spot, 1.5)
		sk.call("set_target", spot)
		var f0 := _count("fish")
		sk.call("act")
		await _frames(70)
		_check(bool(g.call("is_active")) and str(g.get("state")) == "waiting" and str(g.call("tool_in_hand")) == "fishing", "fishing casts and waits for a bite with a rod in the hand", str(g.get("state")))
		g.set("bite_left", 0.01)
		await _frames(3)
		var biting := str(g.get("state")) == "bite"
		var e := InputEventAction.new()
		e.action = "use"
		e.pressed = true
		player.call("_unhandled_input", e)
		await _frames(2)
		_check(biting and _count("fish") == f0 + 1, "a bite answered with E inside the window lands a fish", "fish +%d" % (_count("fish") - f0))
		for _w in 300:
			if str(g.get("state")) == "waiting":
				break
			await _frames(1)
		g.set("bite_left", 0.01)
		await _frames(100)
		_check(_count("fish") == f0 + 1 and int(g.get("bites_missed")) >= 1, "a missed bite window lands nothing", "missed %d" % int(g.get("bites_missed")))
		sk.call("stop_acting")
	else:
		_check(false, "fishing works", "no river spot")
	player.get_node("god_mode").call("set_flying", false)
	await _frames(30)

	# --- Tab cycles targets ---------------------------------------------------------------------------------------------
	var near_nodes: Array = []
	for n: Node in get_nodes_in_group(&"gather_node"):
		if not bool(n.get("fishing")):
			near_nodes.append(n)
	var a1: Node3D = near_nodes[0]
	player.global_position = a1.global_position + Vector3(0, 0, 6)
	player.get_node("god_mode").call("set_flying", true)
	player.look_at(a1.global_position, Vector3.UP)
	player.rotation.x = 0.0
	player.rotation.z = 0.0
	await _frames(2)
	var t1: Node = sk.call("cycle_target")
	var t2: Node = sk.call("cycle_target")
	_check(t1 != null and t2 != null and t1 != t2, "Tab cycles through the targets in front", "%s then %s" % [str(t1.name) if t1 else "-", str(t2.name) if t2 else "-"])
	sk.call("clear_target")
	player.get_node("god_mode").call("set_flying", false)

	# --- combat XP and projectiles at a sparring target ------------------------------------------------------------------
	var dummy: Node3D = _training_dummy(current_scene)
	await _frames(2)
	var comb := player.get_node("combat")
	if dummy:
		await _land_at(_clear_side(dummy, 2.2))
		player.look_at(Vector3(dummy.global_position.x, player.global_position.y, dummy.global_position.z), Vector3.UP)
		ads.call("set_style", "aggressive")
		var s0 := float(ads.call("xp", "strength"))
		var at0 := float(ads.call("xp", "attack"))
		reg.call("set_value", "adventure_combat", false)
		print("ADVSKILLS debug dummy %s at %s, player %s, avatar %s, hp %s" % [dummy.name, str(dummy.global_position), str(player.global_position), str(comb.get("avatar")), str(dummy.get("hp"))])
		comb.call("light")
		await _frames(40)
		print("ADVSKILLS debug hits %d hp %s" % [int(comb.get("hits_landed")), str(dummy.get("hp"))])
		reg.call("set_value", "adventure_combat", true)
		var ds := float(ads.call("xp", "strength")) - s0
		_check(ds > 0.0 and is_equal_approx(float(ads.call("xp", "attack")), at0), "melee XP goes to the chosen style (aggressive: strength, 4 per damage x10)", "strength +%.1f" % ds)
		# magic bolt and ranged shot from a distance
		await _land_at(_clear_side(dummy, 14.0))
		sk.call("set_target", dummy)
		var m0 := float(ads.call("xp", "magic"))
		var ok_bolt := bool(sk.call("run_ability", "tide_bolt"))
		var bolt: Node3D = (sk.get("fired") as Array).back() if ok_bolt else null
		var hits := {}
		if bolt:
			bolt.connect("impacted", func(what: String, at: Vector3) -> void: hits["bolt"] = [what, at, bolt.get("hit_target") == dummy])
		await _frames(30)
		print("ADVSKILLS debug bolt %s" % str(hits))
		_check(bool((hits.get("bolt", ["", Vector3.ZERO, false]) as Array)[2]) and float(ads.call("xp", "magic")) > m0, "the magic bolt hits a sparring target and earns magic XP on impact",
			"magic +%.1f" % (float(ads.call("xp", "magic")) - m0))
		var r0 := float(ads.call("xp", "ranged"))
		var ok_shot := bool(sk.call("run_ability", "wind_shot"))
		var shot: Node3D = (sk.get("fired") as Array).back() if ok_shot else null
		if shot:
			shot.connect("impacted", func(what: String, at: Vector3) -> void: hits["shot"] = [what, at, shot.get("hit_target") == dummy])
		await _frames(40)
		print("ADVSKILLS debug shot %s" % str(hits))
		_check(bool((hits.get("shot", ["", Vector3.ZERO, false]) as Array)[2]) and float(ads.call("xp", "ranged")) > r0, "the ranged shot hits a sparring target and earns ranged XP",
			"ranged +%.1f" % (float(ads.call("xp", "ranged")) - r0))
		_check(not bool(sk.call("run_ability", "wind_shot")) and str(sk.call("blocked_reason", "wind_shot")) == "cooldown", "a cooldown blocks a repeat")
		# far: the thrown shot arcs, the bolt barely drops
		await _land_at(_clear_side(dummy, 40.0))
		await _frames(70)
		var far_shot: Node3D = sk.call("fire", "ranged_shot", "ranged")
		var far_bolt: Node3D = sk.call("fire", "magic_bolt", "magic")
		var info := {}
		far_shot.connect("impacted", func(what: String, _at: Vector3) -> void: info["shot"] = [what, float(far_shot.call("arc_height")), far_shot.get("hit_target") == dummy])
		far_bolt.connect("impacted", func(what: String, _at: Vector3) -> void: info["bolt"] = [what, float(far_bolt.call("arc_height")), far_bolt.get("hit_target") == dummy])
		await _frames(150)
		var rise_s := float((info.get("shot", ["", -1.0, false]) as Array)[1])
		var rise_b := float((info.get("bolt", ["", -1.0, false]) as Array)[1])
		print("ADVSKILLS debug far %s" % str(info))
		_check(bool((info.get("shot", ["", -1.0, false]) as Array)[2]) and rise_s > 1.0, "a thrown shot at a far target follows a falling arc and hits once the angle is solved", "rise %.2f m" % rise_s)
		_check(bool((info.get("bolt", ["", -1.0, false]) as Array)[2]) and rise_b >= 0.0 and rise_b < rise_s * 0.25, "a magic bolt drops much less", "rise %.2f m vs %.2f m" % [rise_b, rise_s])
		player.get_node("god_mode").call("set_flying", false)
		sk.call("clear_target")
	else:
		_check(false, "a sparring target exists for the combat checks")
	# a shot aimed at the ground stops there
	await _frames(40)
	var ground: Vector3 = player.get_node("avatar_controller").call("ground_at", player.global_position - player.global_transform.basis.z * 8.0)
	var P := load("res://scripts/skills/projectile.gd")
	var pr: Node3D = P.new()
	pr.set("data", (ads.get("projectiles") as Dictionary)["ranged_shot"])
	pr.set("skill", "ranged")
	pr.set("shooter", player)
	pr.set("velocity", P.solve_launch(player.global_position + Vector3.UP * 1.4, ground, 26.0, 9.8))
	hub.add_child(pr)
	pr.global_position = player.global_position + Vector3.UP * 1.4
	await _frames(60)
	_check(is_instance_valid(pr) and bool(pr.get("hit_terrain")) and bool(pr.get("done")) and (pr.global_position as Vector3).distance_to(ground) < 1.5, "a projectile stops at the terrain",
		"%.2f m from the aim" % ((pr.global_position as Vector3).distance_to(ground) if is_instance_valid(pr) else -1.0))

	# --- XBUTTON1 guards ----------------------------------------------------------------------------------------------------
	var xb := InputEventMouseButton.new()
	xb.button_index = MOUSE_BUTTON_XBUTTON1
	xb.pressed = true
	_check(InputMap.event_is_action(xb, "guard"), "mouse side button 1 (XBUTTON1) is a guard binding (Q stays)", str(root.get_node("Keybinds").call("keys_text", "guard")))
	Input.parse_input_event(xb)
	await _frames(3)
	var guarding := bool(comb.get("guarding"))
	var xr := InputEventMouseButton.new()
	xr.button_index = MOUSE_BUTTON_XBUTTON1
	xr.pressed = false
	Input.parse_input_event(xr)
	await _frames(3)
	_check(guarding and not bool(comb.get("guarding")), "holding XBUTTON1 guards, letting go stops")

	# --- level-ups fire once per level; unlocks once -------------------------------------------------------------------
	ads.call("set_level", "magic", 1)
	var fired0 := int(ads.get("level_ups_fired"))
	var unlocked: Array = []
	ads.connect("ability_unlocked", func(id: String, _u: String) -> void: unlocked.append(id))
	reg.call("set_value", "adventure_xp_mult", "1")
	ads.call("add_xp", "magic", float(ads.call("xp_for_level", 5)))
	var f5 := int(ads.get("level_ups_fired")) - fired0
	ads.call("add_xp", "magic", 1.0)
	var f5b := int(ads.get("level_ups_fired")) - fired0
	_check(f5 == 4 and f5b == 4 and int(ads.call("level", "magic")) == 5, "level-up fires once per level gained (1 -> 5: four times; no repeat)", "%d, %d" % [f5, f5b])
	ads.call("add_xp", "magic", float(ads.call("xp_for_level", 15)) - float(ads.call("xp", "magic")))
	ads.call("add_xp", "magic", 10.0)
	ads.call("set_level", "magic", 14)
	ads.call("add_xp", "magic", float(ads.call("xp_for_level", 15)) - float(ads.call("xp", "magic")))
	_check(unlocked.count("lotus_bloom") == 1, "an unlock at its level fires once (Lotus Bloom at magic 15)", str(unlocked))
	await _frames(2)
	var banners: Array = (notify.get("_visible")["banner"] as Array) + (notify.call("queued", "banner") as Array)
	_check(str(banners.map(func(e: Dictionary) -> String: return str(e["text"]))).contains("Magic  Level 15") and get_first_node_in_group(&"player").find_child("level_up_fx*", true, false) != null, "a level-up shows a banner and the light burst around the character",
		"%s, q %d, vis %d, fx %s" % [str(notify.call("visible_texts", "banner")), (notify.call("queued", "banner") as Array).size(), (notify.get("_visible")["banner"] as Array).size(), str(get_first_node_in_group(&"player").find_children("level_up*", "", true, false))])
	reg.call("set_value", "adventure_xp_mult", "10")

	# --- the ability bar ----------------------------------------------------------------------------------------------------
	ads.call("switch_set", 0)
	var placed := bool(ads.call("set_slot", 0, 4, {"kind": "ability", "id": "thorn_throw"}))
	_check(not placed, "a locked ability can't be put on the bar (Thorn Throw needs ranged 10)")
	placed = bool(ads.call("set_slot", 0, 4, {"kind": "ability", "id": "earth_breaker"}))
	await _frames(30)
	sk.set("last_ability", "")
	_action("skill_5")
	await _frames(2)
	_check(placed and str(sk.get("last_ability")) == "earth_breaker", "key 5 runs slot 5's ability", str(sk.get("last_ability")))
	await _frames(200)
	var bar_ok := true
	for i: int in 10:
		var sv: Variant = null
		if i != 4:
			sv = {"kind": "ability", "id": "blink_roll"}
		ads.call("set_slot", 0, i, sv)
	for i: int in 10:
		if i == 4:
			continue
		await _frames(70)
		sk.set("last_ability", "")
		sk.set("cooldowns", {})
		_action("skill_%d" % (i + 1))
		await _frames(1)
		bar_ok = bar_ok and str(sk.get("last_ability")) == "blink_roll"
	_check(bar_ok, "keys 1-9 and 0 fire their slot's ability")
	ads.call("set_slot", 0, 9, {"kind": "macro", "steps": [{"ability": "tide_bolt"}, {"wait": 0.3}, {"ability": "wind_shot"}]})
	sk.set("last_ability", "")
	var mac_ran := bool(sk.call("run_slot", 9))
	_check(not mac_ran and str(sk.get("last_ability")) == "" and str((ads.call("bar_slots", 0) as Array)[9].get("kind")) == "macro", "a macro slot is kept and ignored without errors")
	# bar sets
	ads.call("set_slot", 1, 0, {"kind": "ability", "id": "wind_shot"})
	var alt := InputEventKey.new()
	alt.physical_keycode = KEY_2
	alt.alt_pressed = true
	alt.pressed = true
	_check(InputMap.event_is_action(alt, "bar_set_2") and not InputMap.event_is_action(InputEventKey.new(), "bar_set_2"), "Alt+2 is the bar set 2 binding")
	_action("bar_set_2")
	var s2 := int(ads.call("active_set"))
	_action("bar_set_3")
	var s3 := int(ads.call("active_set"))
	_action("bar_set_1")
	_check(s2 == 1 and s3 == 2 and int(ads.call("active_set")) == 0, "Alt+1/2/3 switch bar sets", "%d %d %d" % [s2, s3, int(ads.call("active_set"))])
	ads.call("rename_set", 1, "Archery")
	roster.call("save_roster")
	roster.call("load_roster")
	var after_set1: Variant = (ads.call("bar_slots", 1) as Array)[0]
	var after_set0: Variant = (ads.call("bar_slots", 0) as Array)[1]
	_check(after_set1 is Dictionary and str(after_set1["id"]) == "wind_shot" and after_set0 is Dictionary and str(after_set0["id"]) == "blink_roll" \
		and str(ads.call("bar_set", 1)["name"]) == "Archery", "each set keeps its own slots and name after a reload")
	reg.call("set_value", "auto_bar_switch", true)
	var tn := _node_of("tree_fan_palm_a") if _node_of("tree_fan_palm_a") else _node_of("tree_fan_palm_b")
	await _stand_by(tn)
	sk.call("set_target", tn)
	g.set("force_roll", 0.99)
	sk.call("act")
	await _frames(3)
	var during := int(ads.call("active_set"))
	sk.call("stop_acting")
	await _frames(2)
	_check(during == 2 and int(ads.call("active_set")) == 0, "auto-switch goes to the gathering set while gathering and back", "%d then %d" % [during, int(ads.call("active_set"))])
	reg.call("set_value", "auto_bar_switch", false)
	player.get_node("god_mode").call("set_flying", false)

	# --- the skill book ------------------------------------------------------------------------------------------------------
	sk.call("open_book", "", "magic")
	await _frames(3)
	var book := root.find_child("SkillBook", true, false)
	var pages_ok := book != null
	if book:
		for s: String in ads.get("skill_ids"):
			book.call("show_skill", s)
			await process_frame
			pages_ok = pages_ok and str(book.get("skill_id")) == s and not (book.get("rows") as Array).is_empty()
		book.call("show_skill", "defence")
		var locked_drag := true
		var unlocked_drag := false
		for r: Dictionary in book.get("rows"):
			if str(r["id"]) == "shadow_veil":
				locked_drag = bool(r["draggable"]) or bool((r["row"] as Object).call("can_drag"))
			if str(r["id"]) == "blink_roll":
				unlocked_drag = bool((r["row"] as Object).call("can_drag"))
		_check(pages_ok, "the skill book pages through every skill")
		_check(not locked_drag and unlocked_drag, "locked abilities can't be dragged from the book; unlocked ones can")
		book.call("show_skill", "magic")
		var lotus_row := false
		for r: Dictionary in book.get("rows"):
			if str(r["id"]) == "lotus_bloom":
				lotus_row = bool(r["unlocked"])
		_check(lotus_row, "the unlocked ability appears unlocked in the book")
		book.call("close")
		await _frames(2)
	else:
		_check(false, "the skill book opens")
	_check(bool(player.get("controls_enabled")), "closing the book gives the controls back")

	# --- grab by target ---------------------------------------------------------------------------------------------------------
	player.get_node("god_mode").call("set_flying", true)
	await _frames(2)
	var pk: Node3D = load("res://scripts/inventory/pickup.gd").new()
	pk.set("item_id", "feather")
	hub.add_child(pk)
	pk.global_position = player.global_position + Vector3(0, 0, -6)
	await _frames(3)
	_click(MOUSE_BUTTON_RIGHT, _screen(pk.global_position + Vector3.UP * 0.2))
	await _frames(2)
	var tgt_ok: bool = sk.get("target") == pk
	notify.call("clear_all")
	_click(MOUSE_BUTTON_LEFT, _screen(pk.global_position + Vector3.UP * 0.2))
	await _frames(2)
	_check(tgt_ok and is_instance_valid(pk) and str(notify.call("visible_texts", "hint")).contains("Too far"), "right-click targets a drop; a left-click out of reach says Too far and leaves it", str(sk.get("target")))
	var fe0 := _count("feather")
	player.get_node("god_mode").call("set_flying", false)
	player.global_position = pk.global_position + Vector3(0, 0.1, 0)
	await _frames(10)
	_check(is_instance_valid(pk) and _count("feather") == fe0, "walking over a drop does nothing with auto-loot off")
	player.get_node("god_mode").call("set_flying", true)
	player.global_position = pk.global_position + Vector3(1.0, 0, 0)
	await _frames(2)
	sk.call("set_target", pk)
	sk.call("act")
	await _frames(2)
	_check(not is_instance_valid(pk) and _count("feather") == fe0 + 1, "in reach, a left-click / E puts it in the Bag")

	# --- the boss chest --------------------------------------------------------------------------------------------------------
	var tools := hub.find_child("GodTools", true, false)
	await _frames(2)
	_check(tools != null and (tools as Control).visible, "god mode shows its 'Drop a boss chest' button")
	var chest: Node3D = tools.call("drop_chest") if tools else null
	await _frames(3)
	player.global_position = chest.global_position + Vector3(6, 0, 0)
	sk.call("set_target", chest)
	var opened_far := bool(sk.call("act"))
	_check(not opened_far and not bool(chest.get("opened")), "the chest does not open out of reach")
	player.global_position = chest.global_position + Vector3(1.2, 0, 0)
	await _frames(2)
	var pk_before := get_nodes_in_group(&"bag_pickup").size()
	sk.call("set_target", chest)
	sk.call("act")
	await _frames(3)
	var rolled: Array = chest.get("rolled")
	_check(bool(chest.get("opened")) and not rolled.is_empty() and get_nodes_in_group(&"bag_pickup").size() > pk_before, "in reach the chest opens, rolls test_boss and scatters pickups", str(rolled))
	var Loot := load("res://scripts/skills/boss_loot.gd")
	var ra := RandomNumberGenerator.new()
	ra.seed = 42
	var rb := RandomNumberGenerator.new()
	rb.seed = 42
	var l1: Array = Loot.roll("test_boss", ra)
	var l2: Array = Loot.roll("test_boss", rb)
	var known := true
	var bl: Dictionary = Loot.data()
	var ids := ((bl["tables"] as Dictionary)["test_boss"]["entries"] as Array).map(func(e: Dictionary) -> String: return str(e["item"]))
	for e: Dictionary in l1:
		known = known and ids.has(str(e["item"])) and not (inv.call("item", str(e["item"])) as Dictionary).is_empty()
	_check(l1 == l2 and known and str(l1[0]["tier"]) == "common", "seeded rolls give the same items, all from the table (the guaranteed roll is materials)", str(l1))
	var tally := {}
	var rc := RandomNumberGenerator.new()
	rc.seed = 7
	for i: int in 400:
		for e: Dictionary in Loot.roll("test_boss", rc):
			tally[str(e["tier"])] = int(tally.get(str(e["tier"]), 0)) + 1
	_check(int(tally.get("common", 0)) > int(tally.get("rare", 0)) and int(tally.get("rare", 0)) > int(tally.get("legendary", 0)) and int(tally.get("legendary", 0)) > 0,
		"the junk-to-jackpot curve: mostly materials, legendaries rare", str(tally))
	var pc: Node3D = load("res://scripts/inventory/pickup.gd").new()
	pc.set("item_id", "scale")
	pc.set("tier", "common")
	hub.add_child(pc)
	var pe: Node3D = load("res://scripts/inventory/pickup.gd").new()
	pe.set("item_id", "cosmic_orb")
	pe.set("tier", "epic")
	hub.add_child(pe)
	await _frames(1)
	_check(float(pe.get("glow")) > float(pc.get("glow")) * 2.0 and is_equal_approx(float(pe.get("glow")) / float(pc.get("glow")), float(Loot.glow("epic")) / float(Loot.glow("common"))),
		"a tier's glow matches its tier (epic brighter than common)", "%.2f vs %.2f" % [float(pe.get("glow")), float(pc.get("glow"))])
	player.get_node("god_mode").call("set_flying", false)

	# --- per character, through a save and a load ---------------------------------------------------------------------------
	ads.call("set_level", "woodcutting", 20)
	var xp_a := float(ads.call("xp", "woodcutting"))
	var b: Dictionary = roster.call("create", "Second", str((roster.call("active") as Dictionary)["body"]))
	var a_uid := uid
	roster.call("switch_to", str(b["uid"]))
	await _frames(5)
	var b_level := int(ads.call("level", "woodcutting"))
	roster.call("switch_to", a_uid)
	await _frames(5)
	_check(b_level == 1 and is_equal_approx(float(ads.call("xp", "woodcutting")), xp_a), "XP is per character (a new character starts at level 1)", "B %d, A %.0f" % [b_level, xp_a])
	_check(bool(saves.call("save_slot", "slot_2")), "save")
	var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIR + "/saves/slot_2.json"))
	_check(saved is Dictionary and int((saved as Dictionary)["meta"]["version"]) >= 3 and ((saved as Dictionary)["adventure"]["characters"] as Dictionary).has(a_uid), "saves are v3 with an adventure section per character")
	ads.call("set_level", "woodcutting", 3)
	var done := [false]
	saves.connect("loaded", func(_s: String, ok: bool, _i: String) -> void: done[0] = ok)
	saves.call("load_slot", "slot_2")
	for _i in 600:
		if done[0]:
			break
		await process_frame
	await _frames(5)
	_check(done[0] and is_equal_approx(float(ads.call("xp", "woodcutting")), xp_a), "XP comes back after a save and a load", "%.0f" % float(ads.call("xp", "woodcutting")))
	player = get_first_node_in_group(&"player") as CharacterBody3D
	sk = player.get_node_or_null(^"skills")

	# --- O opens the Skills tab --------------------------------------------------------------------------------------------------
	var o := InputEventKey.new()
	o.physical_keycode = KEY_K   # Oct 15: the old skills tab moved to Shift+K with the Oct 14 WoW keys (K is the HUD skills window)
	o.shift_pressed = true
	o.pressed = true
	_check(InputMap.event_is_action(o, "skills_tab", true), "Shift+K is the skills_tab key")
	_action("skills_tab")
	await _frames(5)
	var screen := root.find_child("CharacterScreen", true, false)
	if screen == null:
		for n: Node in root.find_children("*", "Control", true, false):
			if n.get("skills_tab") != null:
				screen = n
				break
	_check(screen != null and str(screen.get("tab")) == "skills" and (screen.get("skills_tab").get("board") as Control).visible, "O opens the character screen on the Skills tab")
	if screen:
		var st: Node = screen.get("skills_tab")
		_check((st.get("cards") as Dictionary).size() == 9 and str(st.get("total_label").text).contains(str(int(ads.call("total_level")))), "the Skills tab shows 9 skill cards and the total level", str(st.get("total_label").text))
		st.call("set_page", "abilities")
		await _frames(2)
		st.call("set_page", "skills")
		# --- armour fit, first chunk (the lead's EXTRAS, Tyler's decisions) ---
		var Fit := load("res://scripts/character/fit_rules.gd")
		roster.call("set_body", a_uid, "korvax_card")   # masc cut, tailed, claws
		var v: Dictionary = roster.call("create", "Valka", "s19_valka")   # fem cut, slim
		roster.call("switch_to", a_uid)
		await _frames(5)
		screen.call("set_tab", "gear")
		screen.call("open_items", "back")
		await _frames(3)
		var shown_back: Array = screen.get("shown_items")
		inv.call("add", "feather_mantle", 2)
		inv.call("add", "trail_boots", 1)
		screen.call("set_tab", "bag")
		await _frames(3)
		var tag_ok := false
		var grid: Node = screen.find_child("BagGrid", true, false)
		for card: Node in grid.get_children():
			var tg := card.find_child("fit_tag", true, false) as Label
			if tg and tg.text == "For Valka":
				tag_ok = true
		_check(not shown_back.has("feather_mantle") and tag_ok, "a masc-cut character never sees a fem-only piece in the Gear tab, but the Bag shows it tagged For Valka",
			"gear back list %s" % str(shown_back))
		screen.call("set_tab", "gear")
		screen.set("fit_show_all", true)
		screen.call("open_items", "feet")
		await _frames(3)
		var boots := screen.find_child("item_trail_boots", true, false) as Button
		var boots_reason := (boots.find_child("fit_reason", true, false) as Label).text if boots and boots.find_child("fit_reason", true, false) else ""
		_check(boots != null and boots.disabled and boots_reason == "needs a clawed version", "a clawed body sees the boots dimmed with the reason (Show all)", boots_reason)
		_check(not bool(screen.call("equip_open_slot", "trail_boots")), "a piece this character can't wear is never equipped")
		screen.set("fit_show_all", false)
		screen.call("close_items")
		var bag_now: Array = inv.call("bag")
		var fi := -1
		for i: int in bag_now.size():
			if str((bag_now[i] as Dictionary)["id"]) == "feather_mantle":
				fi = i
		var look := str(inv.call("learn_look", fi))
		var left := _count("feather_mantle")
		_check(look == "feather_mantle" and (roster.get("looks_learned") as Array).has("feather_mantle") and left == 1, "Learn its look moves the appearance id to looks_learned and removes the piece", "left %d" % left)
		bag_now = inv.call("bag")
		for i: int in bag_now.size():
			if str((bag_now[i] as Dictionary)["id"]) == "feather_mantle":
				fi = i
		var sent := bool(inv.call("send_to_stash", fi))
		var st_list: Array = roster.get("stash")
		_check(sent and _count("feather_mantle") == 0 and not st_list.is_empty() and str((st_list.back() as Dictionary).get("for", "")) == str(v["uid"]), "Send to stash puts it in the shared stash, marked for who can wear it")
		roster.call("save_roster")
		roster.call("load_roster")
		_check((roster.get("looks_learned") as Array).has("feather_mantle") and (roster.get("stash") as Array).size() == st_list.size(), "the stash and the learned looks survive a reload")
		var BL := load("res://scripts/skills/boss_loot.gd")
		var tdata: Dictionary = (BL.data()["tables"] as Dictionary)["test_boss"]
		var cf: Dictionary = Fit.body_fit("korvax_card")
		var wear := func(id: String) -> bool: return Fit.reason(id, cf) == ""
		var rr := RandomNumberGenerator.new()
		rr.seed = 11
		var mine := 0
		var n_pick := 600
		for i: int in n_pick:
			var e: Dictionary = BL._pick(tdata, "rare", rr, wear, 0.85)
			if bool(wear.call(str(e["item"]))):
				mine += 1
		var share := float(mine) / n_pick
		_check(share > 0.79 and share < 0.91, "the drop dial favours the active character (about 85 percent over 600 seeded picks)", "%.1f %%" % (share * 100.0))
		screen.call("close")
		await _frames(5)

	OS.execute("rm", ["-rf", gd])
	print("ADVSKILLS failures: %d" % fails)
	print("ADVSKILLS RESULT %s" % ("PASS" if fails == 0 else "FAIL"))
	quit(0 if fails == 0 else 1)


## build-1-40 A1 (2026-10-19): the Sparring Grounds left the hub with the garage, so the combat checks stand their
## own training dummy (the same script and data the grounds used) on the old garage pad: open, flat ground at y 0
## with the clearing behind it (+Z), so nothing stands between the player and the dummy.
func _training_dummy(host: Node) -> Node3D:
	for t: Node in get_nodes_in_group(&"combat_target"):
		if str(t.get("section_name")) == "dummy":
			return t as Node3D
	var n := Node3D.new()
	n.set_script(load("res://scripts/sparring/training_dummy.gd"))
	n.name = "test_training_dummy"
	n.set("section_name", "dummy")
	n.set("home", Vector3(0.0, 0.0, 2.0))
	host.add_child(n)
	n.global_position = Vector3(0.0, 0.0, 2.0)
	n.rotation.y = 0.0   # faces +Z, toward the clearing
	return n
