extends SceneTree
## Start screen and loading screen test (start, Oct 12, 2026).
##   godot --headless --debug --fixed-fps 60 --path <proj> --script res://tests/test_start_screen.gd
## 1) the start scene is the project's entry point; the skip switches (project setting, player setting) say "skip"
## 2) the start screen with a scratch roster and fake saves: Continue is the newest save's character, Characters lists
##    the roster (+ New opens the create flow, a bad name is refused, a good one is made), Load lists the slots with the
##    right names, keys (Enter, Esc) work, Esc on the first page does not quit, Quit asks first, Settings opens
## 3) the loading screen: the tip and art lists load from data, the bar's number goes 0 -> 1 and never back, it never
##    shows for less than 0.6 s, a failed threaded load falls back to a plain load (logged once)
## 4) playing: a character without a save starts at the hub; a save loads the right character at the saved spot with
##    the screen up meanwhile (player held still and unhurt while it shows, free again after)
## 5) the skip switch boots the hub with no start screen; region travel (hub -> Sefarrun) goes through the loader and
##    lands on the region's arrival point
## Autoloads are reached through root.get_node (this file compiles before they exist). Script errors and warnings
## from our files are collected and fail the run.

const START := "res://scenes/ui/start_screen.tscn"
const PROBE := "res://tests/start_probe.tscn"
const HUB := "res://scenes/hub/hub_main.tscn"
const DIR := "user://start_test"
const OURS: Array[String] = ["scripts/ui/loader.gd", "scripts/ui/loading_screen.gd", "scripts/ui/start_screen.gd",
	"scripts/ui/start_body_source.gd", "tests/test_start_screen.gd", "scripts/travel/travel_portal.gd"]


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
var roster: Node
var saves: Node
var loader: Node
var settings: Node
var a_uid := ""
var b_uid := ""
var c_uid := ""


