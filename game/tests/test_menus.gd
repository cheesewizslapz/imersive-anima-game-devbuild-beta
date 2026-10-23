extends SceneTree
## Menus test (menus_v1, Oct 11, 2026): the settings registry (load, save, migrate the old F2 file, .bak fallback,
## presets, the old Settings front), keybinds (rebind, conflict + swap, reserved keys, Shift chords and the blocker,
## hold/toggle, persistence, reset, live F1 help), saves (round trip, a damaged main file loading from its .bak,
## autosave rotation never touching a manual slot, quicksave / quickload), saved locations (touch unlock, marks,
## respawn at the nearest one after a knockout, the map's Waypoints tab) and the screens (pause menu, focus,
## keyboard / gamepad, Settings with the 15 s keep-or-revert box, Controls capture with swap, Save / Load, version label).
## Uses scratch files under user://test_menus/ (your real settings and saves are never touched).
##   godot --headless --debug --fixed-fps 60 --path <proj> --script res://tests/test_menus.gd

const SCENE := "res://scenes/hub/hub_main.tscn"
const SCRATCH := "user://test_menus/"
## build-1-40 C0b (Oct 20, 2026): the saved-location checks use Shardfang grounds (0, 150); the gazebo place is retired.
const NEAR_WP := "waypoint.hub.shardfang_grounds"

