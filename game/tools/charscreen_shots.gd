extends SceneTree
## Preview pictures of the Character screen (charscreen, Oct 12, 2026): every tab plus "create a character" with the
## name box, rendered at the window size. Uses a scratch roster and save folder (the player's own are not touched).
##   xvfb-run -a godot --rendering-driver vulkan --resolution 1280x720 --path <proj> --script res://tools/charscreen_shots.gd -- --out=<dir>
const SCENE := "res://scenes/hub/hub_main.tscn"
const DIR := "user://charscreen_shots"
var out := "user://charscreen_previews"
var only: PackedStringArray = []
var roster: Node
var stack: Node
var screen: Control


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
		elif a.begins_with("--only="):
			only = a.trim_prefix("--only=").split(",")
	_run.call_deferred()


func _frames(n: int) -> void:
	for _i in n:
		await process_frame


func _shot(name_: String) -> void:
	if not only.is_empty() and not only.has(name_):
		return
	await _frames(12)
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(out)
	img.save_png(out.path_join(name_ + ".png"))
	print("SHOT ", out.path_join(name_ + ".png"))


func _run() -> void:
	await process_frame
	roster = root.get_node("CharacterRoster")
	OS.execute("rm", ["-rf", ProjectSettings.globalize_path(DIR)])
	roster.set("path", DIR + "/roster.json")
	roster.call("load_roster")
	root.get_node("SaveManager").set("save_dir", DIR + "/saves/")
	root.get_node("SaveManager").set("autosave_enabled", false)
	root.get_node("GamePhotos").set("folder_override", ProjectSettings.globalize_path(DIR + "/photos/"))
	# software rendering here: the world behind the screen renders at a quarter of the size (previews only)
	root.scaling_3d_scale = 0.3
	var hub: Node3D = (load(SCENE) as PackedScene).instantiate()
	hub.set_meta(&"flora_density", 0.25)
	root.add_child(hub)
	current_scene = hub
	stack = hub.find_child("MenuStack", true, false)
	await _frames(20)
	await _frames(20)
	var me := str(roster.get("active_uid"))
	roster.call("rename", me, "Kira Vale")
	for p: Array in [["Drak", "s09_drak"], ["Valka", "s19_valka"], ["Big Gorr", "gorran_card"]]:
		roster.call("create", p[0], p[1])
	roster.call("set_body", me, "korvax_card")
	for g: Array in [["head", "g07_breathkeeper"], ["chest", "g07_clamphide"], ["hands", "g04_ramshock_gauntlet"], ["feet", "g04_rift_treads"],
			["back", "g04_bastion_spine"], ["main_hand", "w_korvax_axe_large"], ["off_hand", "w_korvax_axe_medium"], ["movement", "g06_stridebreaker"], ["trinket_1", "g05_echo_decoy"]]:
		roster.call("equip", me, g[0], g[1])
	roster.call("rename_outfit", me, 0, "Field kit")
	roster.call("set_aura", me, Color(0.25, 0.94, 0.85))
	await _frames(10)
	screen = roster.call("open_screen")
	await _frames(5)
	screen.call("set_tab", "roster")
	await _shot("tab_roster")
	(screen.find_child("GroupButton", true, false) as CheckButton).button_pressed = true
	await _frames(4)
	await _shot("group_view")
	(screen.find_child("GroupButton", true, false) as CheckButton).button_pressed = false
	screen.call("set_tab", "gear")
	await _shot("tab_gear")
	screen.call("open_items", "main_hand")
	await _shot("tab_gear_picker")
	screen.call("close_items")
	roster.call("set_companion", me, "echo")
	root.get_node("Inventory").call("add", "crystal_shard_teal", 12)
	root.get_node("Inventory").call("add", "feather_sky", 3)
	screen.call("set_tab", "bag")
	var bt: Node = screen.get("bag_tab")
	bt.call("choose", 1)
	await _shot("tab_bag")
	screen.call("set_tab", "look")
	screen.call("preview_anim", "#light")
	(screen.get("view") as Node).call("show_aura", Color(0.25, 0.94, 0.85), 6.0)
	await _frames(12)
	await _shot("tab_look")
	screen.call("set_tab", "record")
	await _shot("tab_record")
	screen.call("set_tab", "roster")
	screen.call("begin_new")
	screen.set("new_body", "s19_valka")
	screen.call("_show_body_label")
	(screen.find_child("NameEdit", true, false) as LineEdit).text = "Nyra"
	screen.call("refresh")
	await _shot("create_character")
	OS.execute("rm", ["-rf", ProjectSettings.globalize_path(DIR)])
	quit(0)
