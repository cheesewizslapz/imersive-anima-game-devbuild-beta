extends SceneTree
## v5 smoke job: the main scene (res://pilot.tscn) loads, builds its world and runs 90 frames headless,
## and user:// (where the game saves) is the runner's throwaway folder, not the player's.
## Prints BOOT RESULT PASS|FAIL. Run through tests/run_suite.py (job "boot").
const FRAMES := 90
func _initialize() -> void:_run.call_deferred()
func _run() -> void:
	var fails := PackedStringArray()
	# 1) save isolation: run_suite.py points APPDATA at a fresh folder and names it in ANIMA_TEST_USERDIR
	var test_dir := OS.get_environment("ANIMA_TEST_USERDIR").replace("\\", "/").to_lower()
	var user_dir := OS.get_user_data_dir().replace("\\", "/").to_lower()
	if test_dir.is_empty():fails.append("not run through run_suite.py (no ANIMA_TEST_USERDIR)")
	elif not user_dir.begins_with(test_dir):fails.append("user:// is not the throwaway folder: " + user_dir)
	var probe := FileAccess.open("user://boot_probe.txt", FileAccess.WRITE)
	if probe == null:fails.append("cannot write user://")
	else:
		probe.store_string("ok");probe.close()
	print("BOOT user_dir=", OS.get_user_data_dir())
	# 2) the main scene builds and survives FRAMES frames
	var packed: PackedScene = load("res://pilot.tscn")
	if packed == null:
		fails.append("res://pilot.tscn did not load")
	else:
		var scene := packed.instantiate()
		root.add_child(scene)
		for i in FRAMES:await process_frame
		if scene.get_node_or_null("PilotWorld") == null:fails.append("PilotWorld was not built")
		print("BOOT frames=", FRAMES, " children=", scene.get_child_count(), " fps_engine=", Engine.get_frames_per_second())
	print("BOOT failed=", fails.size(), " ", fails)
	print("BOOT RESULT ", "PASS" if fails.is_empty() else "FAIL")
	quit(0 if fails.is_empty() else 1)
