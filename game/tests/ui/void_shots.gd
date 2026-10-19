extends Node
## Void glass reskin pictures (build lead, Oct 15, 2026): every menu and Character screen tab in the new look, from
## the real hub, with the roster and saves pointed at a test folder and autosave off (Tyler's saves are never touched).
## Pictures in captures/void_ui/, a log in captures/void_ui/void_ui_log.txt (VU lines), "VU DONE" at the end.
const SCENE := "res://scenes/hub/hub_main.tscn"
const DIR := "user://void_ui_test"
const OUT := "res://captures/void_ui"
var lines: PackedStringArray = []
var hub: Node3D
var stack: Node
var roster: Node


func _ready() -> void:
	_run.call_deferred()


func _say(t: String) -> void:
	print(t)
	lines.append(t)


func _frames(n: int) -> void:
	for _i in n:
		await get_tree().process_frame


func _shot(nm: String) -> void:
	await _frames(6)
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("%s/%s.png" % [OUT, nm]))
	_say("VU shot " + nm)


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var tree := get_tree()
	roster = tree.root.get_node("CharacterRoster")
	var d := DirAccess.open(ProjectSettings.globalize_path("user://"))
	if d and d.dir_exists("void_ui_test"):
		d.rename("void_ui_test", "void_ui_test_old_%d" % Time.get_unix_time_from_system())   # moved aside, never deleted
	roster.set("path", DIR + "/roster.json")
	roster.call("load_roster")
	tree.root.get_node("SaveManager").set("save_dir", DIR + "/saves/")
	tree.root.get_node("SaveManager").set("autosave_enabled", false)
	hub = (load(SCENE) as PackedScene).instantiate()
	tree.root.add_child(hub)
	tree.current_scene = hub
	stack = hub.find_child("MenuStack", true, false)
	await _frames(90)
	await _shot("00_hud")
	# the menus
	stack.call("open_pause")
	await _shot("01_pause")
	for s: String in ["settings", "controls", "save", "load"]:
		stack.call("open_screen", s)
		await _shot("02_" + s)
		stack.call("back")
		await _frames(3)
	stack.call("dialog", "Return to title?", "Your progress since the last save is lost.", [["Return", Callable(), "DangerButton"], ["Cancel", Callable()]], 0.0, Callable())
	await _shot("03_dialog")
	stack.call("resume")
	await _frames(5)
	# the Character screen, every tab
	var screen: Control = roster.call("open_screen")
	await _frames(20)
	for t: String in screen.get("TABS"):
		screen.call("set_tab", t)
		await _frames(10)
		await _shot("10_char_" + t)
	# Oct 15 overnight: the Look tab's own-move showcase plays on the stage
	screen.call("set_tab", "look")
	var played := bool(screen.call("preview_anim", "#abilities"))
	print("VU showcase played ", played)
	for i: int in 3:
		await get_tree().create_timer(0.7).timeout
		await _shot("11_char_showcase_%d" % i)
	stack.call("resume")
	await _frames(5)
	# the HUD windows (C, N, K, B, L)
	var ua := tree.root.get_node_or_null("UiActions")
	if ua:
		for w: String in ["character", "spellbook", "skills", "bags", "quests", "professions", "talents", "achievements", "housing", "guild", "group", "collections", "guide", "shop", "menu"]:
			ua.call("request_open", w)
			await _frames(8)
			await _shot("20_win_" + w)
			ua.call("request_open", w)   # toggles it shut
			await _frames(4)
		# the world map screen (M)
		ua.call("request_open", "map")
		await _frames(30)
		await _shot("21_map")
		if stack:
			stack.call("resume")
		await _frames(10)
	# a toast and a banner
	var nt := tree.root.get_node_or_null("Notify")
	if nt:
		nt.call("post", "toast", "New ability: Twin Fang (Attack). Press 1 to try it", {})
		nt.call("post", "banner", "Warrior Orange", {})
		await _frames(20)
		await _shot("30_toast_banner")
	_say("VU DONE")
	var f := FileAccess.open(OUT + "/void_ui_log.txt", FileAccess.WRITE)
	f.store_string("\n".join(lines) + "\n")
	f.close()
	tree.quit()
