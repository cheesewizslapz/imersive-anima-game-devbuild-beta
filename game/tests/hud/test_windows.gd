extends Node
## HUD windows test (world-build, Oct 14, 2026). Opens every window in data/hud/windows.json and every one of its
## tabs on a demo HUD (drawn off-screen at 1920x1080), checks each tab builds a page, checks the menu buttons,
## the keys (WoW's keys, and the game keys moved out of their way), Esc closing the top window and the old button
## names, then saves a picture of every tab to res://captures/hud/windows/ and the results to
## res://tests/hud/windows_test_results.txt. Uses its own user folder, so nothing of the player's is touched.

const Demo := preload("res://scenes/hud/hud_demo.gd")
const OUT := "res://tests/hud/windows_test_results.txt"
const SHOTS := "res://captures/hud/windows"

var lines: Array[String] = []
var fails := 0
var passes := 0


func check(ok: bool, what: String, detail: String = "") -> bool:
	if ok:
		passes += 1
	else:
		fails += 1
	var line := "%s  %s%s" % ["PASS" if ok else "FAIL", what, ("  (" + detail + ")") if detail != "" else ""]
	lines.append(line)
	print("TEST ", line)
	return ok


func _ready() -> void:
	_run.call_deferred()


func _frames(n: int) -> void:
	for i: int in n:
		await get_tree().process_frame


func _key_of(action: String) -> String:
	if not InputMap.has_action(action):
		return "(none)"
	for e: InputEvent in InputMap.action_get_events(action):
		if e is InputEventKey:
			var k := e as InputEventKey
			return ("Shift+" if k.shift_pressed else "") + OS.get_keycode_string(k.physical_keycode)
	return "(none)"


func _run() -> void:
	var t0 := Time.get_ticks_msec()
	var user := "user://hud_test/windows_%d" % int(Time.get_unix_time_from_system())
	DirAccess.make_dir_recursive_absolute(user)
	DirAccess.make_dir_recursive_absolute(SHOTS)
	HudService.auto_attach = false
	HudService.user_layout_dir = user + "/layouts"
	HudService.settings_path = user + "/settings.json"
	HudService.window_spots_path = user + "/window_spots.json"
	HudService.set_preset("b", false)
	UiState.load_demo()
	var vp := SubViewport.new()
	vp.size = Vector2i(1920, 1080)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.gui_disable_input = true
	add_child(vp)
	vp.add_child(Demo.backdrop())
	var layer := HudService.make_hud("b")
	vp.add_child(layer)
	await _frames(4)
	var root: Control = layer.get_node("HudRoot")

	# keys
	var want := {"win_character": "C", "win_professions": "K", "win_talents": "N", "win_achievements": "Y", "win_quests": "L",
		"win_housing": "H", "win_guild": "J", "win_group": "I", "win_collections": "Shift+P", "win_guide": "Shift+J", "win_bags": "B",
		"third_person": "U", "switch_character": "O", "night_flip": "Shift+N", "character_screen": "Shift+C",
		"skills_tab": "Shift+K", "skill_book": "Shift+L"}
	for a: String in want.keys():
		check(_key_of(a) == str(want[a]), "key %s is %s" % [a, want[a]], _key_of(a))
	# no two actions share a key (gameplay + windows)
	var seen := {}
	var clash: Array[String] = []
	for a: StringName in InputMap.get_actions():
		var s := str(a)
		if s.begins_with("ui_") or s.begins_with("hud_") or s.begins_with("skill_") or s.begins_with("bar_set_"):
			continue
		var k := _key_of(s)
		if k == "(none)":
			continue
		if seen.has(k) and not ([seen[k], s] as Array).has("menu"):
			clash.append("%s: %s & %s" % [k, seen[k], s])
		seen[k] = s
	check(clash.is_empty(), "no two actions share a key", ", ".join(clash))

	# the menu buttons
	var mm: Control = root.call("widget", "micro_menu")
	var nbtn := 0
	if mm:
		for c: Node in mm.get_child(0).get_children():
			if c is Button:
				nbtn += 1
	check(nbtn == 12, "the menu has 12 window buttons (WoW's 12)", str(nbtn))

	# every window and every tab
	var defs: Array = root.call("window_defs")
	check(defs.size() == 13, "13 windows in windows.json", str(defs.size()))
	var tabs_ok := 0
	var tabs_all := 0
	for d: Variant in defs:
		var dd: Dictionary = d
		var id := str(dd.get("id", ""))
		var w: Control = root.call("open_window", id)
		await _frames(3)
		check(w != null and bool(root.call("is_window_open", id)), "window %s opens" % id)
		if w == null:
			continue
		for t: Variant in dd.get("tabs", []):
			var td: Dictionary = t
			tabs_all += 1
			w.call("show_tab", str(td.get("id", "")))
			await _frames(3)
			var content: Node = w.find_child("Content", true, false)
			var ok := content != null and content.get_child_count() > 0
			if ok:
				tabs_ok += 1
			else:
				check(false, "tab %s / %s builds a page" % [id, str(td.get("id", ""))])
			await RenderingServer.frame_post_draw
			var img := vp.get_texture().get_image()
			if img:
				img.save_jpg("%s/%s_%s.jpg" % [SHOTS, id, str(td.get("id", ""))], 0.85)
		root.call("close_window", id)
		await _frames(2)
		check(not bool(root.call("is_window_open", id)), "window %s closes" % id)
	check(tabs_ok == tabs_all, "every tab builds a page", "%d of %d" % [tabs_ok, tabs_all])

	# two open, Esc closes the top one; the old button names open the new windows
	root.call("open_window", "bags")
	root.call("open_window", "character")
	await _frames(2)
	check(bool(root.call("close_top_window")) and not bool(root.call("is_window_open", "character")) and bool(root.call("is_window_open", "bags")), "Esc closes the window on top only")
	root.call("close_window", "bags")
	UiActions.request_open("spellbook")
	await _frames(2)
	check(bool(root.call("is_window_open", "talents")), "the old 'spellbook' button opens Talents & Spellbook")
	root.call("close_window", "talents")
	check(not bool(root.call("close_top_window")), "with no window open, Esc is left to the game menu")
	# a picture of two windows side by side
	root.call("open_window", "character")
	root.call("open_window", "bags")
	await _frames(4)
	await RenderingServer.frame_post_draw
	var both := vp.get_texture().get_image()
	if both:
		both.save_png(SHOTS + "/two_windows.png")

	var sum := "RESULT %s  %d passed, %d failed, %.1f s" % ["PASS" if fails == 0 else "FAIL", passes, fails, (Time.get_ticks_msec() - t0) / 1000.0]
	print("TEST ", sum)
	var f := FileAccess.open(OUT, FileAccess.WRITE)
	if f:
		f.store_string("HUD windows test, %s\n\n%s\n\n%s\n" % [Time.get_datetime_string_from_system(), "\n".join(lines), sum])
	get_tree().quit(0 if fails == 0 else 1)
