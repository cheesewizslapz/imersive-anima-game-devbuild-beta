extends SceneTree
## The play-through check (bugs40, v4.0, Oct 13, 2026): "does everything work", the way a player meets it, in one run.
## Boots the real start screen (a fresh install: no characters, no saves), creates a character there and plays it
## through the Loader into the hub; plays as each playable body (K); opens and closes every screen by its key (I, O, L,
## M, Esc pause, F2 Settings, Save / Load, Controls, F1); equips three weapons and checks the hand; chops a tree, fast
## travels to the river bank and fishes, mines, forages; targets and hits a training dummy with melee, the bolt and the
## shot; drops a boss chest in god mode and opens it, picks a drop up by target and click; F5 saves, F9 loads; travels to
## Sefarrun and back through the loading screen; walks into the void hall and out; returns to title from the pause menu
## (it asks first), and the start screen then offers Continue, which starts that save.
## Every step prints PASS or FAIL with what it saw. Waits are by the clock (slow frames under load never fail a step).
##   godot --headless --path <proj> --script res://tests/test_playthrough.gd
const DIR := "user://playthrough_test"
const START := "res://scenes/ui/start_screen.tscn"
const HUB := "res://scenes/hub/hub_main.tscn"
var fails := 0
var steps := 0
var roster: Node
var saves: Node
var inv: Node
var ads: Node
var player: CharacterBody3D
var sk: Node
var g: Node


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	steps += 1
	if not ok:
		fails += 1
	print("PLAY %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _frames(n: int) -> void:
	for _i in n:
		await physics_frame


## Waits until `cond` is true or `limit_s` seconds of real time pass (never a frame count: slow frames are fine).
func _until(cond: Callable, limit_s: float) -> bool:
	var t0 := Time.get_ticks_msec()
	while not bool(cond.call()):
		if float(Time.get_ticks_msec() - t0) / 1000.0 > limit_s:
			return false
		await process_frame
	return true


func _secs(s: float) -> void:
	var t0 := Time.get_ticks_msec()
	while float(Time.get_ticks_msec() - t0) / 1000.0 < s:
		await process_frame


## Presses and releases the first key bound to `action`, through the real input path (Input -> the viewport).
func _key(action: String) -> String:
	var ev: InputEventKey = null
	for e: InputEvent in InputMap.action_get_events(action):
		if e is InputEventKey:
			ev = e as InputEventKey
			break
	if ev == null:
		return "-"
	for down: bool in [true, false]:
		var k := InputEventKey.new()
		# a real key press carries both codes (bindings store the physical one; ui_cancel matches the logical one)
		k.keycode = ev.keycode if ev.keycode != KEY_NONE else ev.physical_keycode
		k.physical_keycode = ev.physical_keycode if ev.physical_keycode != KEY_NONE else ev.keycode
		k.ctrl_pressed = ev.ctrl_pressed
		k.alt_pressed = ev.alt_pressed
		k.shift_pressed = ev.shift_pressed
		k.pressed = down
		Input.parse_input_event(k)
		Input.flush_buffered_events()
		await process_frame
	var code := ev.physical_keycode if ev.physical_keycode != KEY_NONE else ev.keycode
	return OS.get_keycode_string(code)


func _count(id: String) -> int:
	var n := 0
	for e: Dictionary in inv.call("bag"):
		if str(e["id"]) == id:
			n += int(e["count"])
	return n


func _hub_bits() -> void:
	player = get_first_node_in_group(&"player") as CharacterBody3D
	sk = player.get_node_or_null(^"skills") if player else null
	g = sk.get("gathering") if sk else null


func _stack() -> Node:
	var hud := current_scene.find_child("Hud", true, false) if current_scene else null
	return hud.get("menu_stack") if hud else null


func _top() -> String:
	var st := _stack()
	return str(st.call("top_name")) if st and bool(st.call("is_open")) else ""


func _nearest_node(kind_or_skill: String, by_skill: bool) -> Node3D:
	var best: Node3D = null
	for n: Node in get_nodes_in_group(&"gather_node"):
		var v := str(n.get("skill")) if by_skill else str(n.get("kind"))
		if v != kind_or_skill or int(n.get("level_needed")) > 1 or bool(n.get("is_depleted")):
			continue
		if best == null or (n as Node3D).global_position.distance_to(player.global_position) < best.global_position.distance_to(player.global_position):
			best = n as Node3D
	return best


func _stand_by(n: Node3D, dist: float = 1.2) -> void:
	var god := player.get_node("god_mode")
	if not bool(god.get("flying")):
		god.call("set_flying", true)
	var r := float(n.get("radius")) if n.get("radius") != null else 0.5
	player.global_position = n.global_position + Vector3(1, 0, 0.3).normalized() * (r + dist)
	player.look_at(Vector3(n.global_position.x, player.global_position.y, n.global_position.z), Vector3.UP)
	await _frames(3)


## Gathers once from the nearest node of a skill: target, act, wait for the item.
func _gather(skill: String, item: String, label: String, near: Node3D = null) -> void:
	var n := near if near else _nearest_node(skill, true)
	if n == null:
		_check(false, label, "no %s node" % skill)
		return
	await _stand_by(n)
	var c0 := _count(item)
	sk.call("set_target", n)
	g.set("force_roll", 0.0)
	sk.call("act")
	var ok: bool = await _until(func() -> bool: return _count(item) > c0, 12.0)
	_check(ok, label, "%s +%d (%s)" % [item, _count(item) - c0, str(n.get("kind"))])
	sk.call("stop_acting")


func _wait_scene(path_end: String, limit_s: float) -> bool:
	return await _until(func() -> bool:
		return current_scene != null and is_instance_valid(current_scene) and current_scene.scene_file_path.ends_with(path_end) \
			and not bool(root.get_node("Loader").get("showing")) and not bool(load("res://scripts/travel/anima_travel.gd").call("is_busy")), limit_s)


func _run() -> void:
	await process_frame
	roster = root.get_node("CharacterRoster")
	saves = root.get_node("SaveManager")
	inv = root.get_node("Inventory")
	ads = root.get_node("AdventureSkills")
	var reg := root.get_node("SettingsRegistry")
	var gd := ProjectSettings.globalize_path(DIR)
	OS.execute("rm", ["-rf", gd])
	DirAccess.make_dir_recursive_absolute(gd + "/saves")
	root.get_node("Settings").call("set_v", "show_test_bodies", false)
	roster.set("path", DIR + "/roster.json")
	roster.call("load_roster")
	inv.set("path", DIR + "/inventory.json")
	inv.set("bags", {})
	saves.set("save_dir", DIR + "/saves/")
	root.get_node("GamePhotos").set("folder_override", gd + "/photos/")
	reg.call("set_value", "auto_loot_walk", false)
	reg.call("set_value", "adventure_xp_mult", "10")
	root.get_node("SaveMirror").set("folder_override", gd + "/mirror/")   # never the real mirror folder

	# --- 1) the start screen, a fresh install --------------------------------------------------------------------------
	var ss := (load(START) as PackedScene).instantiate() as Control
	ss.set_meta(&"no_skip", true)
	root.add_child(ss)
	current_scene = ss
	await _frames(4)
	_check(int(roster.call("count")) == 0 and ss.get("continue_button") == null and (ss.get("main_buttons") as Dictionary).has("new"),
		"fresh install: the start screen shows, no Continue, a 'Start a new character' button", "%d characters" % int(roster.call("count")))
	((ss.get("main_buttons") as Dictionary)["new"] as Button).emit_signal("pressed")
	await _frames(3)
	if str(ss.get("page")) != "new" and ss.get("new_card_button") != null:
		(ss.get("new_card_button") as Button).emit_signal("pressed")
		await _frames(3)
	var ne := ss.get("name_edit") as LineEdit
	_check(str(ss.get("page")) == "new" and ne != null, "the create page opens with a name box", str(ss.get("page")))
	var chooser: Node = ss.call("open_chooser")
	await _frames(3)
	var offered: Array = (chooser.get("controller").get("records") as Dictionary).keys() if chooser else []
	var finals := offered.all(func(id: Variant) -> bool: return str((chooser.get("controller").get("records") as Dictionary)[id]["status"]) == "final")
	_check(chooser != null and offered.size() >= 2 and finals, "Choose a Body offers only finished bodies (test bodies hidden)", str(offered))
	if chooser:
		chooser.call("choose", str(offered[0]))
	await _frames(3)
	ne = ss.get("name_edit") as LineEdit   # choosing a body rebuilds the create page (a new name box)
	ne.text = "Play Tester"
	var why := str(ss.call("create_character"))
	_check(why == "" and int(roster.call("count")) == 1, "a character is created on the start screen", why)
	ss.call("play_selected")
	var in_hub: bool = await _wait_scene("hub_main.tscn", 240.0)
	_check(in_hub, "Play goes through the Loader into the hub", current_scene.scene_file_path if current_scene else "none")
	if not in_hub:
		return _end()
	await _secs(2.0)
	_hub_bits()
	_check(player != null and sk != null and g != null, "the hub has the player, its skills and the gathering")
	var ctl: Node = player.get_node("avatar_controller")
	var uid := str(roster.get("active_uid"))

	# --- 2) every playable body (K) ---------------------------------------------------------------------------------------
	var playable: Array = ctl.get("playable")
	var worn: Array[String] = []
	for _i in playable.size():
		var before := str(ctl.get("current_id"))
		var k := await _key("switch_character")
		await _until(func() -> bool: return str(ctl.get("current_id")) != before, 5.0)
		await _frames(10)
		var av: Node3D = ctl.get("avatar")
		player.set("auto_dir", Vector3(0, 0, 1))
		var p0 := player.global_position
		await _secs(0.6)
		player.set("auto_dir", Vector3.ZERO)
		var moved := player.global_position.distance_to(p0)
		var cur := str(ctl.get("current_id"))
		worn.append(cur)
		_check(cur != before and av != null and is_instance_valid(av) and moved > 0.3, "%s plays as %s (built, walks)" % [k, cur], "moved %.2f m" % moved)
	_check(playable.all(func(id: Variant) -> bool: return worn.has(str(id))) and (ctl.get("hidden_test") as Array).size() > 0,
		"K cycles every playable body and no test body", "%s; hidden %s" % [str(worn), str(ctl.get("hidden_test"))])

	# --- 3) every screen by its key ---------------------------------------------------------------------------------------
	var map: Node = current_scene.find_child("WorldMap", true, false)
	if map == null:
		for n: Node in current_scene.find_children("*", "CanvasLayer", true, false):
			if n.has_method("set_planet"):
				map = n
	var screens := [
		["character_screen", func() -> bool: return _top() == "character", "the Character screen"],
		["skills_tab", func() -> bool: return _top() == "character" and str(_stack().call("top").get("tab")) == "skills" if _stack().has_method("top") else _top() == "character", "the Skills tab"],
		["skill_book", func() -> bool: return root.find_child("SkillBook", true, false) != null, "the skill book"],
		["help", func() -> bool: return bool((current_scene.find_child("Hud", true, false).get("help_panel") as Control).visible), "the controls help (F1)"],
		["settings_panel", func() -> bool: return _top() == "settings", "Settings"],
		["menu", func() -> bool: return _top() == "pause", "the pause menu"],
	]
	for s: Array in screens:
		var k := await _key(str(s[0]))
		var opened: bool = await _until(s[1], 3.0)
		var closer := str(s[0]) if str(s[0]) in ["skill_book", "help", "settings_panel", "character_screen"] else "menu"
		await _key(closer)
		await _frames(4)
		for _esc in 3:   # a key that only opens (O, F2 over the pause menu): Esc backs out
			if not bool((s[1] as Callable).call()) and _top() == "":
				break
			await _key("menu")
			await _frames(4)
		var closed: bool = await _until(func() -> bool: return not bool((s[1] as Callable).call()) and _top() == "", 3.0)
		_check(opened and closed and bool(player.get("controls_enabled")), "%s opens and closes %s" % [k, s[2]], "open %s, closed %s, top '%s'" % [opened, closed, _top()])
	if map:
		var km := "M"
		var ev := InputEventKey.new()
		ev.keycode = KEY_M
		ev.physical_keycode = KEY_M
		for down: bool in [true, false]:
			ev.pressed = down
			Input.parse_input_event(ev.duplicate())
			Input.flush_buffered_events()
			await process_frame
		var mo: bool = await _until(func() -> bool: return bool(map.call("is_open")), 3.0)
		for down: bool in [true, false]:
			ev.pressed = down
			Input.parse_input_event(ev.duplicate())
			Input.flush_buffered_events()
			await process_frame
		var mc: bool = await _until(func() -> bool: return not bool(map.call("is_open")), 3.0)
		_check(mo and mc, "%s opens and closes the map" % km)
	else:
		_check(false, "M opens and closes the map", "no map in the hub")
	# Save / Load and Controls from the pause menu
	for nm: String in ["save", "load", "controls"]:
		await _key("menu")
		await _until(func() -> bool: return _top() == "pause", 3.0)
		_stack().call("open_screen", nm)
		var o: bool = await _until(func() -> bool: return _top() == nm, 3.0)
		await _key("menu")
		await _frames(3)
		var back_to_pause := _top() == "pause"
		await _key("menu")
		var c: bool = await _until(func() -> bool: return _top() == "", 3.0)
		_check(o and back_to_pause and c, "the pause menu opens %s; Esc goes back, then closes" % nm.capitalize(), "top '%s'" % _top())
		if _top() != "":   # a stuck menu would pause the world and fail every later step: close it and go on
			_stack().call("resume")
			await _frames(3)

	# --- 4) three weapons, each in the hand ------------------------------------------------------------------------------
	var seen: Array[String] = []
	var worst := 0.0
	for it: String in ["w_korvax_axe_large", "w_gorran_maul", "g01_thunderjaw"]:
		roster.call("equip", uid, "main_hand", it)
		await _frames(4)
		var av: Node3D = ctl.get("avatar")
		var grip: Node3D = null
		for w: Node3D in av.get("weapons"):
			if w.get_parent() and str(w.get_parent().get_meta(&"hand", "")) == "right":
				grip = w
		var skel: Skeleton3D = av.find_children("*", "Skeleton3D", true, false)[0] if not av.find_children("*", "Skeleton3D", true, false).is_empty() else null
		var bi := skel.find_bone("RightHand") if skel else -1
		var d := 9.0
		if grip and bi >= 0:
			d = grip.global_position.distance_to(skel.global_transform * skel.get_bone_global_pose(bi).origin)
		worst = maxf(worst, d)
		seen.append(str(grip.get_child(0).name) if grip and grip.get_child_count() > 0 else "")
	var h := float((ctl.get("current") as Dictionary).get("height_m", 1.9))
	_check(seen.size() == 3 and seen[0] != seen[1] and seen[1] != seen[2] and seen.all(func(s: String) -> bool: return s != "") and worst < 0.08 * maxf(1.0, h / 1.9),
		"three weapons equipped, each one in the right hand", "%s, farthest %.3f m from the hand bone" % [str(seen), worst])

	# --- 5) gathering: chop, fish at the river bank (fast travel), mine, forage ---------------------------------------
	await _gather("woodcutting", "logs", "chops a tree: a log")
	var places: Array = map.get("places") if map else []
	var ri := -1
	for i in places.size():
		if str((places[i] as Dictionary).get("id", "")) == "river":
			ri = i
	if ri >= 0:
		player.get_node("god_mode").call("set_flying", false)
		map.call("_travel", ri)
		await _secs(1.2)
		var rp := Vector2(float(places[ri]["x"]), float(places[ri]["z"]))
		var there := Vector2(player.global_position.x, player.global_position.z).distance_to(rp)
		_check(there < 3.0, "fast travel lands at the river bank", "%.1f m from it" % there)
		var spot := _nearest_node("river", false)
		if spot == null:
			spot = _nearest_node("fishing", true)
		if spot:
			await _stand_by(spot, 1.5)
			sk.call("set_target", spot)
			var f0 := _count("fish")
			sk.call("act")
			var waiting: bool = await _until(func() -> bool: return str(g.get("state")) == "waiting", 8.0)
			g.set("bite_left", 0.01)
			var bite: bool = await _until(func() -> bool: return str(g.get("state")) == "bite", 4.0)
			var e := InputEventAction.new()
			e.action = "use"
			e.pressed = true
			player.call("_unhandled_input", e)
			var fished: bool = await _until(func() -> bool: return _count("fish") > f0, 3.0)
			sk.call("stop_acting")
			_check(waiting and bite and fished, "fishes at the river: casts, a bite, E lands a fish", "spot %.0f m from the bank, fish +%d" % [Vector2(spot.global_position.x, spot.global_position.z).distance_to(rp), _count("fish") - f0])
		else:
			_check(false, "fishes at the river", "no fishing spot")
	else:
		_check(false, "fast travel to the river bank", "no river place on the map")
	await _gather("mining", _mining_item(), "mines a rock")
	await _gather("foraging", _foraging_item(), "forages a plant")

	# --- 6) the training dummy: target, melee, bolt, shot ------------------------------------------------------------
	var dummy: Node3D = null
	for t: Node in get_nodes_in_group(&"combat_target"):
		if str(t.get("section_name")) == "dummy":
			dummy = t as Node3D
			break
	if dummy:
		var god := player.get_node("god_mode")
		god.call("set_flying", true)
		var away := _clear_dir(dummy)   # the side away from the other targets: nothing between the player and the dummy
		player.global_position = dummy.global_position + away * 2.2 + Vector3.UP * 0.5
		await _frames(2)
		god.call("set_flying", false)
		await _secs(1.0)
		player.look_at(Vector3(dummy.global_position.x, player.global_position.y, dummy.global_position.z), Vector3.UP)
		sk.call("set_target", dummy)
		var targeted: bool = sk.get("target") == dummy
		var comb := player.get_node("combat")
		var h0 := int(comb.get("hits_landed"))
		comb.call("light")
		var melee: bool = await _until(func() -> bool: return int(comb.get("hits_landed")) > h0, 3.0)
		_check(targeted and melee, "targets the training dummy and hits it in melee", "hits %d" % (int(comb.get("hits_landed")) - h0))
		god.call("set_flying", true)
		player.global_position = dummy.global_position + away * 14.0 + Vector3.UP * 0.5
		await _frames(2)
		god.call("set_flying", false)
		await _secs(1.0)
		player.look_at(Vector3(dummy.global_position.x, player.global_position.y, dummy.global_position.z), Vector3.UP)
		sk.call("set_target", dummy)
		for ab: String in ["tide_bolt", "wind_shot"]:
			var hit := [false, "no impact"]
			var ok := bool(sk.call("run_ability", ab))
			var pr: Node3D = (sk.get("fired") as Array).back() if ok and not (sk.get("fired") as Array).is_empty() else null
			if pr:
				pr.connect("impacted", func(w: String, _at: Vector3) -> void:
					hit[0] = pr.get("hit_target") == dummy
					hit[1] = w)
			var landed: bool = await _until(func() -> bool: return bool(hit[0]), 4.0)
			_check(ok and landed, "the %s hits the dummy" % ("magic bolt" if ab == "tide_bolt" else "ranged shot"), "fired %s, hit %s" % [ok, hit[1]])
			await _secs(0.4)
	else:
		_check(false, "the training dummy", "none in the hub")

	# --- 7) god mode: the boss chest, then a drop by target and click --------------------------------------------------
	player.get_node("god_mode").call("set_flying", true)
	await _frames(3)
	var tools := current_scene.find_child("GodTools", true, false)
	var chest: Node3D = tools.call("drop_chest") if tools else null
	if chest:
		await _frames(3)
		player.global_position = chest.global_position + Vector3(1.2, 0, 0)
		await _frames(2)
		var pk0 := get_nodes_in_group(&"bag_pickup").size()
		sk.call("set_target", chest)
		sk.call("act")
		var opened: bool = await _until(func() -> bool: return bool(chest.get("opened")) and get_nodes_in_group(&"bag_pickup").size() > pk0, 3.0)
		_check(opened, "god mode: a boss chest drops and opens, scattering drops", str(chest.get("rolled")))
		var drop: Node3D = null
		for d: Node in get_nodes_in_group(&"bag_pickup"):
			drop = d as Node3D
		if drop:
			var id := str(drop.get("item_id"))
			var n0 := _count(id)
			var dref: WeakRef = weakref(drop)   # the drop frees itself when picked up
			player.global_position = drop.global_position + Vector3(1.0, 0.0, 0.0)
			player.look_at(Vector3(drop.global_position.x, player.global_position.y, drop.global_position.z), Vector3.UP)
			await _frames(3)
			var cam: Camera3D = player.call("active_camera")
			var at := cam.unproject_position(drop.global_position + Vector3.UP * 0.2)
			for b: MouseButton in [MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_LEFT]:
				for down: bool in [true, false]:
					var mb := InputEventMouseButton.new()
					mb.button_index = b
					mb.pressed = down
					mb.position = at
					player.call("_unhandled_input", mb)
				await _frames(2)
			var picked: bool = await _until(func() -> bool: return dref.get_ref() == null and _count(id) > n0, 3.0)
			_check(picked, "a drop is picked up by right-click target and left-click", "%s +%d" % [id, _count(id) - n0])
		else:
			_check(false, "a drop to pick up", "none")
	else:
		_check(false, "god mode's boss chest", "no GodTools button")
	player.get_node("god_mode").call("set_flying", false)
	await _secs(1.0)

	# --- 8) F5 saves, F9 loads ---------------------------------------------------------------------------------------------
	await _until(func() -> bool: return player.is_on_floor(), 5.0)
	var k5 := await _key("quicksave")
	var saved: bool = await _until(func() -> bool: return FileAccess.file_exists(DIR + "/saves/quick.json"), 5.0)
	var here := player.global_position
	if saved:   # the spot the save itself holds (the player may still settle by a hair between frames)
		var js: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIR + "/saves/quick.json"))
		if js is Dictionary and (js as Dictionary).get("player") is Dictionary:
			var pa: Array = js["player"]["position"]
			here = Vector3(float(pa[0]), float(pa[1]), float(pa[2]))
	_check(saved, "%s quicksaves" % k5, str(saves.call("slot_info", "quick").get("location", "")) if saved else "no quick.json")
	player.global_position = here + Vector3(6, 2, 6)
	var loaded := [false]
	saves.connect("loaded", func(_s: String, ok: bool, _i: String) -> void: loaded[0] = ok, CONNECT_ONE_SHOT)
	var k9 := await _key("quickload")
	var l_ok: bool = await _until(func() -> bool: return bool(loaded[0]), 30.0)
	await _wait_scene("hub_main.tscn", 60.0)
	await _secs(1.0)
	_hub_bits()
	_check(l_ok and player != null and Vector2(player.global_position.x, player.global_position.z).distance_to(Vector2(here.x, here.z)) < 1.5,
		"%s quickloads back to the saved spot" % k9, "saved at %s, now %s" % [str(here), str(player.global_position) if player else "no player"])

	# --- 9) Sefarrun and back through the loading screen ------------------------------------------------------------------
	var shown := [0]
	var ld := root.get_node("Loader")
	var count_shown := func() -> void: shown[0] += 1
	if ld.has_signal("screen_shown"):
		ld.connect("screen_shown", count_shown)
	var watch := [false]
	var poll_show := func() -> bool:
		watch[0] = watch[0] or bool(ld.get("showing"))
		return false
	var trav: Script = load("res://scripts/travel/anima_travel.gd")
	for leg: Array in [["nile", "Sefarrun"], ["hub", "the hub"]]:
		watch[0] = false
		var went := bool(trav.call("go", self, str(leg[0])))
		var t0 := Time.get_ticks_msec()
		while bool(trav.call("is_busy")) and Time.get_ticks_msec() - t0 < 240000:
			poll_show.call()
			await process_frame
		await _secs(1.0)
		var reg_now := str(trav.call("current_region", self))
		_hub_bits()
		_check(went and watch[0] and reg_now == str(leg[0]) and player != null, "travels to %s through the loading screen" % leg[1], "region %s, screen seen %s" % [reg_now, watch[0]])

	# --- 10) the void hall: walk in and out ----------------------------------------------------------------------------------
	await _secs(1.5)
	var door: Node3D = null
	for d: Node in get_nodes_in_group(&"void_door"):
		door = d as Node3D
	if door:
		var front := door.global_transform.basis.z
		player.global_position = door.global_position + front * 3.0 + Vector3.UP * 0.4
		await _secs(1.0)
		player.global_position = door.global_position + front * 0.1 + Vector3.UP * 0.1
		await _until(func() -> bool: return bool(trav.call("is_busy")), 5.0)
		var in_hall: bool = await _until(func() -> bool:
			return not bool(trav.call("is_busy")) and current_scene and current_scene.get_script() and str(current_scene.get_script().resource_path).ends_with("void_room.gd"), 240.0)
		_check(in_hall, "walks into the void hall through its glass door", str(current_scene.name) if current_scene else "none")
		if in_hall:
			await _secs(2.5)   # the hall's door arms itself after a moment
			_hub_bits()
			var back: Node3D = (current_scene.get("doors") as Array)[0]
			player.global_position = back.global_position + back.global_transform.basis.z * 0.1 + Vector3.UP * 0.1
			await _until(func() -> bool: return bool(trav.call("is_busy")), 5.0)
			var out: bool = await _wait_scene("hub_main.tscn", 240.0)
			_check(out, "walks out of the void hall back to the hub", current_scene.scene_file_path if current_scene else "none")
	else:
		_check(false, "the void hall door", "none in the hub")

	# --- 11) Return to title, then Continue -------------------------------------------------------------------------------
	await _secs(1.5)
	_hub_bits()
	await _key("menu")
	await _until(func() -> bool: return _top() == "pause", 3.0)
	var pm: Node = null
	if _stack().has_method("top"):
		pm = _stack().call("top")
	if pm == null:
		pm = current_scene.find_child("*Pause*", true, false)
	var dlg: Variant = pm.call("ask_title") if pm and pm.has_method("ask_title") else null
	_check(dlg != null and _top() != "", "Return to title asks first", str(dlg))
	saves.call("autosave", "title")
	pm.call("go_to_title")
	var at_title: bool = await _wait_scene("start_screen.tscn", 120.0)
	_check(at_title, "Return to title goes to the start screen through the Loader", current_scene.scene_file_path if current_scene else "none")
	if at_title:
		await _frames(4)
		var cb := current_scene.get("continue_button") as Button
		_check(cb != null, "the start screen now offers Continue (with a save)")
		if cb:
			cb.emit_signal("pressed")
			var back_in: bool = await _wait_scene("hub_main.tscn", 240.0)
			await _secs(1.0)
			_hub_bits()
			_check(back_in and player != null and str(roster.get("active_uid")) == uid, "Continue starts that save as that character", str(roster.get("active_uid")))
	_end()


func _clear_dir(t: Node3D) -> Vector3:
	var c := Vector3.ZERO
	var n := 0
	for o: Node in get_nodes_in_group(&"combat_target"):
		if o != t and (o as Node3D).global_position.distance_to(t.global_position) < 60.0:
			c += (o as Node3D).global_position
			n += 1
	if n == 0:
		return Vector3(0, 0, 1)
	var d := t.global_position - c / n
	d.y = 0.0
	return d.normalized() if d.length() > 0.1 else Vector3(0, 0, 1)


func _mining_item() -> String:
	var n := _nearest_node("mining", true)
	return str(n.get("item")) if n and n.get("item") != null else "copper_ore"


func _foraging_item() -> String:
	var n := _nearest_node("foraging", true)
	return str(n.get("item")) if n and n.get("item") != null else "herb"


func _end() -> void:
	OS.execute("rm", ["-rf", ProjectSettings.globalize_path(DIR)])
	print("PLAY %d steps, %d failed" % [steps, fails])
	print("PLAY RESULT %s" % ("PASS" if fails == 0 else "FAIL"))
	quit(0 if fails == 0 else 1)
