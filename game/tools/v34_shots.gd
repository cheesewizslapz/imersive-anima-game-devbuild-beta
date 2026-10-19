extends SceneTree
## v3.4 preview pictures (merge v3.4, Oct 12, 2026): the Character screen with Korvax holding a weapon (front and back),
## Gorran from behind on the stage, and the picker grid. Uses a scratch roster and save folder.
##   godot --rendering-driver opengl3 --resolution 1280x720 --path <proj> --script res://tools/v34_shots.gd -- --out=<dir> [--part=korvax|gorran|picker]
## One part per run keeps a software render inside the machine's memory.
const SCENE := "res://scenes/hub/hub_main.tscn"
const DIR := "user://v34_shots"
var out := "user://v34_previews"
var only: PackedStringArray = []
var part := "all"
var roster: Node
var screen: Control


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
		elif a.begins_with("--only="):
			only = a.trim_prefix("--only=").split(",")
		elif a.begins_with("--part="):
			part = a.trim_prefix("--part=")
	_run.call_deferred()


func _frames(n: int) -> void:
	for _i in n:
		await process_frame


func _shot(name_: String) -> void:
	if not only.is_empty() and not only.has(name_):
		return
	await _frames(4)
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(out)
	img.save_png(out.path_join(name_ + ".png"))
	print("SHOT ", out.path_join(name_ + ".png"))


func _face(uid: String, yaw: float) -> void:
	roster.call("set_stage", uid, "facing", yaw)
	var view: Node = screen.get("view")
	var piv: Node3D = view.get("_pivot") if view else null
	if piv:
		piv.rotation.y = yaw
	await _frames(6)


func _run() -> void:
	await process_frame
	roster = root.get_node("CharacterRoster")
	OS.execute("rm", ["-rf", ProjectSettings.globalize_path(DIR)])
	roster.set("path", DIR + "/roster.json")
	roster.call("load_roster")
	root.get_node("SaveManager").set("save_dir", DIR + "/saves/")
	root.get_node("SaveManager").set("autosave_enabled", false)
	root.get_node("GamePhotos").set("folder_override", ProjectSettings.globalize_path(DIR + "/photos/"))
	root.scaling_3d_scale = 0.3   # software rendering: the world behind renders small (previews only)
	var hub: Node3D = (load(SCENE) as PackedScene).instantiate()
	hub.set_meta(&"flora_density", 0.25)
	root.add_child(hub)
	current_scene = hub
	await _frames(40)
	var me := str(roster.get("active_uid"))
	roster.call("rename", me, "Kira Vale")
	var gor: Dictionary = roster.call("create", "Big Gorr", "gorran_card")
	roster.call("set_body", me, "korvax_card")
	roster.call("equip", me, "main_hand", "w_korvax_axe_large")
	roster.call("equip", me, "off_hand", "g01_kingbreaker")
	roster.call("rename_outfit", me, 0, "Field kit")
	await _frames(10)
	if part in ["all", "korvax"]:
		screen = roster.call("open_screen")
		await _frames(5)
		screen.call("set_tab", "gear")
		await _frames(12)
		await _face(me, 0.35)
		await _shot("charscreen_korvax_front")
		await _face(me, PI + 0.35)
		await _shot("charscreen_korvax_back")
		await _face(me, 0.35)
		screen.call("close")
		await _frames(5)
	if part in ["all", "gorran"]:
		roster.call("switch_to", str(gor["uid"]))
		await _frames(20)
		screen = roster.call("open_screen")
		await _frames(5)
		screen.call("set_tab", "roster")
		await _frames(12)
		await _face(str(gor["uid"]), PI + 0.2)
		await _shot("charscreen_gorran_back")
		await _face(str(gor["uid"]), 0.35)
		screen.call("close")
		await _frames(5)
		roster.call("switch_to", me)
		await _frames(20)
	if part not in ["all", "picker"]:
		OS.execute("rm", ["-rf", ProjectSettings.globalize_path(DIR)])
		quit(0)
		return
	var ctl: Node = get_first_node_in_group(&"player").get_node("avatar_controller")
	var picker: Node = ctl.call("open_picker")
	await _frames(10)
	if picker:
		picker.call("set_highlight", "korvax_card")
	await _frames(16)
	await _shot("picker_grid")
	OS.execute("rm", ["-rf", ProjectSettings.globalize_path(DIR)])
	quit(0)
