extends SceneTree
## The play-through check (bugs40, v4.0, Oct 13, 2026): "does everything work", the way a player meets it, in one run.
## build-1-40 B0 (Oct 20, 2026): rewritten for the adventure start. "Start a new character" now makes an adventure
## profile (Campaign autoload, user://profiles/<name>/) and begins at the family homestead; the legacy walk-through
## (body cycling, river fast travel and fishing, god-mode chest, Sefarrun trip) is in the pre-build-1-40 backup.
## Boots the real start screen (a fresh install: no characters, no saves); Start a new character -> name and body ->
## Create begins the adventure through the Loader at the homestead (OPEN01); the adventure keeps its body (K); every
## screen opens and closes by its key (C, K, L, F1, F2, Esc pause, M map, Save / Load, Controls); the map does not
## teleport; three weapons in the hand; with the loaned tools the homestead's starter tree and ore seam give their
## canon materials by holding Use; targets the training dummy and hits it with the class auto-attack (the legacy
## bolt and shot deal nothing in an adventure); no god mode;
## F5 saves into the profile, F9 loads; region travel is refused (one campaign world); Return to title asks first,
## the title is back on the untouched main roster and offers the adventure's Continue card, which resumes it.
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
var camp: Node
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


func _wait_scene(path_end: String, limit_s: float) -> bool:
	return await _until(func() -> bool:
		return current_scene != null and is_instance_valid(current_scene) and current_scene.scene_file_path.ends_with(path_end) \
			and not bool(root.get_node("Loader").get("showing")) and not bool(load("res://scripts/travel/anima_travel.gd").call("is_busy")), limit_s)


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _run() -> void:
	await process_frame
	roster = root.get_node("CharacterRoster")
	saves = root.get_node("SaveManager")
	inv = root.get_node("Inventory")
	camp = root.get_node_or_null("Campaign")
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
	_check(camp != null, "the Campaign autoload exists")
	if camp == null:
		return _end()
	camp.set("profiles_dir", DIR + "/profiles/")   # never the real adventure profiles

	# --- 1) the start screen, a fresh install, then Start a new character -> the adventure at home ----------------------
	var ss := (load(START) as PackedScene).instantiate() as Control
	ss.set_meta(&"no_skip", true)
	root.add_child(ss)
	current_scene = ss
	await _frames(4)
	_check(int(roster.call("count")) == 0 and ss.get("continue_button") == null and (ss.get("adventure_buttons") as Dictionary).is_empty()
		and (ss.get("main_buttons") as Dictionary).has("new"),
		"fresh install: the start screen shows, no Continue, no adventure, a 'Start a new character' button", "%d characters" % int(roster.call("count")))
	((ss.get("main_buttons") as Dictionary)["new"] as Button).emit_signal("pressed")
	await _frames(3)
	var ne := ss.get("name_edit") as LineEdit
	_check(str(ss.get("page")) == "new" and ne != null and str(ss.get("new_mode")) == "adventure",
		"the create page opens with a name box, in adventure mode", "%s / %s" % [str(ss.get("page")), str(ss.get("new_mode"))])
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
	var why := str(ss.call("create_character"))   # Create: a new adventure profile, then the Loader into the hub
	var prof := str(camp.get("profile"))
	_check(why == "" and bool(camp.call("is_active")) and prof != "" and int(roster.call("count")) == 1
		and str(roster.get("path")).begins_with(str(camp.call("profile_dir", prof))),
		"Create makes the character in a new adventure profile (its own roster)", "%s profile '%s', roster %s" % [why, prof, str(roster.get("path"))])
	var in_hub: bool = await _wait_scene("hub_main.tscn", 240.0)
	_check(in_hub, "the adventure begins through the Loader in the hub", current_scene.scene_file_path if current_scene else "none")
	if not in_hub:
		return _end()
	await _secs(2.0)
	_hub_bits()
	_check(player != null and sk != null and g != null, "the hub has the player, its skills and the gathering")
	var home := current_scene.find_child("Homestead", false, false) as Node3D
	var st: Dictionary = camp.get("state")
	_check(home != null and player != null and _flat(player.global_position, home.global_position) < 3.0
		and str(st.get("active_beat", "")) == "OPEN01",
		"the adventure starts at the family homestead (OPEN01)", "player %s, home %s, beat %s" % [
			str(player.global_position) if player else "none", str(home.global_position) if home else "none", str(st.get("active_beat", ""))])
	var ctl: Node = player.get_node("avatar_controller")
	var uid := str(roster.get("active_uid"))
	_check(uid != "" and uid == str(camp.call("character_uid")), "the adventure plays its own character", uid)

	# --- 2) the adventure keeps its body (K) and walks -------------------------------------------------------------------
	var before := str(ctl.get("current_id"))
	var k := await _key("switch_character")
	await _secs(0.5)
	player.set("auto_dir", Vector3(0, 0, 1))
	var p0 := player.global_position
	await _secs(0.6)
	player.set("auto_dir", Vector3.ZERO)
	var moved := player.global_position.distance_to(p0)
	var av0: Node3D = ctl.get("avatar")
	_check(str(ctl.get("current_id")) == before and av0 != null and is_instance_valid(av0) and moved > 0.3,
		"%s keeps the adventure's body (%s), and it walks" % [k, before], "moved %.2f m" % moved)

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
		var ks := await _key(str(s[0]))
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
		_check(opened and closed and bool(player.get("controls_enabled")), "%s opens and closes %s" % [ks, s[2]], "open %s, closed %s, top '%s'" % [opened, closed, _top()])
	if map:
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
		_check(mo and mc, "M opens and closes the map")
		# the adventure has no map teleport (it would skip the opening): a fast-travel pick leaves the player where they are
		var places: Array = map.get("places")
		var here0 := player.global_position
		if not places.is_empty():
			map.call("_travel", places.size() - 1)
		await _secs(1.2)
		_check(not places.is_empty() and _flat(player.global_position, here0) < 1.0, "the map does not teleport during the adventure",
			"%.1f m moved" % _flat(player.global_position, here0))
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

	# --- 5) gathering at home: the homestead's starter tree and ore seam, holding Use with the loaned tools ----------
	var res: Node = home.get("starter_resources") if home else null
	var rnodes: Array = res.get("nodes") if res else []
	_check(res != null and rnodes.size() >= 4, "the homestead gathering is there (starter trees and ore near home)", "%d nodes" % rnodes.size())
	if res:
		var none_yet := true
		for n: Dictionary in rnodes:
			none_yet = none_yet and _count(str(n["item"])) == 0
		_check((res.get("owned_tools") as Dictionary).is_empty() and none_yet, "a new adventure starts with no tools and no materials")
		# PROVISIONAL: the axe and pick an opening beat loans (B1 grants them through the Campaign); given here directly
		inv.call("add", "TOOL_01_AXE", 1)
		inv.call("add", "TOOL_01_PICK", 1)
		await _frames(3)
		await _gather_home(res, "SK08", "chops a starter tree at home by holding Use (the loaned axe)")
		await _gather_home(res, "SK03", "mines a starter ore seam at home by holding Use (the loaned pick)")

	# --- 6) the training dummy: target, the class auto-attack, and the legacy bolt and shot deal nothing ----------------
	# In an adventure the class combat authority (B5, scripts/campaign/combat_authority.gd) is the only source of
	# damage: F (player_combat.light) runs the class's level-1 technique as one campaign event, and the legacy V / X
	# projectiles deal nothing. Outside an adventure the legacy melee, bolt and shot are checked as before.
	var in_adv := bool(camp.call("is_active"))
	var ads_n := root.get_node_or_null(^"AdventureSkills")
	var au: Node = ads_n.call("combat") as Node if ads_n and ads_n.has_method("combat") else null
	var dummy: Node3D = _training_dummy(current_scene)
	await _frames(2)
	if dummy:
		var away := _clear_dir(dummy)   # the side away from the other targets: nothing between the player and the dummy
		player.global_position = dummy.global_position + away * 2.2 + Vector3.UP * 0.5
		player.velocity = Vector3.ZERO
		await _secs(1.0)
		player.look_at(Vector3(dummy.global_position.x, player.global_position.y, dummy.global_position.z), Vector3.UP)
		sk.call("set_target", dummy)
		var targeted: bool = sk.get("target") == dummy
		var comb := player.get_node("combat")
		if in_adv:
			var class_hit := [0]
			if au:
				au.connect("ability_hit", func(t: Node, _h: Dictionary) -> void:
					if t == dummy:
						class_hit[0] += 1)
			comb.call("light")
			var struck: bool = await _until(func() -> bool: return int(class_hit[0]) > 0, 3.0)
			_check(targeted and au != null and struck, "targets the training dummy and hits it with the class auto-attack (one CombatAuthority event)",
				"authority %s, class %s, hits %d" % [au != null, str(au.call("class_id")) if au else "?", int(class_hit[0])])
		else:
			var h0 := int(comb.get("hits_landed"))
			comb.call("light")
			var melee: bool = await _until(func() -> bool: return int(comb.get("hits_landed")) > h0, 3.0)
			_check(targeted and melee, "targets the training dummy and hits it in melee", "hits %d" % (int(comb.get("hits_landed")) - h0))
		player.global_position = dummy.global_position + away * 14.0 + Vector3.UP * 0.5
		player.velocity = Vector3.ZERO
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
			var what := "magic bolt" if ab == "tide_bolt" else "ranged shot"
			if in_adv:
				_check(not (ok and landed), "the legacy %s does not land on the dummy in an adventure (class abilities only)" % what, "fired %s, hit %s" % [ok, hit[1]])
			else:
				_check(ok and landed, "the %s hits the dummy" % what, "fired %s, hit %s" % [ok, hit[1]])
			await _secs(0.4)
	else:
		_check(false, "the training dummy", "none in the hub")

	# --- 7) no god mode in the adventure (G does nothing) ---------------------------------------------------------------
	var god := player.get_node("god_mode")
	for down: bool in [true, false]:
		var kg := InputEventKey.new()
		kg.keycode = KEY_G
		kg.physical_keycode = KEY_G
		kg.pressed = down
		Input.parse_input_event(kg)
		Input.flush_buffered_events()
		await process_frame
	god.call("set_flying", true)
	await _frames(3)
	_check(not bool(god.get("flying")), "no god mode during the adventure (G and set_flying refused)")
	if bool(god.get("flying")):
		god.call("set_flying", false)
	# back home before saving: the save holds the homestead spot
	if home:
		player.global_position = home.global_position + Vector3(0.0, 0.6, 0.0)
		player.velocity = Vector3.ZERO
	await _secs(1.5)

	# --- 8) F5 saves into the profile, F9 loads ------------------------------------------------------------------------
	await _until(func() -> bool: return player.is_on_floor(), 5.0)
	var quick := str(saves.get("save_dir")) + "quick.json"
	var in_profile := quick.begins_with(str(camp.call("profile_dir", prof)))
	var k5 := await _key("quicksave")
	var saved: bool = await _until(func() -> bool: return FileAccess.file_exists(quick), 5.0)
	var here := player.global_position
	if saved:   # the spot the save itself holds (the player may still settle by a hair between frames)
		var js: Variant = JSON.parse_string(FileAccess.get_file_as_string(quick))
		if js is Dictionary and (js as Dictionary).get("player") is Dictionary:
			var pa: Array = js["player"]["position"]
			here = Vector3(float(pa[0]), float(pa[1]), float(pa[2]))
	_check(saved and in_profile and not FileAccess.file_exists(DIR + "/saves/quick.json"), "%s quicksaves into the adventure profile" % k5, quick if saved else "no " + quick)
	player.global_position = here + Vector3(6, 2, 6)
	var loaded := [false]
	saves.connect("loaded", func(_s: String, ok: bool, _i: String) -> void: loaded[0] = ok, CONNECT_ONE_SHOT)
	var k9 := await _key("quickload")
	var l_ok: bool = await _until(func() -> bool: return bool(loaded[0]), 30.0)
	await _wait_scene("hub_main.tscn", 60.0)
	await _secs(1.0)
	_hub_bits()
	_check(l_ok and player != null and _flat(player.global_position, here) < 1.5 and bool(camp.call("is_active")) and str(camp.get("profile")) == prof,
		"%s quickloads back to the saved spot, still in the adventure" % k9, "saved at %s, now %s" % [str(here), str(player.global_position) if player else "no player"])

	# --- 9) one campaign world: region travel is refused during the adventure ---------------------------------------------
	var trav: Script = load("res://scripts/travel/anima_travel.gd")
	var went := bool(trav.call("go", self, "nile"))
	await _secs(1.0)
	if went:   # not refused: follow the trip and come home so the rest of the run still means something
		var t0 := Time.get_ticks_msec()
		while bool(trav.call("is_busy")) and Time.get_ticks_msec() - t0 < 240000:
			await process_frame
		_check(false, "travel to Sefarrun is refused during the adventure (one campaign world)", "went to %s" % str(trav.call("current_region", self)))
		trav.call("go", self, "hub")
		await _wait_scene("hub_main.tscn", 240.0)
		await _secs(1.0)
	else:
		_check(str(trav.call("current_region", self)) == "hub", "travel to Sefarrun is refused during the adventure (one campaign world)")
	_hub_bits()
	_check(get_nodes_in_group(&"void_door").is_empty(), "no void hall door in the hub (removed with the garage, A1)",
		"%d doors" % get_nodes_in_group(&"void_door").size())

	# --- 10) Return to title, then the adventure's Continue card ----------------------------------------------------------
	await _secs(1.0)
	await _key("menu")
	var pause_open: bool = await _until(func() -> bool: return _top() == "pause", 2.0)
	if not pause_open:   # with a target still picked (the dummy), the first Esc drops the target, as in play; the second pauses
		await _key("menu")
		await _until(func() -> bool: return _top() == "pause", 3.0)
	var pm: Node = null
	if _stack().has_method("top"):
		pm = _stack().call("top")
	if pm == null:
		pm = current_scene.find_child("*Pause*", true, false)
	var dlg: Variant = pm.call("ask_title") if pm and pm.has_method("ask_title") else null
	_check(dlg != null and _top() != "", "Return to title asks first", str(dlg))
	if pm == null or not pm.has_method("go_to_title"):
		return _end()
	saves.call("autosave", "title")
	pm.call("go_to_title")
	var at_title: bool = await _wait_scene("start_screen.tscn", 120.0)
	_check(at_title, "Return to title goes to the start screen through the Loader", current_scene.scene_file_path if current_scene else "none")
	if at_title:
		await _frames(4)
		_check(not bool(camp.call("is_active")) and int(roster.call("count")) == 0 and current_scene.get("continue_button") == null,
			"the title is back on the main roster, untouched (no characters, no legacy Continue)", "active %s, %d characters" % [bool(camp.call("is_active")), int(roster.call("count"))])
		var cards: Dictionary = current_scene.get("adventure_buttons")
		_check(cards.has(prof), "the start screen now offers Continue adventure for the profile", str(cards.keys()))
		if cards.has(prof):
			(cards[prof] as Button).emit_signal("pressed")
			var back_in: bool = await _wait_scene("hub_main.tscn", 240.0)
			await _secs(1.0)
			_hub_bits()
			_check(back_in and player != null and bool(camp.call("is_active")) and str(camp.get("profile")) == prof and str(roster.get("active_uid")) == uid,
				"Continue adventure resumes that profile as that character", "%s / %s" % [str(camp.get("profile")), str(roster.get("active_uid"))])
	_end()


