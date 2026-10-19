# Loads the saved Skyspine region scene and checks that Terrain3D reports the expected heights (headless):
#   godot --headless --path <project> --script res://world_data_skyspine/check_region_skyspine.gd
# Points and expected heights: res://world_data_skyspine/verify_points.json (world y, frozen lake surface = 0).
# Also checks: 16 regions, toon shader on, checkerboard off, the arrival marker on the pad, the lake ice collision,
# the water, waterfall and crystal meshes, and that the world wrapper scene loads.
extends SceneTree


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var ok := true
	var cam := Camera3D.new()
	get_root().add_child(cam)
	var inst: Node3D = (load("res://world_data_skyspine/region_skyspine.tscn") as PackedScene).instantiate()
	get_root().add_child(inst)
	var t = inst.get_node("Terrain3D")
	t.set_camera(cam)
	await process_frame
	await process_frame
	print("regions ", t.data.get_region_count(), "  toon shader ", t.material.get("shader_override_enabled"),
		"  checkered ", t.material.get("show_checkered"), "  height range ", t.data.get_height_range())
	ok = ok and t.data.get_region_count() == 16 and t.material.get("shader_override_enabled") and not t.material.get("show_checkered")
	var js = JSON.parse_string(FileAccess.get_file_as_string("res://world_data_skyspine/verify_points.json"))
	for p in js["points"]:
		var w := Vector3(p["world"][0], 0.0, p["world"][2])
		var got: float = t.data.get_height(w)
		var good: bool = absf(got - float(p["expected_y"])) <= float(js["tolerance_m"])
		ok = ok and good
		print("  %-22s height %9.3f  expected %9.3f  %s" % [p["name"], got, p["expected_y"], "PASS" if good else "FAIL"])
	var arrival: Marker3D = inst.get_node("Markers/ArrivalPoint")
	var ah: float = t.data.get_height(arrival.position)
	var on_pad := absf(ah - arrival.position.y) < 0.06
	ok = ok and on_pad
	print("  ArrivalPoint %s yaw %.1f  terrain %.3f  %s" % [arrival.position, arrival.rotation_degrees.y, ah, "PASS" if on_pad else "FAIL"])
	var ring: float = t.data.get_roughness(arrival.position + Vector3(14.5, 0.0, 0.0))
	var glow_ok: bool = ring > 0.9 and t.data.get_roughness(arrival.position) < 0.1
	ok = ok and glow_ok
	print("  glow amounts in the colour map (pad ring %.2f)  %s" % [ring, "PASS" if glow_ok else "FAIL"])
	for path in ["Water/LakeIce", "Water/GlacierPool", "Water/Meltwater", "Landmarks/FrozenWaterfall", "Landmarks/CrystalSpires"]:
		var mi := inst.get_node_or_null(path) as MeshInstance3D
		var has: bool = mi != null and mi.mesh != null and mi.mesh.get_surface_count() > 0
		ok = ok and has
		print("  mesh %-26s %s" % [path, ("PASS (%d verts)" % mi.mesh.surface_get_array_len(0)) if has else "FAIL"])
	var shape := inst.get_node_or_null("Water/LakeIce/LakeIceBody/IceShape") as CollisionShape3D
	var walk: bool = shape != null and (shape.shape as ConcavePolygonShape3D).get_faces().size() > 3000
	ok = ok and walk
	print("  lake ice collision ", "PASS" if walk else "FAIL")
	for m in inst.get_node("Markers").get_children():
		if m is Marker3D:
			print("  marker %-20s %s" % [m.name, m.position])
	var world := load("res://world_data_skyspine/skyspine_world.tscn") as PackedScene
	var wok: bool = world != null and world.can_instantiate()
	ok = ok and wok
	print("  world scene skyspine_world.tscn ", "PASS" if wok else "FAIL")
	print("SKYSPINE REGION CHECK ", "OK" if ok else "FAILED")
	quit(0 if ok else 2)