func _initialize() -> void:
	catcher.files = OURS
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("START %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _frames(n: int) -> void:
	for _i in n:
		await process_frame


func _key(k: Key) -> void:
	for down: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = k
		ev.physical_keycode = k
		ev.pressed = down
		root.push_input(ev)
		await process_frame


## Real seconds (loads take real time whatever --fixed-fps says).
func _wait_until(cond: Callable, seconds: float) -> bool:
	var t0 := Time.get_ticks_msec()
	while float(Time.get_ticks_msec() - t0) / 1000.0 < seconds:
		if cond.call():
			return true
		await process_frame
	return bool(cond.call())


func _auto_files() -> String:
	var names := PackedStringArray()
	for f: String in DirAccess.get_files_at(DIR + "/saves"):
		if f.begins_with("auto_") and f.ends_with(".json"):
			names.append("%s:%d" % [f, int(FileAccess.get_modified_time(DIR + "/saves/" + f))])
	names.sort()
	return ",".join(names)


func _write_save(id: String, uid: String, nm: String, body: String, place: String, unix: float, pos: Array, played: float) -> void:
	var d := {"meta": {"version": 2, "game": "Immersive Anima", "game_version": "v3.3", "kind": "manual", "slot": id, "saved_at": "2026-10-12 18:%02d:00" % int(fposmod(unix, 59.0)),
		"saved_unix": unix, "playtime_s": played, "region_id": "hub", "region_name": "Anima Hub", "location": place, "character": body, "character_name": nm,
		"roster_uid": uid, "thumbnail": id + ".png"},
		"player": {"world_id": "anima", "region_id": "hub", "position": pos, "facing_deg": 90.0, "character": body, "health": 100.0, "max_health": 100.0,
		"third_person": true, "roster_uid": uid, "character_name": nm, "character_playtime_s": played},
		"discoveries": {"waypoints": [], "regions_visited": ["hub"]}, "waypoints": {"custom": []}, "inventory": {}, "building": {}, "quests": {}}
	var f := FileAccess.open(DIR + "/saves/" + id + ".json", FileAccess.WRITE)
	f.store_string(JSON.stringify(d, " "))
	f.close()


func _run() -> void:
	await process_frame
	root.get_node("Settings").call("set_v", "show_test_bodies", true)   # v4.0 (bugs40): these checks use the test bodies
	roster = root.get_node("CharacterRoster")
	saves = root.get_node("SaveManager")
	loader = root.get_node("Loader")
	settings = root.get_node("SettingsRegistry")
	OS.execute("rm", ["-rf", ProjectSettings.globalize_path(DIR)])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR + "/saves"))
	roster.set("path", DIR + "/roster.json")
	roster.call("load_roster")
	saves.set("save_dir", DIR + "/saves/")
	saves.set("autosave_enabled", false)
	ProjectSettings.set_setting("anima/flora/density", 0.25)   # a lighter hub for the test
	ProjectSettings.set_setting("anima/flora/jungle_radius", 300.0)

	# --- 1) the entry point and the skip switches ---
	_check(str(ProjectSettings.get_setting("application/run/main_scene")) == START, "the start screen is the project's main scene", str(ProjectSettings.get_setting("application/run/main_scene")))
	_check(ResourceLoader.exists(START) and ResourceLoader.exists("res://scenes/ui/loading_screen.tscn"), "both scenes exist")
	_check(not bool(loader.call("skip_start_requested")), "by default the start screen is not skipped")
	settings.call("set_value", "skip_start_screen", true)
	var by_setting := bool(loader.call("skip_start_requested"))
	settings.call("set_value", "skip_start_screen", false)
	ProjectSettings.set_setting("anima/start/skip_start_screen", true)
	var by_project := bool(loader.call("skip_start_requested"))
	ProjectSettings.set_setting("anima/start/skip_start_screen", false)
	_check(by_setting and by_project and not bool(loader.call("skip_start_requested")), "Settings > Skip the start screen and the project setting both skip it (and switch off again)", "%s %s" % [by_setting, by_project])
	_check(bool((settings.call("get_def", "skip_start_screen") as Dictionary).get("category", "") == "interface") and (settings.call("get_def", "skip_start_screen") as Dictionary).get("default") == false, "the setting is in Interface and off by default")

	# --- 2) the start screen: a fresh install first ---
	var ss := (load(START) as PackedScene).instantiate() as Control
	ss.set_meta(&"no_skip", true)
	root.add_child(ss)
	current_scene = ss
	await _frames(4)
	_check((ss.get("continue_button") == null) and (ss.get("main_buttons") as Dictionary).has("new"), "a fresh install: no Continue card, a 'Start a new character' button instead")
	var ver := ss.find_child("VersionLabel", true, false) as Label
	_check(ver != null and ver.text.begins_with("v") and ss.find_child("Emblem", true, false) == null and ss.find_child("Title", true, false) != null,
		"title and version are present; retired crest is absent", ver.text if ver else "")
	_check(ss.find_child("petals", true, false) != null, "the petal layer is there (the Character screen's, same setting)")
	# roster + saves
	var ra: Dictionary = roster.call("create", "Kira Vale", "korvax_card")
	var rb: Dictionary = roster.call("create", "Drak", "s09_drak")
	var rc: Dictionary = roster.call("create", "Big Gorr", "gorran_card")
	a_uid = str(ra["uid"])
	b_uid = str(rb["uid"])
	c_uid = str(rc["uid"])
	roster.call("switch_to", a_uid)
	var now := Time.get_unix_time_from_system()
	_write_save("slot_1", a_uid, "Kira Vale", "korvax_card", "Garage", now - 3000.0, [0.0, 0.0, 0.0], 5400.0)
	_write_save("auto_1", b_uid, "Drak", "s09_drak", "Gazebo", now - 100.0, [4.0, 0.0, 28.0], 7300.0)
	_write_save("quick", a_uid, "Kira Vale", "korvax_card", "Clearing", now - 900.0, [-3.0, 0.0, 30.0], 5600.0)
	var f := FileAccess.open(DIR + "/saves/slot_2.json", FileAccess.WRITE)   # a damaged one with no backup
	f.store_string("{ damaged")
	f.close()
	ss.call("show_page", "main")
	await _frames(4)
	var t: Dictionary = ss.call("continue_target")
	_check(str(t.get("slot", "")) == "auto_1" and str(t.get("uid", "")) == b_uid and str(t.get("name", "")) == "Drak", "Continue picks the newest save's character", "%s / %s" % [t.get("slot", ""), t.get("name", "")])
	var cb := ss.get("continue_button") as Button
	_check(cb != null and cb.find_child("Picture", true, false) != null and (cb.find_child("Picture", true, false) as TextureRect).texture != null, "the Continue card shows a portrait")
	var texts := PackedStringArray()
	for l: Node in cb.find_children("*", "Label", true, false):
		texts.append((l as Label).text)
	var joined := " | ".join(texts)
	_check(joined.contains("Drak") and joined.contains("Gazebo") and joined.contains("2 h 01 m") and joined.contains("Autosave 1"), "the Continue card has name, place, play time and the save", joined)
	_check(root.get_viewport().gui_get_focus_owner() == cb, "keyboard / gamepad focus starts on Continue")
	var caught := []
	ss.set("launch", func(o: Dictionary) -> void: caught.append(o))
	cb.emit_signal("pressed")
	_check(caught.size() == 1 and str((caught[0] as Dictionary).get("slot", "")) == "auto_1" and str((caught[0] as Dictionary).get("uid", "")) == b_uid, "Continue starts that save as that character in one press", str(caught))
	# Characters
	(ss.get("main_buttons") as Dictionary)["characters"].emit_signal("pressed")
	await _frames(3)
	var cbtn: Dictionary = ss.get("char_buttons")
	_check(str(ss.get("page")) == "characters" and cbtn.size() == 3 and cbtn.has(a_uid) and cbtn.has(b_uid) and cbtn.has(c_uid), "Characters lists the roster as cards", "%d cards" % cbtn.size())
	var names := PackedStringArray()
	for u: Variant in cbtn:
		for l: Node in (cbtn[u] as Button).find_children("*", "Label", true, false):
			names.append((l as Label).text)
	_check(" ".join(names).contains("Kira Vale") and " ".join(names).contains("Drak") and " ".join(names).contains("Big Gorr"), "each card shows its character's name", " ".join(names))
	_check(ss.get("new_card_button") != null, "a New card follows the characters")
	var info := ss.find_child("Info", true, false) as Label
	_check(info != null and info.text.contains("continues from") , "the page says what Play will do", info.text if info else "")
	# pick another, then again to play it (it has no save: starts at the hub)
	caught.clear()
	(cbtn[c_uid] as Button).emit_signal("pressed")
	await _frames(3)
	var info2 := ss.find_child("Info", true, false) as Label
	_check(str(ss.get("selected")) == c_uid and info2 != null and info2.text.contains("starts at the hub") and caught.is_empty(), "one press picks (no save: 'starts at the hub')", info2.text if info2 else "")
	(ss.get("char_buttons") as Dictionary)[c_uid].emit_signal("pressed")
	await _frames(1)
	_check(caught.size() == 1 and (caught[0] as Dictionary).has("uid") and str((caught[0] as Dictionary)["uid"]) == c_uid and not (caught[0] as Dictionary).has("slot"), "pressing the picked card again plays it", str(caught))
	caught.clear()
	(ss.get("char_buttons") as Dictionary)[a_uid].emit_signal("pressed")
	await _frames(3)
	(ss.get("play_button") as Button).emit_signal("pressed")
	await _frames(1)
	_check(caught.size() == 1 and str((caught[0] as Dictionary)["uid"]) == a_uid, "the Play button plays the picked one", str(caught))
	# New: the create flow
	(ss.get("new_card_button") as Button).emit_signal("pressed")
	await _frames(3)
	var ne := ss.get("name_edit") as LineEdit
	_check(str(ss.get("page")) == "new" and ne != null and ss.find_child("ChooseBody", true, false) != null, "New opens the create flow (name box and body picker)")
	_check(root.get_viewport().gui_get_focus_owner() == ne, "the name box has focus")
	var why := str(ss.call("create_character"))
	_check(why != "", "an empty name is refused", why)
	ne.text = "kira vale"
	why = str(ss.call("create_character"))
	_check(why.contains("already"), "a name another character has is refused", why)
	var chooser: Node = ss.call("open_chooser")
	await _frames(3)
	_check(chooser != null and is_instance_valid(chooser) and str(chooser.get("mode")) == "choose" and (chooser.get("controller").get("records") as Dictionary).size() >= 6, "Choose a body opens the body picker with every body", "%d bodies" % ((chooser.get("controller").get("records") as Dictionary).size() if chooser else 0))
	chooser.call("choose", "s19_valka")
	await _frames(3)
	_check(str(ss.get("new_body")) == "s19_valka" and not is_instance_valid(chooser), "picking a body sets it and closes the picker", str(ss.get("new_body")))
	ne = ss.get("name_edit") as LineEdit
	ne.text = "Valka"
	why = str(ss.call("create_character"))
	var made: Dictionary = roster.call("get_character", str(ss.get("selected")))
	_check(why == "" and str(made.get("name", "")) == "Valka" and str(made.get("body", "")) == "s19_valka" and str(ss.get("page")) == "characters" and int(roster.call("count")) == 4,
		"a good name and body makes the character and returns to Characters with it picked", "%s %s" % [why, made.get("body", "")])
	# Esc
	await _key(KEY_ESCAPE)
	_check(str(ss.get("page")) == "main" and is_instance_valid(ss) and not ss.has_node("QuitBox"), "Esc goes back a page")
	await _key(KEY_ESCAPE)
	_check(str(ss.get("page")) == "main" and is_instance_valid(ss) and not ss.has_node("QuitBox"), "Esc on the first page does nothing (the game is still running, no quit box)")
	# keys: Enter on Characters
	(ss.get("main_buttons") as Dictionary)["characters"].grab_focus()
	await _key(KEY_ENTER)
	await _frames(2)
	_check(str(ss.get("page")) == "characters", "Enter on a focused button presses it")
	ss.call("show_page", "main")
	await _frames(2)
	# Load
	(ss.get("main_buttons") as Dictionary)["load"].emit_signal("pressed")
	await _frames(3)
	var sb: Dictionary = ss.get("slot_buttons")
	_check(str(ss.get("page")) == "load" and sb.has("auto_1") and sb.has("slot_1") and sb.has("quick") and sb.has("slot_2") and sb.size() == 4, "Load lists every slot that has a save (and the damaged one)", str(sb.keys()))
	_check((sb["slot_2"] as Button).disabled and not (sb["auto_1"] as Button).disabled, "a save that can't be read is shown but can't be pressed")
	var order := (ss.get("slot_buttons") as Dictionary).keys()
	var first_row := ""
	var scroll := ss.find_child("Scroll", true, false)
	for ch: Node in scroll.get_child(0).get_children():
		if ch is Button and first_row == "":
			first_row = ch.name
	_check(first_row == "slot_auto_1" or first_row == "slot_slot_2", "the newest save is first", first_row + " " + str(order))
	var rows := PackedStringArray()
	for l: Node in (sb["auto_1"] as Button).find_children("*", "Label", true, false):
		rows.append((l as Label).text)
	var row_text := " | ".join(rows)
	_check(row_text.contains("Autosave 1") and row_text.contains("Drak") and row_text.contains("Gazebo") and row_text.contains("2 h 01 m"), "a slot card has its name, character, place and play time", row_text)
	caught.clear()
	(sb["slot_1"] as Button).emit_signal("pressed")
	_check(caught.size() == 1 and str((caught[0] as Dictionary)["slot"]) == "slot_1", "pressing a slot loads that slot", str(caught))
	ss.call("show_page", "main")
	await _frames(2)
	# Quit asks first, Settings opens
	(ss.get("main_buttons") as Dictionary)["quit"].emit_signal("pressed")
	await _frames(3)
	_check(ss.has_node("QuitBox") and is_instance_valid(ss), "Quit asks first (the game is still running)")
	await _key(KEY_ESCAPE)
	await _frames(2)
	_check(not ss.has_node("QuitBox"), "Esc closes the quit box")
	var st: Node = ss.get("stack")
	(ss.get("main_buttons") as Dictionary)["settings"].emit_signal("pressed")
	await _frames(4)
	_check(bool(st.call("is_open")) and str(st.call("top_name")) == "settings", "Settings opens the settings screen over the start screen")
	await _key(KEY_ESCAPE)
	await _frames(3)
	_check(not bool(st.call("is_open")) and str(ss.get("page")) == "main", "Esc closes settings and the start screen is back")

	# --- 3) the loading screen on its own ---
	var screen_pre: Node = (load("res://scenes/ui/loading_screen.tscn") as PackedScene).instantiate()
	root.add_child(screen_pre)
	await _frames(2)
	var tips: Array = screen_pre.get("tips")
	var art: Array = screen_pre.get("art")
	var art_ok := art.size() >= 8 and art.all(func(e: Variant) -> bool: return ResourceLoader.exists(str((e as Dictionary)["path"])))
	_check(tips.size() >= 12 and tips.all(func(s: Variant) -> bool: return str(s).length() > 10), "the tip list loads from data/ui/tips.json", "%d tips" % tips.size())
	_check(art_ok, "the art list loads from data/ui/loading_art.json and every picture exists", "%d pictures" % art.size())
	var four_cards := 0
	for e: Variant in art:
		if str((e as Dictionary)["path"]).contains("/cards/"):
			four_cards += 1
	_check(four_cards >= 4 and art.filter(func(e: Variant) -> bool: return str((e as Dictionary)["path"]).contains("charscreen_")).size() == 4, "it starts with the character cards and the four charscreen concept pictures", "%d cards" % four_cards)
	var tip_texts := {}
	for i in tips.size():
		tip_texts[tips[i]] = true
	_check(tip_texts.size() == tips.size() and tips.any(func(s: Variant) -> bool: return str(s).contains("holo table")) and tips.any(func(s: Variant) -> bool: return str(s).contains("F12")), "tips are about the real controls and there are no duplicates")
	screen_pre.queue_free()
	await _frames(2)
	# progress, minimum time, fade, fallback through a quick scene change
	var samples: Array[float] = []
	loader.connect("progress_changed", func(v: float) -> void: samples.append(v))
	var shown_n := [0]
	loader.connect("shown", func() -> void: shown_n[0] += 1)
	var t0 := Time.get_ticks_msec()
	var ok_change: bool = await loader.call("change_scene", PROBE, {"title": "Probe", "caption": "Loading", "lore": "A test place."})
	var took := float(Time.get_ticks_msec() - t0) / 1000.0
	var mono := true
	for i in range(1, samples.size()):
		if samples[i] < samples[i - 1] - 0.0001:
			mono = false
	_check(ok_change, "the loader switched scene", str(ok_change))
	_check(samples.size() >= 3 and samples[0] == 0.0 and absf(samples[samples.size() - 1] - 1.0) < 0.0001 and mono, "the bar's number goes from 0 to 1 and never back", "%d samples, first %.2f, last %.2f" % [samples.size(), samples[0] if samples.size() > 0 else -1.0, samples[samples.size() - 1] if samples.size() > 0 else -1.0])
	_check(float(loader.get("last_shown_seconds")) >= 0.6, "the screen never shows for less than 0.6 s (game time)", "%.2f s on screen (%.2f s of real time)" % [loader.get("last_shown_seconds"), took])
	_check(not bool(loader.get("showing")) and shown_n[0] == 1, "the screen is gone afterwards and showed once")
	_check(current_scene != null and current_scene.name == "StartProbe", "the new scene is the one being played", str(current_scene.name) if current_scene else "none")
	# fallback
	loader.set("simulate_threaded_failure", PackedStringArray([PROBE]))
	var log_before := (loader.get("fallback_log") as Array).size()
	var ok2: bool = await loader.call("change_scene", PROBE, {"title": "Probe"})
	var ok3: bool = await loader.call("change_scene", PROBE, {"title": "Probe"})
	_check(ok2 and ok3 and (loader.get("fallback_log") as Array).size() == log_before + 1, "a failed threaded load falls back to a plain load and logs once", str(loader.get("fallback_log")))
	loader.set("simulate_threaded_failure", PackedStringArray())
	var missing: bool = await loader.call("change_scene", "res://nothing_here.tscn", {})
	_check(not missing and not bool(loader.get("showing")), "a scene that can't be loaded at all returns false and the screen goes away")

	# --- 4) playing from the start screen ---
	var ss2 := (load(START) as PackedScene).instantiate() as Control
	ss2.set_meta(&"no_skip", true)
	root.add_child(ss2)
	current_scene.queue_free()
	current_scene = ss2
	await _frames(3)
	var prog2: Array[float] = []
	loader.connect("progress_changed", func(v: float) -> void: prog2.append(v))
	var seen := {"showing": false, "controls_off": false, "unhurt": false, "ever_player": false}
	var done := [false, false]
	saves.set("autosave_enabled", true)   # the real game autosaves on arriving somewhere: launching must not make one
	var auto_before := _auto_files()
	var go := func() -> void:
		done[1] = await loader.call("start_game", {"slot": "auto_1"})
		done[0] = true
	go.call()
	var hurt_tried := false
	var hp0 := -1.0
	var tstart := Time.get_ticks_msec()
	while not done[0] and float(Time.get_ticks_msec() - tstart) / 1000.0 < 150.0:
		await process_frame
		if bool(loader.get("showing")):
			seen["showing"] = true
		var pl := get_first_node_in_group(&"player") as CharacterBody3D
		if pl and bool(loader.get("showing")):
			seen["ever_player"] = true
			if bool(pl.get("controls_enabled")) == false:
				seen["controls_off"] = true
			var cmb := pl.get_node_or_null(^"combat")
			if cmb and not hurt_tried:
				hurt_tried = true
				hp0 = float(cmb.get("hp"))
				cmb.call("take_hit", {"amount": 30.0, "dir": Vector3.ZERO, "knockback": 0.0})
				seen["unhurt"] = is_equal_approx(float(cmb.get("hp")), hp0)
	await _frames(6)
	var hub := current_scene
	var player := get_first_node_in_group(&"player") as CharacterBody3D
	_check(bool(done[0]) and bool(done[1]) and hub != null and hub.scene_file_path == HUB, "starting a save loads the hub through the loader", str(hub.scene_file_path) if hub else "none")
	_check(seen["showing"] and seen["ever_player"] and seen["controls_off"], "the player is held still while the screen shows", str(seen))
	_check(hurt_tried and seen["unhurt"], "the player can't be hurt while the screen shows", "hp %s" % hp0)
	_check(player != null and bool(player.get("controls_enabled")) and not bool(loader.get("showing")), "the player is free once it is gone")
	await _frames(150)
	_check(_auto_files() == auto_before, "launching a save makes no autosave of its own (the real autosaves stay)", "%s -> %s" % [auto_before, _auto_files()])
	saves.set("autosave_enabled", false)
	var want := Vector3(4.0, 0.0, 28.0)
	var flat := 999.0
	if player:
		flat = Vector2(player.global_position.x - want.x, player.global_position.z - want.z).length()
	_check(flat < 5.0, "the save's spot is where the player stands", "%.2f m off, at %s" % [flat, str(player.global_position) if player else "?"])
	_check(str(roster.get("active_uid")) == b_uid, "the save's character is the one playing", str(roster.get("active_uid")))
	var last := -1.0
	if prog2.size() > 0:
		last = prog2[prog2.size() - 1]
	_check(prog2.size() > 5 and prog2[0] == 0.0 and absf(last - 1.0) < 0.0001, "the hub's own load reported progress from 0 to 1", "%d samples" % prog2.size())
	# a character with no save: the hub's own spawn, the roster character playing, and still no autosave of its own
	saves.set("autosave_enabled", true)
	saves.set("_last_auto_ms", -1000000)   # as at a fresh launch: no autosave made in the last minute
	var auto_b2 := _auto_files()
	var ok_c: bool = await loader.call("start_game", {"uid": c_uid})
	await _frames(150)
	saves.set("autosave_enabled", false)
	var pl_c := get_first_node_in_group(&"player") as CharacterBody3D
	_check(ok_c and current_scene != null and current_scene.scene_file_path == HUB and str(roster.get("active_uid")) == c_uid and pl_c != null and bool(pl_c.get("controls_enabled")),
		"a character without a save starts in the hub as themselves, free to move", "%s %s" % [roster.get("active_uid"), str(pl_c.global_position) if pl_c else "?"])
	_check(pl_c != null and absf(pl_c.global_position.y) < 0.5 and Vector2(pl_c.global_position.x, pl_c.global_position.z).distance_to(Vector2(0.0, 26.0)) < 3.0, "...at the hub's own spawn (build-1-40 A1: the clearing centre on the terrain, no garage)", str(pl_c.global_position) if pl_c else "?")
	_check(_auto_files() == auto_b2, "...and that start makes no autosave either", "%s -> %s" % [auto_b2, _auto_files()])
	_check(str(loader.call("latest_slot_of", c_uid)) == "" and str(loader.call("latest_slot_of", a_uid)) == "quick", "the newest save of a character is found (and none for one without)", str(loader.call("latest_slot_of", a_uid)))

	# --- 5) travel through the loader ---
	var shown_before: int = shown_n[0]
	var travel_samples: Array[float] = []
	loader.connect("progress_changed", func(v: float) -> void: travel_samples.append(v))
	var travel_cls: Script = load("res://scripts/travel/anima_travel.gd")
	var started: bool = bool(travel_cls.call("go", self, "nile"))
	_check(started, "region travel starts through AnimaTravel.go")
	var during := {"showing": false, "controls_off": false}
	tstart = Time.get_ticks_msec()
	while float(Time.get_ticks_msec() - tstart) / 1000.0 < 150.0:
		await process_frame
		if bool(loader.get("showing")):
			during["showing"] = true
			var pl2 := get_first_node_in_group(&"player") as CharacterBody3D
			if pl2 and not bool(pl2.get("controls_enabled")):
				during["controls_off"] = true
		if not bool(travel_cls.call("is_busy")):
			break
	await _frames(10)
	var pts: Script = load("res://planet_view/travel_points.gd")
	var want_xf: Transform3D = pts.call("arrival_transform", "nile")
	var p2 := get_first_node_in_group(&"player") as CharacterBody3D
	var off2 := 999.0
	if p2:
		off2 = Vector2(p2.global_position.x - want_xf.origin.x, p2.global_position.z - want_xf.origin.z).length()
	_check(shown_n[0] == shown_before + 1 and during["showing"] and during["controls_off"], "the loading screen showed during the trip with the player held", str(during))
	_check(current_scene != null and current_scene.scene_file_path == pts.call("scene_path", "nile") and off2 < 6.0, "the trip landed on the region's arrival point", "%.2f m off" % off2)
	var tlast := -1.0
	if travel_samples.size() > 0:
		tlast = travel_samples[travel_samples.size() - 1]
	_check(travel_samples.size() > 3 and absf(tlast - 1.0) < 0.0001, "the trip's bar reached full", "%d samples, last %.2f" % [travel_samples.size(), tlast])
	# Oct 15: the loading screen fades out with Echo's swirl after arrival; give it up to 6 s before judging
	var tfree := Time.get_ticks_msec()
	while (bool(loader.get("showing")) or (p2 != null and not bool(p2.get("controls_enabled")))) and Time.get_ticks_msec() - tfree < 6000:
		await process_frame
	_check(not bool(loader.get("showing")) and p2 != null and bool(p2.get("controls_enabled")), "after the trip the screen is gone and the player is free", "after %.1f s" % (float(Time.get_ticks_msec() - tfree) / 1000.0))

	# --- the skip switch boots the hub with no start screen ---
	var ss3 := (load(START) as PackedScene).instantiate() as Control
	settings.call("set_value", "skip_start_screen", true)
	root.add_child(ss3)
	await _frames(2)
	_check(ss3.find_child("Title", true, false) == null, "with the skip switch on, the start screen builds nothing")
	await _wait_until(func() -> bool: return current_scene != null and current_scene.scene_file_path == HUB, 150.0)
	_check(current_scene != null and current_scene.scene_file_path == HUB, "and the game boots straight into the hub", str(current_scene.scene_file_path) if current_scene else "none")
	settings.call("set_value", "skip_start_screen", false)

	_check(catcher.ours.is_empty(), "no script errors or warnings from the start screen, loader, loading screen or portal", " / ".join(catcher.ours).left(600))
	print("START RESULT %s  (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	OS.execute("rm", ["-rf", ProjectSettings.globalize_path(DIR)])
	quit(0 if fails == 0 else 1)