## Holds Use beside the first live homestead node of a general skill (SK08 woodcutting, SK03 mining) until its canon
## material lands in the bag, the way a player does it: stand within reach, face it, hold the key.
func _gather_home(res: Node, skill: String, label: String) -> void:
	var node: Dictionary = {}
	for n: Dictionary in res.get("nodes"):
		if str((n["contract"] as Dictionary)["gathering_skill"]) == skill and not (res.get("depleted") as Dictionary).has(n["id"]):
			node = n
			break
	if node.is_empty():
		_check(false, label, "no %s node" % skill)
		return
	var root3: Node3D = node["root"]
	var item := str(node["item"])
	var c0 := _count(item)
	player.global_position = root3.global_position + Vector3(1.1, 0.3, 0.0)
	player.velocity = Vector3.ZERO
	await _secs(0.6)
	player.look_at(Vector3(root3.global_position.x, player.global_position.y, root3.global_position.z), Vector3.UP)
	await _frames(2)
	Input.action_press("use")
	var ok: bool = await _until(func() -> bool: return _count(item) > c0, 16.0)
	Input.action_release("use")
	await _frames(3)
	_check(ok, label, "%s +%d, %.2f m from the node, block '%s', '%s'" % [item, _count(item) - c0,
		_flat(player.global_position, root3.global_position), str(res.get("last_block")), str(res.get("message"))])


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


func _end() -> void:
	if camp and bool(camp.call("is_active")):
		camp.call("leave_profile")
	OS.execute("rm", ["-rf", ProjectSettings.globalize_path(DIR)])
	print("PLAY %d steps, %d failed" % [steps, fails])
	print("PLAY RESULT %s" % ("PASS" if fails == 0 else "FAIL"))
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
