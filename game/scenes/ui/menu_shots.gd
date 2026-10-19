extends SceneTree
## Pictures of the menus (menus_v1, Oct 11, 2026). A light 2D stage: a still frame of the hub as the backdrop
## (a PNG given on the command line), the real HUD (scripts/hud.gd) with its menu stack, the real M map, and a stand-in
## player marker (a plain node in group "player", no character) so saves, the map and the pause menu have a position.
## Saves are made through SaveManager as usual (their pictures are the backdrop on screen). Scratch files only
## (user://menu_shots/). The 2D layout is drawn for a 1280x720 window so text stays readable in a 640x360 picture.
##   xvfb-run godot --rendering-driver vulkan --resolution 640x360 --path <proj> --script res://scenes/ui/menu_shots.gd
##       -- --out /abs/dir --backdrop /abs/clearing.png [--backdrop2 /abs/other.png]

const SCRATCH := "user://menu_shots/"

var out_dir: String = ""
var _back: TextureRect


func _initialize() -> void:
	_run.call_deferred()


func _arg(flag: String) -> String:
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == flag and i + 1 < args.size():
			return args[i + 1]
	return ""


func _tex(path: String) -> Texture2D:
	var img := Image.load_from_file(path) if path != "" and FileAccess.file_exists(path) else null
	return ImageTexture.create_from_image(img) if img else null


func _shot(name_: String) -> void:
	for _i in 6:
		await process_frame
	var img := root.get_texture().get_image()
	if img and not img.is_empty() and out_dir != "":
		img.save_png(out_dir.path_join("menus_%s.png" % name_))
		print("SHOT ", out_dir.path_join("menus_%s.png" % name_))


func _clean_scratch() -> void:
	if DirAccess.dir_exists_absolute(SCRATCH + "saves/"):
		for f: String in DirAccess.get_files_at(SCRATCH + "saves/"):
			DirAccess.remove_absolute(SCRATCH + "saves/" + f)


func _run() -> void:
	out_dir = _arg("--out")
	DirAccess.make_dir_recursive_absolute(out_dir)
	root.content_scale_size = Vector2i(1280, 720)
	var reg: Node = root.get_node("SettingsRegistry")
	var sm: Node = root.get_node("SaveManager")
	var wps: Node = root.get_node("Waypoints")
	reg.set("path", SCRATCH + "settings.cfg")
	sm.set("save_dir", SCRATCH + "saves/")
	sm.set("autosave_enabled", false)
	_clean_scratch()
	reg.call("load_file")
	# the stage
	var stage := Node3D.new()
	stage.name = "MenuShots"
	root.add_child(stage)
	current_scene = stage
	var bg_layer := CanvasLayer.new()
	bg_layer.layer = -1
	stage.add_child(bg_layer)
	_back = TextureRect.new()
	_back.set_anchors_preset(Control.PRESET_FULL_RECT)
	_back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_back.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_back.texture = _tex(_arg("--backdrop"))
	bg_layer.add_child(_back)
	var marker := Node3D.new()
	marker.name = "PlayerMarker"
	marker.add_to_group(&"player")
	var ms := GDScript.new()   # the two properties the map and the save read from a player
	ms.source_code = "extends Node3D\nvar controls_enabled: bool = true\nvar third_person: bool = true\n"
	ms.reload()
	marker.set_script(ms)
	stage.add_child(marker)
	marker.global_position = Vector3(2.0, 0.0, 38.0)
	var hud: Node = (load("res://scripts/hud.gd") as GDScript).new()
	hud.name = "Hud"
	stage.add_child(hud)
	var map: Node = (load("res://scripts/world_map_ui.gd") as GDScript).new()
	stage.add_child(map)
	for _i in 10:
		await process_frame
	# two saves (pictures = the backdrop as shown), a found place and a mark
	sm.call("save_slot", "slot_1")
	var b2 := _tex(_arg("--backdrop2"))
	if b2:
		var first := _back.texture
		_back.texture = b2
		marker.global_position = Vector3(-6.0, 0.0, 30.0)
		for _i in 3:
			await process_frame
		sm.call("save_slot", "slot_2")
		_back.texture = first
		marker.global_position = Vector3(2.0, 0.0, 38.0)
	wps.call("check_touch", "hub", Vector3(28.0, 0.0, 31.0))
	wps.call("check_touch", "hub", Vector3(-6.0, 0.0, 30.0))
	wps.call("add_mark", "hub", Vector3(12.0, 0.0, 44.0), 0.0, "Picnic rock")
	for _i in 3:
		await process_frame
	sm.call("save_slot", "quick", "quick")
	hud.call("flash", "Quicksaved", 2.0)
	await _shot("hud")
	# pause menu (what Esc opens)
	paused = true
	hud.call("open_menu")
	await _shot("pause")
	var stack: Node = hud.get("menu_stack")
	stack.call("open_screen", "settings")
	await _shot("settings_display")
	var ss: Control = stack.call("top")
	ss.call("_show_tab", "graphics")
	await _shot("settings_graphics")
	ss.call("_show_tab", "interface")
	await _shot("settings_interface")
	# the keep-or-revert box after Apply (UI scale 115 %)
	(ss.get("pending") as Dictionary)["ui_scale"] = 1.15
	ss.call("_apply_pending")
	await _shot("settings_keep_or_revert")
	(stack.call("top") as Control).call("back")   # Revert
	for _i in 2:
		await process_frame
	stack.call("back")
	stack.call("open_screen", "controls")
	var cs: Control = stack.call("top")
	await _shot("controls")
	cs.call("_start_capture", "jump", 1)
	await _shot("controls_capture")
	cs.call("back")
	stack.call("back")
	stack.call("open_screen", "load")
	await _shot("load")
	stack.call("back")
	stack.call("open_screen", "save")
	await _shot("save")
	stack.call("resume")
	paused = false
	# the M map's Waypoints tab
	map.call("set_open", true)
	map.call("_show_waypoints_tab", true)
	var t0 := Time.get_ticks_msec()
	while not bool(map.call("is_loaded")) and Time.get_ticks_msec() - t0 < 60000:
		await process_frame
	await _shot("map_waypoints")
	map.call("set_open", false)
	_clean_scratch()
	print("SHOTS DONE")
	quit(0)
