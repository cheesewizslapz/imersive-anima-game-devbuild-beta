extends SceneTree
## Game Photos test (charscreen, Oct 12, 2026): a photo writes its PNG and its .json with the right fields (headless
## has no frame to capture, so the save path is tested with a generated image and the capture path must fail
## cleanly), the library folder and its README, F10 off Windows shows the toast and the command points at the
## shipped script, the clip copy waits for a growing file to stop growing, and the keys (F12, Shift+F12, F10).
##   godot --headless --debug --path <proj> --script res://tests/test_game_photos.gd
const SCENE := "res://scenes/hub/hub_main.tscn"
const DIR := "user://photos_test"
var fails := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("PHOTOS %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _read(path: String) -> Dictionary:
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return v if v is Dictionary else {}


func _append(path: String, n: int) -> void:
	var f := FileAccess.open(path, FileAccess.READ_WRITE if FileAccess.file_exists(path) else FileAccess.WRITE)
	f.seek_end()
	f.store_buffer(PackedByteArray(range(n).map(func(i: int) -> int: return i % 256)))
	f.close()


func _run() -> void:
	await process_frame
	var gp := root.get_node("GamePhotos")
	var roster := root.get_node("CharacterRoster")
	var gd := ProjectSettings.globalize_path(DIR)
	OS.execute("rm", ["-rf", gd])
	DirAccess.make_dir_recursive_absolute(gd + "/captures")
	roster.set("path", DIR + "/roster.json")
	roster.call("load_roster")
	root.get_node("SaveManager").set("autosave_enabled", false)
	gp.set("folder_override", gd + "/library/")
	gp.set("captures_dir", gd + "/captures")
	var hub: Node3D = (load(SCENE) as PackedScene).instantiate()
	hub.set_meta(&"flora_density", 0.25)
	root.add_child(hub)
	current_scene = hub
	for _i in 60:
		await process_frame
	_check(bool(gp.call("enabled")) and bool(root.get_node("SettingsRegistry").call("get_value", "creator_tools")), "creator tools are on by default")
	# --- a photo: PNG + JSON ---
	var img := Image.create(320, 180, false, Image.FORMAT_RGB8)
	img.fill(Color(0.2, 0.6, 0.4))
	var path := str(gp.call("save_photo", img, true))
	var meta := _read(path.get_basename() + ".json")
	var tags: Array = meta.get("tags", [])
	_check(path.get_file().begins_with("anima_photo_") and path.get_base_dir().ends_with("photos") and FileAccess.file_exists(path), "a photo writes anima_photo_<time>.png in photos/", path.get_file())
	var need := ["time", "version", "region", "place", "character", "body", "position", "time_of_day", "tags"]
	_check(need.all(func(k: String) -> bool: return meta.has(k)) and tags.has("type:photo") and tags.has("source:in-game") and tags.has("region:" + str(meta.get("region"))) and bool(meta.get("hud_hidden")),
		"its .json holds time, version, region, place, character, body, position, time of day and tags", str(meta).left(220))
	_check(str(meta.get("character")) == str((roster.call("active") as Dictionary).get("name", "?")) and (meta.get("position") as Array).size() == 3, "the .json names the character played now")
	_check(FileAccess.file_exists(gd + "/library/README.txt") and DirAccess.dir_exists_absolute(gd + "/library/videos"), "the library has photos/, videos/ and a README")
	_check(str(gp.get("last_toast")) == "Photo saved", "a toast confirms it", str(gp.get("last_toast")))
	var shot: Variant = await gp.call("take_photo", false)
	_check(str(shot) == "" or FileAccess.file_exists(str(shot)), "F12 with no frame to capture (headless) fails cleanly", str(gp.get("last_toast")))
	# --- F10 off Windows ---
	var sent := bool(gp.call("toggle_record"))
	var cmd: Array = gp.call("record_command")
	var args: Array = cmd[1]
	var ps1 := str(args[args.size() - 1])
	_check(not sent and str(gp.get("last_toast")).contains("Windows Game Bar") and not bool(gp.get("recording")), "F10 off Windows: a toast, nothing breaks", str(gp.get("last_toast")))
	_check(str(cmd[0]) == "powershell.exe" and ps1.ends_with("gamebar_toggle.ps1") and FileAccess.file_exists(ps1) and FileAccess.get_file_as_string(ps1).contains("keybd_event"), "the record command runs the shipped Game Bar script", ps1)
	# --- the clip copy waits for the file to stop growing ---
	var clip := gd + "/captures/Immersive Anima 2026-10-12.mp4"
	_append(clip, 4000)
	gp.call("watch_for_clip", Time.get_unix_time_from_system() - 2.0)
	var got := ""
	var polls := 0
	for i in 8:
		if i < 3:
			_append(clip, 2000)   # Game Bar still writing
		got = str(gp.call("poll_clip"))
		polls += 1
		if got != "":
			break
	_check(got != "" and polls >= 6 and FileAccess.get_size(got) == 10000 and got.get_file().begins_with("anima_clip_"), "the clip is copied only once it stops growing", "%d polls, %s" % [polls, got.get_file()])
	var cm := _read(got.get_basename() + ".json")
	_check((cm.get("tags", []) as Array).has("type:clip") and str(cm.get("source_file")) == clip.get_file(), "the clip has its .json")
	# --- keys ---
	var kb := root.get_node("Keybinds")
	var recs: Dictionary = {}
	for a: String in ["photo", "photo_clean", "record_clip"]:
		recs[a] = kb.call("record_from_event", InputMap.action_get_events(a)[0])
	var no_conflict := true
	for a: String in recs:
		no_conflict = no_conflict and (kb.call("find_conflict", a, 0, recs[a]) as Array).is_empty()
	_check(int(recs["photo"]["code"]) == KEY_F12 and int(recs["photo_clean"]["code"]) == KEY_F12 and bool(recs["photo_clean"].get("s", false)) and int(recs["record_clip"]["code"]) == KEY_F10 and no_conflict,
		"F12, Shift+F12 and F10 are bound with no conflicts", str(recs))
	OS.execute("rm", ["-rf", gd])
	print("PHOTOS failures: %d" % fails)
	print("PHOTOS RESULT %s" % ("PASS" if fails == 0 else "FAIL"))
	quit(0 if fails == 0 else 1)
