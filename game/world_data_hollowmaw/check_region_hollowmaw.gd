# Loads the saved Hollowmaw region scene and checks that Terrain3D reports the expected heights (headless):
#   godot --headless --path <project> --script res://world_data_hollowmaw/check_region_hollowmaw.gd
# Points and expected heights: res://world_data_hollowmaw/verify_points.json (world y; river surface = 0).
# Also checks: 16 regions, the canyon shader and its layer palette are on, the arrival marker sits on the
# ground, the water meshes exist, the river water is above the river bed at the region centre.
extends SceneTree


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var ok := true
	var cam := Camera3D.new()
	get_root().add_child(cam)
	var inst: Node3D = (load("res://world_data_hollowmaw/region_hollowmaw.tscn") as PackedScene).instantiate()
	get_root().add_child(inst)
	var t = inst.get_node("Terrain3D")
	t.set_camera(cam)
	await process_frame
	await process_frame
	var sp: Variant = t.material.get("_shader_parameters")      # get_shader_param() is empty in headless runs
	var pal: Variant = (sp as Dictionary).get(&"strata_palette", null) if sp is Dictionary else null
	print("regions ", t.data.get_region_count(), "  canyon shader ", t.material.get("shader_override_enabled"),
		"  checkered ", t.material.get("show_checkered"), "  layer palette ", pal != null)
	ok = ok and t.data.get_region_count() == 16 and t.material.get("shader_override_enabled") \
		and not t.material.get("show_checkered") and pal != null
	var js = JSON.parse_string(FileAccess.get_file_as_string("res://world_data_hollowmaw/verify_points.json"))
	for p in js["points"]:
		var w := Vector3(p["world"][0], 0.0, p["world"][2])
		var got: float = t.data.get_height(w)
		var good: bool = absf(got - float(p["expected_y"])) <= float(js["tolerance_m"])
		ok = ok and good
		print("  %-22s height %8.3f  expected %8.3f  %s" % [p["name"], got, p["expected_y"], "PASS" if good else "FAIL"])
	var arrival: Marker3D = inst.get_node("Markers/ArrivalPoint")
	var ah: float = t.data.get_height(arrival.position)
	var on_ground := absf(ah - arrival.position.y) < 0.06
	ok = ok and on_ground
	print("  arrival marker y %.3f  ground %.3f  %s" % [arrival.position.y, ah, "PASS" if on_ground else "FAIL"])
	var bed: float = t.data.get_height(Vector3.ZERO)
	var wet := bed < -0.25
	ok = ok and wet
	print("  river bed at the centre %.2f (water surface 0.00)  %s" % [bed, "PASS" if wet else "FAIL"])
	for n in ["Water/RiverWater", "Water/GlimmerfallCreek", "Water/Glimmerfall", "Markers/SpiralStairTrail"]:
		var has := inst.has_node(n)
		ok = ok and has
		print("  node %-26s %s" % [n, "PASS" if has else "FAIL"])
	for m in inst.get_node("Markers").get_children():
		if m is Marker3D:
			print("  marker %-16s %s" % [m.name, m.position])
	print("HOLLOWMAW REGION CHECK ", "OK" if ok else "FAILED")
	quit(0 if ok else 2)
