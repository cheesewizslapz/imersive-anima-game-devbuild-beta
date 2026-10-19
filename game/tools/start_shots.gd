extends SceneTree
## Preview pictures of the start screen and the loading screen (start, Oct 12, 2026), at the window size. Uses a
## scratch roster and save folder (the player's own are not touched).
##   xvfb-run -a godot --rendering-driver vulkan --resolution 1280x720 --path <proj> --script res://tools/start_shots.gd -- --out=<dir>
const START := "res://scenes/ui/start_screen.tscn"
const DIR := "user://start_shots"
var out := "user://start_previews"
var roster: Node
var saves: Node
var loader: Node


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
	_run.call_deferred()


func _frames(n: int) -> void:
	for _i in n:
		await process_frame


func _shot(name_: String, frames: int = 14) -> void:
	await _frames(frames)
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(out)
	img.save_png(out.path_join(name_ + ".png"))
	print("SHOT ", out.path_join(name_ + ".png"))


func _save(id: String, uid: String, nm: String, body: String, place: String, unix: float, played: float) -> void:
	var d := {"meta": {"version": 2, "game": "Immersive Anima", "game_version": "v3.3", "kind": "manual", "slot": id, "saved_at": "2026-10-12 18:%02d:00" % int(fposmod(unix, 59.0)),
		"saved_unix": unix, "playtime_s": played, "region_id": "hub", "region_name": "Anima Hub", "location": place, "character": body, "character_name": nm,
		"roster_uid": uid, "thumbnail": id + ".png"},
		"player": {"world_id": "anima", "region_id": "hub", "position": [0.0, 0.0, 26.0], "facing_deg": 0.0, "character": body, "health": 100.0, "max_health": 100.0,
		"third_person": true, "roster_uid": uid, "character_name": nm, "character_playtime_s": played},
		"discoveries": {"waypoints": [], "regions_visited": ["hub"]}, "waypoints": {"custom": []}, "inventory": {}, "building": {}, "quests": {}}
	var f := FileAccess.open(DIR + "/saves/" + id + ".json", FileAccess.WRITE)
	f.store_string(JSON.stringify(d, " "))
	f.close()


func _fresh_screen() -> Control:
	var ss := (load(START) as PackedScene).instantiate() as Control
	ss.set_meta(&"no_skip", true)
	root.add_child(ss)
	return ss


func _run() -> void:
	await process_frame
	roster = root.get_node("CharacterRoster")
	saves = root.get_node("SaveManager")
	loader = root.get_node("Loader")
	OS.execute("rm", ["-rf", ProjectSettings.globalize_path(DIR)])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR + "/saves"))
	roster.set("path", DIR + "/roster.json")
	roster.call("load_roster")
	saves.set("save_dir", DIR + "/saves/")
	saves.set("autosave_enabled", false)
	# 1) a fresh install
	var ss := _fresh_screen()
	await _shot("1_start_fresh", 20)
	ss.queue_free()
	await _frames(2)
	# 2) with a roster and saves
	var ra: Dictionary = roster.call("create", "Kira Vale", "korvax_card")
	var rb: Dictionary = roster.call("create", "Drak", "s09_drak")
	var rc: Dictionary = roster.call("create", "Valka", "s19_valka")
	var rd: Dictionary = roster.call("create", "Big Gorr", "gorran_card")
	var now := Time.get_unix_time_from_system()
	_save("slot_1", str(ra["uid"]), "Kira Vale", "korvax_card", "Garage", now - 7200.0, 5400.0)
	_save("quick", str(rb["uid"]), "Drak", "s09_drak", "Tiki gazebo", now - 900.0, 2200.0)
	_save("auto_1", str(rc["uid"]), "Valka", "s19_valka", "Traveller's clearing", now - 120.0, 11100.0)
	_save("auto_2", str(rd["uid"]), "Big Gorr", "gorran_card", "Sparring Grounds", now - 3000.0, 400.0)
	roster.call("switch_to", str(rc["uid"]))
	ss = _fresh_screen()
	await _shot("2_start_continue", 20)
	ss.call("show_page", "characters")
	await _shot("3_characters")
	ss.call("show_page", "load")
	await _shot("4_load")
	ss.call("show_page", "new")
	await _shot("5_new")
	ss.queue_free()
	await _frames(2)
	# 3) the loading screen at 40 %, travelling
	await loader.call("show_screen", {"title": "Sefarrun", "caption": "Travelling to", "lore": "Terraced salt-stone city at the river's last great bend before the delta.", "instant": true})
	loader.call("set_progress", 0.4)
	await _shot("6_loading_40", 40)
	# and the launch version
	loader.call("show_screen", {"caption": "Loading", "instant": true})
	loader.call("set_progress", 0.4)
	await _shot("7_loading_launch", 40)
	quit(0)
