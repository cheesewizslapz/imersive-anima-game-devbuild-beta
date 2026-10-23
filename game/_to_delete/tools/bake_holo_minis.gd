extends SceneTree
## Bakes the three real place models of the holo map (the garage, the gazebo, the Sparring Grounds) thinned to their
## triangle caps into res://assets/holo_minis/*.res (holo round 3b, Oct 12, 2026). Run it again when those models change:
##   godot --headless --path <project> --script res://tools/bake_holo_minis.gd
const HUB := "res://scenes/hub/hub_main.tscn"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var hub := (load(HUB) as PackedScene).instantiate() as Node3D
	hub.set_meta(&"flora_density", 0.0)
	root.add_child(hub)
	for _i: int in 20:
		await process_frame
	var js: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/map/hub_places.json"))
	var t0 := Time.get_ticks_msec()
	for line: String in HoloMinis.bake(hub, js["places"]):
		print("BAKE ", line)
	print("BAKE done in %d ms" % (Time.get_ticks_msec() - t0))
	quit(0)
