# Loads the saved Nile region scene and checks that Terrain3D reports the expected heights (headless):
#   godot --headless --path <project> --script res://world_data_nile/check_region_nile.gd
# Points and expected heights: res://world_data_nile/verify_points.json (world y, settlement centre = 0).
extends SceneTree


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var ok := true
	var cam := Camera3D.new()
	get_root().add_child(cam)
	var inst: Node3D = (load("res://world_data_nile/region_nile.tscn") as PackedScene).instantiate()
	get_root().add_child(inst)
	var t = inst.get_node("Terrain3D")
	t.set_camera(cam)
	await process_frame
	await process_frame
	print("regions ", t.data.get_region_count(), "  toon shader ", t.material.get("shader_override_enabled"),
		"  checkered ", t.material.get("show_checkered"))
	ok = ok and t.data.get_region_count() == 16 and t.material.get("shader_override_enabled") and not t.material.get("show_checkered")
	var js = JSON.parse_string(FileAccess.get_file_as_string("res://world_data_nile/verify_points.json"))
	for p in js["points"]:
		var w := Vector3(p["world"][0], 0.0, p["world"][2])
		var got: float = t.data.get_height(w)
		var good: bool = absf(got - float(p["expected_y"])) <= float(js["tolerance_m"])
		ok = ok and good
		print("  %-24s height %8.3f  expected %8.3f  %s" % [p["name"], got, p["expected_y"], "PASS" if good else "FAIL"])
	for m in inst.get_node("Markers").get_children():
		if m is Marker3D:
			print("  marker %-18s %s" % [m.name, m.position])
	print("NILE REGION CHECK ", "OK" if ok else "FAILED")
	quit(0 if ok else 2)
