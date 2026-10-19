extends SceneTree
## v4.0 preview pictures (bugs40, Oct 13, 2026): the Character screen's Gear tab (front and back of the body), the
## picker grid, Settings and the pause menu with Return to title, at the window size it runs at (daylight, a scratch
## roster and save folder; the player's own files are not touched). Prints the layout numbers it shows.
##   Xvfb :N & DISPLAY=:N godot --rendering-driver opengl3 --resolution 1024x768 --path <proj> --script res://tools/v40_shots.gd -- --out=<dir> --tag=1024
const SCENE := "res://scenes/hub/hub_main.tscn"
const DIR := "user://v40_shots"
var out := "user://v40_previews"
var tag := ""
var only: PackedStringArray = []
var roster: Node


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
		elif a.begins_with("--tag="):
			tag = a.trim_prefix("--tag=")
		elif a.begins_with("--only="):
			only = a.trim_prefix("--only=").split(",")
	_run.call_deferred()


func _frames(n: int) -> void:
	for _i in n:
		await process_frame
	print("FRAMES %d done at %.1f s" % [n, Time.get_ticks_msec() / 1000.0])


func _shot(name_: String) -> void:
	if not only.is_empty() and not only.has(name_):
		return
	await _frames(14)
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(out)
	var p := out.path_join("%s_%s.png" % [name_, tag] if tag != "" else name_ + ".png")
	img.save_png(p)
	print("SHOT ", p, " ", img.get_size())


## Software rendering only (previews): no light shadows, no VoxelGI, no screen effects, so a frame takes seconds, not
## minutes. The menus, the stage and the live backdrop still draw; shading is flatter than in the game.
func _lighten(hub: Node) -> void:
	for l: Node in hub.find_children("*", "Light3D", true, false):
		(l as Light3D).shadow_enabled = false
	for v: Node in hub.find_children("*", "VoxelGI", true, false):
		(v as Node3D).visible = false
	for we: Node in hub.find_children("*", "WorldEnvironment", true, false):
		var e := (we as WorldEnvironment).environment
		if e:
			e.ssao_enabled = false
			e.ssil_enabled = false
			e.sdfgi_enabled = false
			e.glow_enabled = false
			e.volumetric_fog_enabled = false


func _run() -> void:
	await process_frame
	roster = root.get_node("CharacterRoster")
	OS.execute("rm", ["-rf", ProjectSettings.globalize_path(DIR)])
	roster.set("path", DIR + "/roster.json")
	roster.call("load_roster")
	var sm := root.get_node("SaveManager")
	sm.set("save_dir", DIR + "/saves/")
	sm.set("autosave_enabled", false)
	root.scaling_3d_scale = 0.25   # software rendering: the world renders smaller (previews only)
	var hub: Node3D = (load(SCENE) as PackedScene).instantiate()
	hub.set_meta(&"flora_density", 0.3)
	root.add_child(hub)
	current_scene = hub
	var stack: Node = hub.find_child("MenuStack", true, false)
	_lighten(hub)
	await _frames(30)
	_lighten(hub)
	var dn: Node = hub.get("day_night")
	if dn:
		dn.call("snap_to", 0.0)
	var me := str(roster.get("active_uid"))
	roster.call("rename", me, "Kira Vale")
	roster.call("set_body", me, "korvax_card")
	for g: Array in [["head", "g07_breathkeeper"], ["chest", "g07_clamphide"], ["main_hand", "w_korvax_axe_large"], ["off_hand", "w_korvax_axe_medium"], ["feet", "g04_rift_treads"]]:
		roster.call("equip", me, g[0], g[1])
	await _frames(10)
	var screen: Control = roster.call("open_screen")
	await _frames(5)
	screen.call("set_tab", "gear")
	await _frames(40)
	var bd: Node = screen.get("backdrop")
	print("BACKDROP ", bd.get("view_note"))
	print("LAYOUT visible ", screen.get_viewport().get_visible_rect().size, " topbar ", (screen.get_node("%TopBar") as Control).get_global_rect(),
		" play ", (screen.get_node("%PlayButton") as Control).get_global_rect())
	await _shot("gear")
	var view: Node = screen.get("view")
	view.call("set_facing", PI + 0.35)
	await _frames(10)
	await _shot("gear_back")
	view.call("set_facing", 0.35)
	stack.call("resume")
	await _frames(5)
	var ctl: Node = hub.find_child("avatar_controller", true, false)
	var picker: Node = ctl.call("open_picker")
	await _frames(40)
	await _shot("picker")
	picker.queue_free()
	await _frames(5)
	stack.call("open_pause")
	await _frames(5)
	await _shot("pause")
	stack.call("open_screen", "settings")
	await _frames(5)
	await _shot("settings")
	stack.call("resume")
	OS.execute("rm", ["-rf", ProjectSettings.globalize_path(DIR)])
	quit(0)
