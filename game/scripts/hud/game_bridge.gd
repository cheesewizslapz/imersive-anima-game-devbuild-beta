extends Node
## The HUD's game bridge (hud-build, Oct 14, 2026): the only HUD part that knows the real game. Made by
## HudService when the new HUD is switched on (F7) in a game scene. It READS the game (player health, the target,
## the game's own ability bar and cooldowns, XP of the active fighting style, the player's spot for the minimap)
## and writes that into UiState; and it answers UiActions requests the game can do (run a game ability, bind it on
## the game's own bar, open the skill book / skills tab / character screen / map / pause menu).
## While the new HUD is on, the game's old ability bar, target frame and health bar are hidden (not removed);
## switching the new HUD off puts them back exactly as they were. No game file is changed.

const TargetFrame := preload("res://scripts/skills/target_frame.gd")

var scene: Node
var player: Node3D
var skills: Node
var combat: Node
var hud: Node
var _hidden: Array = []               ## [node, was_visible, old_process_mode, old_modulate_a]
var _moved: Array = []      ## old HUD labels moved out of the new HUD's way: [label, anchors, position, size, align, alpha]
var _typing_off: bool = false
var _places: Dictionary = {}


func attach(s: Node) -> void:
	scene = s
	hud = s.get_node_or_null(^"Hud")
	UiState.reset()
	UiActions.bridge = self
	_find_player()
	_read_region()
	poll()
	UiState.add_chat("system", "HUD ready. F8 moves frames and saves your layout.")


func detach() -> void:
	_restore_old_hud()
	if _typing_off and player and is_instance_valid(player):
		player.set("controls_enabled", true)
	_typing_off = false
	if UiActions.bridge == self:
		UiActions.bridge = null
	UiState.reset()


func _find_player() -> void:
	var p := get_tree().get_first_node_in_group("player")
	if p == null or not (p is Node3D) or p == player:
		return
	player = p as Node3D
	skills = player.get_node_or_null(^"skills")
	combat = player.get_node_or_null(^"combat")
	if combat and combat.has_signal("health_changed") and not combat.is_connected("health_changed", _on_health):
		combat.connect("health_changed", _on_health)
	if skills and skills.has_signal("target_changed") and not skills.is_connected("target_changed", _on_target):
		skills.connect("target_changed", _on_target)
	var ads := _ads()
	if ads and ads.has_signal("bars_changed") and not ads.is_connected("bars_changed", _on_bars):
		ads.connect("bars_changed", _on_bars)
	var ros := get_node_or_null(^"/root/CharacterRoster")
	var nm := "You"
	if ros and ros.has_method("active"):
		var rec: Dictionary = ros.call("active")
		nm = str(rec.get("name", "You"))
	var hp := float(combat.get("hp")) if combat else 100.0
	var mhp := float(combat.get("max_hp")) if combat else 100.0
	UiState.set_unit("player", {"name": nm, "level": _style_level(), "hp": hp, "hp_max": mhp, "power": 0, "power_max": 0,
		"power_kind": "mana", "reaction": "friendly", "rank": "normal", "portrait": "", "dead": hp <= 0.0})
	_on_bars("")
	_on_target(skills.get("target") as Node if skills else null)


func _ads() -> Node:
	return get_node_or_null(^"/root/AdventureSkills")


func _style_level() -> int:
	var ads := _ads()
	if ads == null or not ads.has_method("style_skill"):
		return 1
	return int(ads.call("level", str(ads.call("style_skill"))))