var fails: int = 0
var checks: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	checks += 1
	if not ok:
		fails += 1
	print("MENUS %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _frames(n: int) -> void:
	for _i in n:
		await process_frame


func _key(code: Key, down: bool, shift: bool = false) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	ev.keycode = code
	ev.pressed = down
	ev.shift_pressed = shift
	Input.parse_input_event(ev)


func _joy(button: JoyButton, down: bool) -> void:
	var ev := InputEventJoypadButton.new()
	ev.button_index = button
	ev.pressed = down
	Input.parse_input_event(ev)


func _wipe(dir: String) -> void:
	var d := DirAccess.open(dir)
	if d == null:
		return
	for f: String in d.get_files():
		d.remove(f)
	for sub: String in d.get_directories():
		_wipe(dir.path_join(sub))
		d.remove(sub)


func _write(path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _run() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute(SCRATCH)
	_wipe(SCRATCH)
	var reg: Node = root.get_node("SettingsRegistry")
	var kb: Node = root.get_node("Keybinds")
	var sm: Node = root.get_node("SaveManager")
	var wps: Node = root.get_node("Waypoints")
	var settings: Node = root.get_node("Settings")
	reg.set("path", SCRATCH + "settings.cfg")
	sm.set("save_dir", SCRATCH + "saves/")
	reg.call("load_file")
	kb.call("load_binds")
	kb.call("refresh")
	_registry_tests(reg, settings)
	await _keybind_tests(reg, kb)
	# the hub, for saves, waypoints and the screens
	var hub: Node3D = (load(SCENE) as PackedScene).instantiate()
	hub.set_meta(&"flora_density", 0.25)
	root.add_child(hub)
	current_scene = hub
	for _i in 120:
		await physics_frame
	var player: CharacterBody3D = hub.get_node("Player")
	var hud: Node = hub.get_node("Hud")
	await _shake_test(reg, player)
	await _save_tests(sm, wps, player)
	await _waypoint_tests(sm, wps, player, hub)
	await _screen_tests(reg, kb, sm, hud, player)
	_check(hud.get("version_label") != null and str((hud.get("version_label") as Label).text).begins_with(FileAccess.get_file_as_string("res://VERSION.txt").strip_edges().split("\n")[0].strip_edges()), "version label in the corner",
		(hud.get("version_label") as Label).text if hud.get("version_label") else "-")
	await _cross_region_test(sm)
	_wipe(SCRATCH)
	print("MENUS %d/%d checks passed; RESULT %s" % [checks - fails, checks, "PASS" if fails == 0 else "FAIL"])
	quit(0 if fails == 0 else 1)


# --- settings registry --------------------------------------------------------------------------------------------

func _registry_tests(reg: Node, settings: Node) -> void:
	var defs: Array = reg.get("defs")
	var shown := 0
	for d: Dictionary in defs:
		if not bool(d["hidden"]):
			shown += 1
	var cats_ok := true
	for c: Array in SettingsRegistry.CATEGORIES:
		if (reg.call("defs_in", c[0]) as Array).size() < 3:
			cats_ok = false
	_check(shown >= 25 and cats_ok, "registry: %d settings as data, every tab has 3 or more" % shown)
	_check(str(reg.get("loaded_from")) == "" and is_equal_approx(float(reg.call("get_value", "fov")), 75.0), "no file: defaults")
	reg.call("set_value", "fov", 92.0)
	reg.call("set_value", "vol_music", 0.35)
	reg.call("save_now")
	var text := FileAccess.get_file_as_string(SCRATCH + "settings.cfg")
	_check(text.contains("schema_version=2") and text.contains("fov=92"), "saved with a schema_version", text.substr(0, 80).replace("\n", " | "))
	reg.call("load_file")
	_check(is_equal_approx(float(reg.call("get_value", "fov")), 92.0) and is_equal_approx(float(reg.call("get_value", "vol_music")), 0.35), "values come back after a reload")
	# the old F2 file (schema 1): [view] and [tweak]
	DirAccess.remove_absolute(SCRATCH + "settings.cfg.bak")
	_write(SCRATCH + "settings.cfg", "[view]\n\nfov=90.0\nmouse_sensitivity=0.004\n\n[tweak]\n\ninvert_y=true\nmax_fps=70.0\nvsync=false\ncam_distance=3.5\n")
	reg.call("load_file")
	_check(int(reg.get("migrated_from")) == 1 and is_equal_approx(float(reg.call("get_value", "fov")), 90.0) and bool(reg.call("get_value", "invert_y"))
		and is_equal_approx(float(reg.call("get_value", "max_fps")), 60.0) and not bool(reg.call("get_value", "vsync"))
		and is_equal_approx(float(settings.get("mouse_sensitivity")), 0.004), "old F2 file migrated (70 fps snaps to 60)",
		"fov %s fps %s sens %s" % [reg.call("get_value", "fov"), reg.call("get_value", "max_fps"), settings.get("mouse_sensitivity")])
	_check(FileAccess.get_file_as_string(SCRATCH + "settings.cfg").contains("schema_version=2") and FileAccess.get_file_as_string(SCRATCH + "settings.cfg.bak").contains("[tweak]"),
		"migrated file rewritten, the old one kept as .bak")
	# damaged main file -> .bak; unknown keys kept; wrong types and object syntax ignored
	_write(SCRATCH + "settings.cfg", "@@ half a file, no sections {{{")
	reg.call("load_file")
	_check(str(reg.get("loaded_from")) == "bak", "damaged settings file: loads the .bak", str(reg.get("loaded_from")))
	_write(SCRATCH + "settings.cfg", "[meta]\nschema_version=2\n[settings]\nfov=\"wide\"\nfuture_option=5\nui_scale=Object(GDScript,\"source_code\":\"x\")\nvol_master=0.5\n")
	reg.call("load_file")
	reg.call("save_now")
	var t2 := FileAccess.get_file_as_string(SCRATCH + "settings.cfg")
	_check(is_equal_approx(float(reg.call("get_value", "fov")), 75.0) and is_equal_approx(float(reg.call("get_value", "ui_scale")), 1.0)
		and is_equal_approx(float(reg.call("get_value", "vol_master")), 0.5) and t2.contains("future_option=5"),
		"wrong type -> default, object syntax skipped, unknown key kept")
	# presets and the old front
	reg.call("set_value", "graphics_preset", "low")
	var low_ok := is_equal_approx(float(reg.call("get_value", "render_scale")), 0.75) and str(reg.call("get_value", "msaa")) == "off"
	reg.call("set_value", "msaa", "8x")
	_check(low_ok and str(reg.call("get_value", "graphics_preset")) == "custom", "preset writes its members; a hand change makes it Custom")
	reg.call("set_value", "graphics_preset", "high")
	var got := [0]
	var on_changed := func() -> void: got[0] += 1
	settings.connect("changed", on_changed)
	settings.call("set_v", "render_scale", 0.8)
	settings.set("fov", 101.0)
	_check(is_equal_approx(float(settings.call("get_v", "render_scale")), 0.8) and is_equal_approx(float(reg.call("get_value", "fov")), 101.0) and got[0] >= 2,
		"old Settings API reads and writes the registry and still emits changed", "changed x%d" % got[0])
	settings.disconnect("changed", on_changed)
	reg.call("reset_all")
	_check(is_equal_approx(float(reg.call("get_value", "render_scale")), 1.0) and is_equal_approx(float(reg.call("get_value", "fov")), 75.0), "reset all")


# --- keybinds -----------------------------------------------------------------------------------------------------

func _keybind_tests(reg: Node, kb: Node) -> void:
	var binds: Dictionary = kb.get("binds")
	_check(int(((binds["move_forward"] as Array)[0] as Dictionary)["code"]) == KEY_W and (binds["quicksave"] as Array)[0] != null
		and (binds["skill_1"] as Array)[0] != null, "defaults from the input map (W, F5 quicksave, skill slots)")
	_check(str(kb.call("rebind", "jump", 1, {"t": "key", "code": KEY_U})) == "", "rebind jump slot 2 to U")
	await _frames(1)
	_key(KEY_U, true)
	await _frames(2)
	var j_ok := Input.is_action_pressed("jump")
	_key(KEY_U, false)
	await _frames(2)
	_check(j_ok and not Input.is_action_pressed("jump"), "U now jumps (input map updated)")
	var c: Array = kb.call("find_conflict", "use", 0, {"t": "key", "code": KEY_U})
	_check(c.size() == 2 and c[0] == "jump" and int(c[1]) == 1, "conflict found: U is jump's", str(c))
	kb.call("rebind", "use", 0, {"t": "key", "code": KEY_U}, true)
	binds = kb.get("binds")
	_check(int(((binds["use"] as Array)[0] as Dictionary)["code"]) == KEY_U and int(((binds["jump"] as Array)[1] as Dictionary)["code"]) == KEY_E,
		"swap: use = U, jump's slot gets E")
	var why_esc := str(kb.call("rebind", "jump", 0, {"t": "key", "code": KEY_ESCAPE}))
	var why_g := str(kb.call("rebind", "jump", 0, {"t": "key", "code": KEY_G}))
	var why_lmb := str(kb.call("rebind", "jump", 0, {"t": "mouse", "btn": MOUSE_BUTTON_LEFT}))
	_check(why_esc != "" and why_g != "" and why_lmb != "", "Esc, G and the left mouse button are refused", "%s / %s / %s" % [why_esc, why_g, why_lmb])
	_check(str(kb.call("rebind", "special", 1, {"t": "mouse", "btn": MOUSE_BUTTON_XBUTTON1})) == "" and str(kb.call("keys_text", "special")).contains("Mouse back"),
		"a side mouse button binds", str(kb.call("keys_text", "special")))
	# Shift chord: skill_3 = Shift+1, plain 1 (skill_1) blocked while Shift is held
	_check(str(kb.call("rebind", "skill_3", 0, {"t": "key", "code": KEY_1, "s": true})) == "", "bind Shift+1 to skill 3")
	_key(KEY_SHIFT, true, true)
	await _frames(2)
	_key(KEY_1, true, true)
	await _frames(2)
	var chord_ok := Input.is_action_pressed("skill_3") and not Input.is_action_pressed("skill_1")
	var blocked := int(kb.call("blocked_count"))
	_key(KEY_1, false, true)
	await _frames(1)
	_key(KEY_SHIFT, false)
	await _frames(2)
	_key(KEY_1, true)
	await _frames(2)
	var plain_ok := Input.is_action_pressed("skill_1") and not Input.is_action_pressed("skill_3")
	_key(KEY_1, false)
	await _frames(2)
	_check(chord_ok and blocked >= 1, "Shift+1 fires skill 3 only (plain 1 blocked while Shift is held)", "blocked %d" % blocked)
	_check(plain_ok and int(kb.call("blocked_count")) == 0, "plain 1 still fires skill 1 after Shift is let go")
	var bare: Dictionary = kb.call("record_from_event", _shift_event())
	_check(not bare.has("s") and int(bare["code"]) == KEY_SHIFT, "a bare Shift bind carries no Shift flag")
	# hold / toggle
	reg.call("set_value", "sprint_mode", "toggle")
	await _frames(1)
	_key(KEY_SHIFT, true, true)
	await _frames(2)
	_key(KEY_SHIFT, false)
	await _frames(2)
	var toggled_on := Input.is_action_pressed("run")
	_key(KEY_SHIFT, true, true)
	await _frames(2)
	_key(KEY_SHIFT, false)
	await _frames(2)
	_check(toggled_on and not Input.is_action_pressed("run"), "run in toggle mode: one press on, the next off")
	reg.call("set_value", "sprint_mode", "hold")
	await _frames(1)
	# persistence through settings.cfg, the live help, reset
	kb.call("save_binds")
	reg.call("save_now")
	var cfg := FileAccess.get_file_as_string(SCRATCH + "settings.cfg")
	reg.call("load_file")
	kb.call("load_binds")
	kb.call("refresh")
	binds = kb.get("binds")
	_check(cfg.contains("[input]") and cfg.contains("binds_version=1") and int(((binds["use"] as Array)[0] as Dictionary)["code"]) == KEY_U
		and bool(((binds["skill_3"] as Array)[0] as Dictionary).get("s", false)), "binds saved as text records with a version and loaded back")
	var help := str(kb.call("help_text"))
	_check(help.contains("U  use") or help.contains("U  use (holotable"), "F1 help shows the live keys", help.split("\n")[4].substr(0, 90))
	kb.call("reset_all")
	binds = kb.get("binds")
	_check(int(((binds["use"] as Array)[0] as Dictionary)["code"]) == KEY_E and (binds["jump"] as Array)[1] == null, "reset all keys")


func _shift_event() -> InputEventKey:
	var ev := InputEventKey.new()
	ev.physical_keycode = KEY_SHIFT
	ev.keycode = KEY_SHIFT
	ev.shift_pressed = true
	ev.pressed = true
	return ev


func _shake_test(reg: Node, player: CharacterBody3D) -> void:
	reg.call("set_value", "camera_shake", 0.0)
	await _frames(2)
	player.call("shake", 1.0)
	await _frames(2)
	var s0 := float(player.get("_shake"))
	reg.call("set_value", "camera_shake", 1.0)
	await _frames(30)
	player.call("shake", 1.0)
	await _frames(1)
	var s1 := float(player.get("_shake"))
	_check(s0 < 0.05 and s1 > 0.5, "camera shake setting: 0 = no shake, 100 % = full", "%.2f / %.2f" % [s0, s1])


# --- saves --------------------------------------------------------------------------------------------------------

func _save_tests(sm: Node, _wps: Node, player: CharacterBody3D) -> void:
	var at := Vector3(4.0, 0.05, 30.0)
	player.global_position = at
	player.rotation.y = deg_to_rad(40.0)
	await _frames(20)
	at = player.global_position
	_check(bool(sm.call("save_slot", "slot_1")), "save to slot 1")
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(SCRATCH + "saves/slot_1.json"))
	var ok := data is Dictionary and int((data as Dictionary)["meta"]["version"]) == int((sm.get_script() as GDScript).get_script_constant_map()["SAVE_VERSION"]) and (data as Dictionary).has("discoveries")   # charscreen (Oct 12): saves are v2 now
	_check(ok and str((data as Dictionary)["player"]["region_id"]) == "hub" and str((data as Dictionary)["meta"]["character"]) != "",
		"save file: version, sections, region, character", str((data as Dictionary).get("meta", {}) if data is Dictionary else "-").substr(0, 120))
	_check(str(sm.call("indicator_text")) == "Saved", "\"Saving…\" indicator says Saved", str(sm.call("indicator_text")))
	player.global_position = Vector3(-6.0, 0.1, 44.0)
	await _frames(10)
	sm.call("load_slot", "slot_1")
	await _frames(40)
	var back := player.global_position
	_check(Vector2(back.x - at.x, back.z - at.z).length() < 1.0, "load slot 1 puts the player back", "%s vs %s" % [back, at])
	# damaged main file -> .bak
	player.global_position = Vector3(2.0, 0.1, 34.0)
	await _frames(10)
	sm.call("save_slot", "slot_2")
	var first_spot := player.global_position
	player.global_position = Vector3(8.0, 0.1, 36.0)
	await _frames(10)
	sm.call("save_slot", "slot_2")
	_write(SCRATCH + "saves/slot_2.json", "{\"meta\": {\"versi")
	var r: Dictionary = sm.call("read_save", "slot_2")
	_check(not r.is_empty() and str(r["from"]) == "bak", "damaged save: reads the .bak", str(r.get("from", "-")))
	sm.call("load_slot", "slot_2")
	await _frames(40)
	_check(Vector2(player.global_position.x - first_spot.x, player.global_position.z - first_spot.z).length() < 1.0 and str((sm.get("last_load") as Dictionary).get("from", "")) == "bak",
		"loading the damaged slot lands at the backup's spot", str(player.global_position))
	# autosave rotation never touches a manual slot
	sm.call("save_slot", "slot_3")
	var manual := FileAccess.get_file_as_string(SCRATCH + "saves/slot_3.json")
	var written: Dictionary = {}
	for i in 7:
		written[str(sm.call("autosave", "test"))] = true
		await _frames(2)
	var files := DirAccess.get_files_at(SCRATCH + "saves/")
	var autos := 0
	for f: String in files:
		if f.begins_with("auto_") and f.ends_with(".json"):
			autos += 1
	_check(autos == 3 and written.size() == 3 and FileAccess.get_file_as_string(SCRATCH + "saves/slot_3.json") == manual,
		"7 autosaves rotate through auto_1..3 and leave slot 3 alone", "%d auto files, slots %s" % [autos, str(written.keys())])
	_check(str(sm.call("latest_slot")).begins_with("auto_"), "latest save is the newest autosave", str(sm.call("latest_slot")))
	# quicksave / quickload
	player.global_position = Vector3(-3.0, 0.1, 38.0)
	await _frames(10)
	var q_at := player.global_position
	sm.call("quicksave")
	player.global_position = Vector3(5.0, 0.1, 25.0)
	await _frames(10)
	sm.call("quickload")
	await _frames(40)
	_check(Vector2(player.global_position.x - q_at.x, player.global_position.z - q_at.z).length() < 1.0, "quicksave then quickload", str(player.global_position))


# --- saved locations ----------------------------------------------------------------------------------------------

func _waypoint_tests(sm: Node, wps: Node, player: CharacterBody3D, hub: Node3D) -> void:
	wps.set("touch_enabled", false)
	wps.call("reset_state")
	_check(bool(wps.call("is_unlocked", "waypoint.hub.clearing")) and int(wps.call("unlocked_count")) == 1, "new game: the Clearing is the first saved location")
	var touched := [""]
	var on_touch := func(id: String) -> void: touched[0] = id
	wps.connect("touched", on_touch)
	var hit: Array = wps.call("check_touch", "hub", Vector3(1.0, 0.0, 146.0))
	_check(hit.has(NEAR_WP) and bool(wps.call("is_unlocked", NEAR_WP)) and touched[0] == NEAR_WP,
		"walking within 8 m unlocks a place (Shardfang grounds; build-1-40 C0b: the gazebo place is retired)", str(hit))
	wps.disconnect("touched", on_touch)
	var far: Array = wps.call("check_touch", "hub", Vector3(-540.0, -30.0, 560.0))
	_check(not far.has("waypoint.hub.river") and not bool(wps.call("is_unlocked", "waypoint.hub.river")), "30 m away does not unlock (River bank)")
	player.global_position = Vector3(10.0, 0.1, 42.0)
	await _frames(10)
	var m: Dictionary = wps.call("mark_here")
	_check(not m.is_empty() and str(m["region_id"]) == "hub" and str(m["world_id"]) == "anima" and str(m["name"]).begins_with("Anima Hub"),
		"F6 mark: a saved location with its world and region", str(m.get("name", "-")))
	wps.call("rename_mark", str(m["id"]), "Picnic rock")
	_check(str((wps.call("get_waypoint", str(m["id"])) as Dictionary).get("name", "")) == "Picnic rock", "marks can be renamed")
	# saved with the game and back
	sm.call("save_slot", "slot_4")
	wps.call("reset_state")
	sm.call("load_slot", "slot_4")
	await _frames(30)
	_check(bool(wps.call("is_unlocked", NEAR_WP)) and not (wps.call("get_waypoint", str(m["id"])) as Dictionary).is_empty(),
		"unlocked places and marks come back with the save")
	wps.call("delete_mark", str(m["id"]))
	# respawn at the nearest unlocked one after a knockout
	var spot: Dictionary = wps.call("respawn_spot", Vector3(1.0, 0.0, 147.0), "hub")
	_check(str(spot.get("id", "")) == NEAR_WP, "nearest unlocked saved location to a spot", str(spot.get("id", "-")))
	player.global_position = Vector3(1.0, -2.0, 147.0)   # Shardfang grounds lie at about y -3.6; the hold lets the ground load
	await _frames(60)
	player.call("take_hit", {"amount": 99999.0, "kind": "heavy", "source": player, "dir": Vector3(0, 0, 1), "knockback": 0.0, "stagger": 1.0})
	await _frames(330)
	var p := player.global_position
	var combat: Node = player.get_node("combat")
	_check(bool(player.call("is_alive")) and Vector2(p.x - 0.0, p.z - 150.0).length() < 4.0 and bool(player.get("controls_enabled")),
		"knocked out: wakes at the nearest unlocked saved location (Shardfang grounds), not the clearing", "%s hp %.0f" % [p, float(combat.get("hp"))])
	# the map: markers and the Waypoints tab
	var map: Node = null
	for c: Node in hub.get_children():
		if c.get_script() and str((c.get_script() as Script).resource_path).ends_with("world_map_ui.gd"):
			map = c
	if map:
		map.call("set_open", true)
		map.call("_show_waypoints_tab", true)
		await _frames(3)
		_check(int(map.call("waypoint_rows")) >= 5, "M map: the Waypoints tab lists the saved locations", "%d rows" % int(map.call("waypoint_rows")))
		map.call("set_open", false)
		await _frames(2)
	else:
		_check(false, "M map found")
	wps.set("touch_enabled", true)


# --- the screens ----------------------------------------------------------------------------------------------------

func _screen_tests(reg: Node, kb: Node, sm: Node, hud: Node, player: CharacterBody3D) -> void:
	player.global_position = Vector3(0.0, 0.1, 30.0)
	await _frames(10)
	# Esc opens the pause menu (the scene pauses), focus is on Resume
	_key(KEY_ESCAPE, true)
	await _frames(1)
	_key(KEY_ESCAPE, false)
	await _frames(3)
	var stack: Node = hud.get("menu_stack")
	_check(bool(hud.call("is_menu_open")) and paused and str(stack.call("top_name")) == "pause", "Esc opens the pause menu and pauses the world")
	var pm: Control = stack.call("top")
	var btns: Dictionary = pm.get("buttons")
	_check(btns.size() == 8 and btns.has("title") and root.gui_get_focus_owner() == btns["resume"], "8 entries (v4.0: Return to title), focus on Resume (keyboard / gamepad ready)", str(btns.keys()))
	_key(KEY_DOWN, true)
	await _frames(1)
	_key(KEY_DOWN, false)
	await _frames(2)
	var f1 := root.gui_get_focus_owner()
	_check(f1 != null and f1 != btns["resume"] and f1 is Button, "arrow down moves the focus", str(f1.get("text")) if f1 else "-")
	# Settings: tabs from the registry, live apply, the keep-or-revert box
	stack.call("open_screen", "settings")
	await _frames(3)
	var ss: Control = stack.call("top")
	_check(str(stack.call("top_name")) == "settings" and (ss.get("_controls") as Dictionary).size() == (reg.call("defs_in", "display") as Array).size(),
		"Settings: the Display tab has a row per registry entry")
	var vol: HSlider = ss.call("control_for", "vol_master")
	vol.value = 0.4
	await _frames(1)
	_check(is_equal_approx(float(reg.call("get_value", "vol_master")), 0.4), "a slider applies live (master volume)")
	var before := str(reg.call("get_value", "window_mode"))
	var wm: OptionButton = ss.call("control_for", "window_mode")
	for i in wm.item_count:
		if str(wm.get_item_metadata(i)) == "borderless":
			wm.select(i)
			wm.item_selected.emit(i)
	_check(str(reg.call("get_value", "window_mode")) == before and (ss.get("pending") as Dictionary).has("window_mode"), "window mode waits for Apply")
	ss.call("_apply_pending")
	await _frames(2)
	var applied := str(reg.call("get_value", "window_mode")) == "borderless" and str(stack.call("top_name")) == "dialog"
	var dlg: Control = stack.call("top")
	dlg.set("seconds_left", 0.05)
	await _frames(10)
	_check(applied and str(reg.call("get_value", "window_mode")) == before and str(stack.call("top_name")) == "settings",
		"Apply, then the 15 s keep box runs out and reverts by itself", "now %s" % reg.call("get_value", "window_mode"))
	_key(KEY_ESCAPE, true)
	await _frames(1)
	_key(KEY_ESCAPE, false)
	await _frames(3)
	_check(str(stack.call("top_name")) == "pause", "Esc goes back one screen")
	# Controls: capture a key, conflict, swap
	stack.call("open_screen", "controls")
	await _frames(3)
	var cs: Control = stack.call("top")
	cs.call("_start_capture", "jump", 1)
	await _frames(12)
	_key(KEY_K, true)
	await _frames(1)
	_key(KEY_K, false)
	await _frames(3)
	var conflict_box := str(stack.call("top_name")) == "dialog"
	if conflict_box:
		var d2: Control = stack.call("top")
		(d2.call("first_focus") as Button).pressed.emit()   # Swap
		await _frames(2)
	var binds: Dictionary = kb.get("binds")
	_check(conflict_box and int(((binds["jump"] as Array)[1] as Dictionary).get("code", 0)) == KEY_K and (binds["win_professions"] as Array)[0] == null,
		"Controls: K for jump asks to swap (K opens Professions since Oct 14), swap moves it", str(binds["win_professions"]))
	cs.call("_start_capture", "attack", 1)
	await _frames(12)
	_key(KEY_ESCAPE, true)
	await _frames(1)
	_key(KEY_ESCAPE, false)
	await _frames(3)
	_check(str(stack.call("top_name")) == "controls" and (cs.get("capturing") as Array).is_empty(), "Esc cancels a capture (and stays on Controls)")
	_check(str((hud.get("help_panel").get_child(0) as Label).text).contains("K  jump") or str(kb.call("keys_text", "jump")).contains("K"),
		"F1 help follows the new key", str(kb.call("keys_text", "jump")))
	kb.call("reset_all")
	stack.call("back")
	await _frames(2)
	# Save / Load screens
	stack.call("open_screen", "save")
	await _frames(3)
	var sv: Control = stack.call("top")
	var sb: Dictionary = sv.get("slot_buttons")
	_check(sb.has("slot_5") and not (sb["slot_5"] as Button).disabled and (sb["auto_1"] as Button).disabled, "Save screen: 5 slots + quicksave; autosave slots are the game's")
	(sb["slot_5"] as Button).pressed.emit()
	await _frames(3)
	_check(FileAccess.file_exists(SCRATCH + "saves/slot_5.json"), "Save here on an empty slot saves at once")
	sb = sv.get("slot_buttons")
	(sb["slot_5"] as Button).pressed.emit()
	await _frames(3)
	_check(str(stack.call("top_name")) == "dialog", "saving over a used slot asks first")
	stack.call("back")
	await _frames(2)
	stack.call("back")
	await _frames(2)
	stack.call("open_screen", "load")
	await _frames(3)
	var ld: Control = stack.call("top")
	var lb: Dictionary = ld.get("slot_buttons")
	_check(not (lb["slot_1"] as Button).disabled and not (lb["quick"] as Button).disabled and lb.size() == 9, "Load screen: 9 slots, the saved ones loadable")
	stack.call("back")
	await _frames(2)
	# gamepad: A on the focused Resume closes the menu
	(btns["resume"] as Button).grab_focus()
	await _frames(1)
	_joy(JOY_BUTTON_A, true)
	await _frames(1)
	_joy(JOY_BUTTON_A, false)
	await _frames(3)
	_check(not bool(hud.call("is_menu_open")) and not paused, "gamepad A on Resume: the menu closes and the world runs again")
	# F2 opens straight on Settings, Esc twice closes
	hud.call("toggle_settings")
	await _frames(3)
	_check(bool(hud.call("is_menu_open")) and str(stack.call("top_name")) == "settings" and paused, "F2 opens the Settings screen (paused)")
	stack.call("resume")
	await _frames(3)
	_check(not paused and not bool(hud.call("is_menu_open")), "resume from Settings")
	_check(sm != null, "save manager present")



# --- loading a save made in another region --------------------------------------------------------------------------

## A save made in Sefarrun, loaded from the hub, goes through the portal and lands on its own spot (the main plaza),
## not on the region's arrival pad (Traveller's Landing, 580 m away), with the saved health.
func _cross_region_test(sm: Node) -> void:
	var plaza := Vector3(0.0, 0.0, 0.0)
	var data := {"meta": {"version": 1, "game": "Immersive Anima", "kind": "manual", "slot": "slot_5", "saved_at": "test",
		"saved_unix": 1.0, "playtime_s": 12.0, "region_id": "nile", "region_name": "Sefarrun", "location": "Main plaza", "character": "korvax"},
		"player": {"world_id": "anima", "region_id": "nile", "position": [plaza.x, plaza.y, plaza.z], "facing_deg": 0.0,
			"character": "korvax", "health": 50.0, "max_health": 220.0, "third_person": true},
		"discoveries": {"waypoints": ["waypoint.hub.clearing"], "regions_visited": ["hub", "nile"]}, "waypoints": {"custom": []},
		"inventory": {}, "building": {}, "quests": {}}
	_write(SCRATCH + "saves/slot_5.json", JSON.stringify(data))
	var at_load := [-1.0]   # health when the load finished (regen raises it again a moment later)
	var on_loaded := func(_slot: String, good: bool, _info: String) -> void:
		var pl := get_first_node_in_group(&"player") as Node3D
		if good and pl and pl.get_node_or_null(^"combat"):
			at_load[0] = float(pl.get_node("combat").get("hp"))
	sm.connect("loaded", on_loaded)
	var ok: bool = sm.call("load_slot", "slot_5")
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 150000:
		await process_frame
		var cs := current_scene
		if not AnimaTravel.is_busy() and cs and cs.has_meta(&"region_id") and str(cs.get_meta(&"region_id")) == "nile":
			break
	for _i in 120:
		await physics_frame
	var p := get_first_node_in_group(&"player") as Node3D
	var region := str(current_scene.get_meta(&"region_id")) if current_scene and current_scene.has_meta(&"region_id") else "?"
	var d := Vector2(p.global_position.x - plaza.x, p.global_position.z - plaza.z).length() if p else -1.0
	var hp := float(at_load[0])
	_check(ok and region == "nile" and p != null and d >= 0.0 and d < 4.0, "a save made in Sefarrun loads through the portal onto its spot, not the landing pad",
		"region %s, %.1f m from the plaza, %.1f s" % [region, d, float(Time.get_ticks_msec() - t0) / 1000.0])
	_check(absf(hp - 50.0) < 0.5 and bool(root.get_node("Waypoints").call("is_unlocked", "waypoint.hub.clearing")), "the save's health and discoveries come with it", "hp %.1f" % hp)
