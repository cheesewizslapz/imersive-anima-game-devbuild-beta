extends Control
## The pause menu (menus_v1, Oct 11, 2026): Resume, Continue (the latest save), Save game, Load game, Settings,
## Controls & keys, Return to title (v4.0), Quit to desktop; where you are, play time, saved locations and the version
## underneath.
## Opened by Esc (or gamepad Start) through the HUD; the world is paused while it is up.

const Kit := preload("res://scripts/ui/ui_kit.gd")
const VersionLabel := preload("res://scripts/ui/version_label.gd")

var stack: Node
var buttons: Dictionary = {}
var _first: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var parts := Kit.centred_panel(Vector2(500, 0))
	var root: Control = parts[0]
	var box: VBoxContainer = parts[1]
	add_child(root)
	box.add_child(Kit.label("PAUSED", "MenuTitle"))
	var region := str(Waypoints.call("current_region"))
	var where := str(AnimaTravelPoints.get_region(region).get("name", region.capitalize()))
	var p := get_tree().get_first_node_in_group(&"player") as Node3D
	if p:
		var place := str(Waypoints.call("nearest_place_name", region, p.global_position))
		if place != "":
			where += "  ·  " + place
	box.add_child(Kit.label(where, "MenuDim"))
	box.add_child(Kit.spacer(4))
	var latest := str(SaveManager.call("latest_slot"))
	var items: Array = [
		["resume", "Resume", _resume, ""],
		["continue", "Continue  (latest save)" if latest != "" else "Continue  (no saves yet)", _continue, ""],
		["save", "Save game", func() -> void: stack.call("open_screen", "save"), ""],
		["load", "Load game", func() -> void: stack.call("open_screen", "load"), ""],
		["settings", "Settings", func() -> void: stack.call("open_screen", "settings"), ""],
		["controls", "Controls & keys", func() -> void: stack.call("open_screen", "controls"), ""],
		["title", "Return to title", ask_title, ""],
		["quit", "Quit to desktop", _quit, "DangerButton"],
	]
	for it: Array in items:
		var b := Kit.button(str(it[1]), it[2], str(it[3]), 440.0)
		b.custom_minimum_size.y = 50
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		box.add_child(b)
		buttons[it[0]] = b
	(buttons["continue"] as Button).disabled = latest == ""
	if latest != "":
		var m: Dictionary = SaveManager.call("slot_info", latest)
		(buttons["continue"] as Button).tooltip_text = "%s: %s, %s" % [SaveManager.call("slot_title", latest), m.get("location", ""), m.get("saved_at", "")]
	_first = buttons["resume"]
	box.add_child(Kit.spacer(4))
	var info := "Play time %s   ·   %d saved locations   ·   %s quicksave, %s quickload" % [
		Kit.playtime_text(float(SaveManager.get("playtime"))), int(Waypoints.call("unlocked_count")),
		Keybinds.call("key_text", "quicksave"), Keybinds.call("key_text", "quickload")]
	box.add_child(Kit.label(info, "MenuDim"))
	box.add_child(Kit.label(VersionLabel.text_line(), "MenuTag"))


func first_focus() -> Control:
	return _first


func _resume() -> void:
	stack.call("resume")


func _continue() -> void:
	var latest := str(SaveManager.call("latest_slot"))
	if latest == "":
		return
	var m: Dictionary = SaveManager.call("slot_info", latest)
	stack.call("dialog", "Load your latest save?", "%s: %s, saved %s (play time %s).\nAnything since then that is not saved is lost." % [
		SaveManager.call("slot_title", latest), m.get("location", "?"), m.get("saved_at", "?"), Kit.playtime_text(float(m.get("playtime_s", 0.0)))],
		[["Load", func() -> void: SaveManager.call("load_slot", latest)], ["Cancel", Callable()]])


## v4.0 (bugs40): back to the start screen through the Loader. Asks first; "Save and return" writes an autosave first
## (only where the game autosaves: never in test scenes or the void hall), like Quit.
func ask_title() -> Control:
	var can_save := bool(SaveManager.get("autosave_enabled")) and bool(SaveManager.call("autosave_allowed"))
	var buttons_: Array = []
	if can_save:
		buttons_.append(["Save and return", func() -> void:
			SaveManager.call("autosave", "title")
			go_to_title(), ""])
	buttons_.append(["Return without saving" if can_save else "Return to title", go_to_title, "DangerButton" if can_save else ""])
	buttons_.append(["Cancel", Callable()])
	return stack.call("dialog", "Return to the title screen?",
		"Save and return writes an autosave first (it never touches your own slots)." if can_save else "Anything not saved is lost.", buttons_)


func go_to_title() -> void:
	var ld := get_node_or_null(^"/root/Loader")
	if stack:
		stack.call("clear")
	if ld:
		ld.call("change_scene", str(ld.get("START_SCENE")), {"title": "Title"})
	else:
		get_tree().paused = false
		get_tree().change_scene_to_file("res://scenes/ui/start_screen.tscn")


func _quit() -> void:
	stack.call("dialog", "Quit to desktop?", "Save and quit writes an autosave first (it never touches your own slots).",
		[["Save and quit", func() -> void:
			SaveManager.call("autosave", "quit")
			stack.call("quit_game"), ""],
		["Quit without saving", func() -> void: stack.call("quit_game"), "DangerButton"],
		["Cancel", Callable()]])