func _read_region() -> void:
	var rid := str(scene.get_meta(&"region_id")) if scene.has_meta(&"region_id") else "hub"
	var path := "res://data/map/%s_places.json" % rid
	_places = {}
	if FileAccess.file_exists(path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Dictionary:
			_places = parsed
	var origin: Array = _places.get("map_origin_godot", [0.0, 0.0])
	UiState.set_minimap({"image": str(_places.get("map_image", "")), "map_size_m": float(_places.get("map_size_m", 1024.0)),
		"origin": origin, "zone": str(_places.get("subtitle", _places.get("title", rid.capitalize()))).get_slice("  ", 0)})


# --- reading the game ------------------------------------------------------------------------------------------------

func _on_health(hp: float, max_hp: float) -> void:
	UiState.set_health("player", hp, max_hp)


func _on_target(t: Node) -> void:
	if t == null or not is_instance_valid(t):
		UiState.set_unit("target", {})
		UiState.screen_pos.erase("target")
		return
	var kind := str(skills.call("target_kind")) if skills else "creature"
	var nm := str(t.get("display_name")) if t.get("display_name") != null else ""
	if nm == "":
		nm = TargetFrame._creature_kind(t) if kind == "creature" else {"gather": "Resource", "chest": "Boss chest", "pickup": "Dropped item"}.get(kind, "Something")
	var hp := float(t.get("hp")) if t.get("hp") != null else 0.0
	var mhp := float(t.get("max_hp")) if t.get("max_hp") != null else 0.0
	UiState.set_unit("target", {"name": nm, "level": int(t.get("level")) if t.get("level") != null else 1,
		"hp": hp if mhp > 0.0 else 1.0, "hp_max": mhp if mhp > 0.0 else 1.0, "power": 0, "power_max": 0,
		"reaction": "hostile" if kind == "creature" else "neutral", "rank": "normal", "portrait": "", "dead": mhp > 0.0 and hp <= 0.0})


func _on_bars(_uid: String) -> void:
	var ads := _ads()
	if ads == null:
		return
	var list: Array = ads.call("bar_slots", -1)
	for i: int in mini(10, list.size()):
		var s: Variant = list[i]
		var want := {}
		if s is Dictionary and str((s as Dictionary).get("kind", "")) == "ability":
			want = {"type": "spell", "id": str((s as Dictionary).get("id", ""))}
		if UiState.slot("main", i) != want:
			UiState.set_slot("main", i, want)


## Called by HudService about 10 times a second.
func poll() -> void:
	_find_player()
	_hide_old_hud()
	if player == null or not is_instance_valid(player):
		return
	if combat:
		UiState.set_health("player", float(combat.get("hp")), float(combat.get("max_hp")))
	var t: Node = skills.get("target") as Node if skills else null
	if t != null and is_instance_valid(t) and UiState.has_unit("target") and t.get("hp") != null and t.get("max_hp") != null:
		UiState.set_health("target", float(t.get("hp")), maxf(float(t.get("max_hp")), 1.0))
	elif (t == null or not is_instance_valid(t)) and UiState.has_unit("target"):
		_on_target(null)
	# the game's cooldowns, mirrored (only when they differ, so the sweep doesn't restart)
	if skills:
		var cds: Dictionary = skills.get("cooldowns")
		for id: String in cds.keys():
			var left := float(skills.call("ready_in", id))
			if left <= 0.0:
				continue
			var total := float(UiContent.get_def("spell", id).get("cooldown", left))
			if absf(UiState.cooldown_left(id) - left) > 0.3:
				UiState.start_cooldown(id, maxf(total, left), UiState.now() - (maxf(total, left) - left))
	# XP of the active fighting style
	var ads := _ads()
	if ads and ads.has_method("style_skill") and ads.has_method("xp_for_level"):
		var sk := str(ads.call("style_skill"))
		var lv := int(ads.call("level", sk))
		var have := float(ads.call("xp", sk))
		var lo := float(ads.call("xp_for_level", lv))
		var hi := float(ads.call("xp_for_level", lv + 1))
		if int(UiState.xp.get("level", 0)) != lv or not is_equal_approx(float(UiState.xp.get("cur", -1.0)), have - lo):
			UiState.set_xp(lv, have - lo, maxf(hi - lo, 1.0), 0.0)
	# the minimap: where the player is and which way the camera looks
	var pos := player.global_position
	var cam := get_viewport().get_camera_3d()
	var heading := 0.0
	if cam:
		var f := -cam.global_transform.basis.z
		heading = rad_to_deg(atan2(f.x, -f.z))
	UiState.set_minimap({"player": [pos.x, pos.z], "heading_deg": heading})


func _process(_delta: float) -> void:
	# the target's spot on screen, every frame, for the nameplate (no signal: the nameplates read it)
	var t: Node = skills.get("target") as Node if skills and is_instance_valid(skills) else null
	var cam := get_viewport().get_camera_3d()
	if t is Node3D and is_instance_valid(t) and cam:
		var wp := (t as Node3D).global_position + Vector3(0, 2.4, 0)
		if cam.is_position_behind(wp):
			UiState.screen_pos.erase("target")
		else:
			UiState.screen_pos["target"] = cam.unproject_position(wp)
	else:
		UiState.screen_pos.erase("target")


# --- hiding the old HUD bits while the new HUD is on ------------------------------------------------------------------

func _hide_old_hud() -> void:
	if hud == null or not is_instance_valid(hud):
		return
	for nm: String in ["AbilityBar", "TargetFrame"]:
		var n := hud.get_node_or_null(NodePath(nm)) as CanvasItem
		if n == null or _is_hidden(n):
			continue
		_hidden.append([n, n.visible, n.process_mode, n.modulate.a])
		n.process_mode = Node.PROCESS_MODE_DISABLED
		n.visible = false
	# Oct 14 evening: the old HUD's corner key strip and version line sit under the new frames: faded out while on
	for prop: String in ["health_bar", "health_label", "corner", "version_label"]:
		var c := hud.get(prop) as CanvasItem
		if c == null or _is_hidden(c):
			continue
		_hidden.append([c, c.visible, c.process_mode, c.modulate.a])
		c.modulate.a = 0.0


	# the old FPS line (and the lines under it, such as "Bouncing light: baked") sat on top of the new minimap:
	# it moves to a small line at the top centre while the new HUD is on, and goes back when it's off
	var st := hud.get("status") as Label
	if st != null and _moved.is_empty():
		_moved.append([st, st.anchor_left, st.anchor_right, st.position, st.size, st.horizontal_alignment, st.modulate.a])
		st.anchor_left = 0.5
		st.anchor_right = 0.5
		st.position = Vector2(-300, 2)
		st.size = Vector2(600, 40)
		st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		st.modulate.a = 0.55


func _is_hidden(n: Node) -> bool:
	for h: Variant in _hidden:
		if (h as Array)[0] == n:
			return true
	return false


func _restore_old_hud() -> void:
	for h: Variant in _hidden:
		var a: Array = h
		if not is_instance_valid(a[0]): continue
		var n: CanvasItem = a[0] as CanvasItem
		if n == null or not is_instance_valid(n):
			continue
		n.process_mode = a[2]
		n.visible = bool(a[1])
		n.modulate.a = float(a[3])
	_hidden.clear()
	for m: Variant in _moved:
		var b: Array = m
		if not is_instance_valid(b[0]): continue
		var l: Label = b[0] as Label
		if l == null or not is_instance_valid(l):
			continue
		l.anchor_left = float(b[1])
		l.anchor_right = float(b[2])
		l.position = b[3]
		l.size = b[4]
		l.horizontal_alignment = b[5]
		l.modulate.a = float(b[6])
	_moved.clear()


# --- answering UiActions ---------------------------------------------------------------------------------------------

func run_spell(id: String) -> String:
	if skills == null:
		return "refused"
	var why := str(skills.call("blocked_reason", id))
	if why != "":
		UiState.push_error({"cooldown": "Not ready yet", "locked": "Not learned yet", "no target": "No target", "too far": "Too far away", "wrong target": "Wrong target"}.get(why, why.capitalize()))
		return {"cooldown": "cooldown", "locked": "locked", "no target": "no_target", "too far": "no_target"}.get(why, "refused")
	return "ok" if bool(skills.call("run_ability", id)) else "refused"


## Bar slots 1-10 of the main bar ARE the game's own bar: binds there go to the game. Everything else: "pass".
func bind(bar_id: String, i: int, payload: Dictionary) -> String:
	if bar_id != "main" or i >= 10:
		return "pass"
	var ads := _ads()
	if ads == null:
		return "pass"
	var set_i := int(ads.call("active_set"))
	if payload.is_empty():
		ads.call("set_slot", set_i, i, null)
		return "ok"
	var def: Dictionary = UiContent.get_def(str(payload.get("type", "")), str(payload.get("id", "")))
	if str(payload.get("type", "")) != "spell" or str(def.get("source", "")) != "game":
		UiState.push_error("Keys 1-0 hold game abilities only (use - or =)")
		return "refused"
	return "ok" if bool(ads.call("set_slot", set_i, i, {"kind": "ability", "id": str(payload["id"])})) else "locked"


func move(from_bar: String, from_i: int, to_bar: String, to_i: int) -> String:
	var a_game := from_bar == "main" and from_i < 10
	var b_game := to_bar == "main" and to_i < 10
	if not a_game and not b_game:
		return "pass"
	if a_game != b_game:
		UiState.push_error("Keys 1-0 hold game abilities only (use - or =)")
		return "refused"
	var ads := _ads()
	var set_i := int(ads.call("active_set"))
	var list: Array = ads.call("bar_slots", -1)
	var sa: Variant = list[from_i] if from_i < list.size() else null
	var sb: Variant = list[to_i] if to_i < list.size() else null
	ads.call("set_slot", set_i, to_i, sa)
	ads.call("set_slot", set_i, from_i, sb)
	return "ok"


func target(unit_id: String) -> String:
	return "ok" if UiState.has_unit(unit_id) else "unknown"


func open_window(window: String) -> String:
	match window:
		"spellbook":
			if skills and skills.has_method("open_book"):
				skills.call("open_book", "")
				return "ok"
		"skills":
			if skills and skills.has_method("open_skills_tab"):
				skills.call("open_skills_tab")
				return "ok"
		"character":
			if InputMap.has_action("character_screen"):
				_press_action("character_screen")
				return "ok"
		"menu":
			if hud and hud.has_signal("menu_requested"):
				hud.emit_signal("menu_requested")
				return "ok"
		"map":
			var ev := InputEventKey.new()
			ev.keycode = KEY_M
			ev.physical_keycode = KEY_M
			ev.pressed = true
			Input.parse_input_event(ev)
			var up := ev.duplicate() as InputEventKey
			up.pressed = false
			Input.parse_input_event(up)
			return "ok"
	return "later"


func _press_action(a: String) -> void:
	var ev := InputEventAction.new()
	ev.action = a
	ev.pressed = true
	Input.parse_input_event(ev)
	var up := InputEventAction.new()
	up.action = a
	up.pressed = false
	Input.parse_input_event(up)


## The chat line is being typed in: the character's keys pause (and come back afterwards).
func set_typing(on: bool) -> void:
	if player == null or not is_instance_valid(player):
		return
	if on and bool(player.get("controls_enabled")):
		player.set("controls_enabled", false)
		_typing_off = true
	elif not on and _typing_off:
		player.set("controls_enabled", true)
		_typing_off = false
