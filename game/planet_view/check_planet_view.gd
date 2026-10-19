# Headless check of the planet views and the travel points API:
#   godot --headless --path <project> --script res://planet_view/check_planet_view.gd
extends SceneTree

var ok := true


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _expect(cond: bool, what: String) -> void:
	print(("PASS " if cond else "FAIL ") + what)
	ok = ok and cond


func _run() -> void:
	var TP = load("res://planet_view/travel_points.gd")
	var ids: PackedStringArray = TP.region_ids()
	_expect(ids.has("hub") and ids.has("nile"), "travel points list hub and nile: %s" % [ids])
	for id in ids:
		var path: String = TP.scene_path(id)
		print("  ", id, " -> ", path, "  arrival ", TP.arrival_transform(id).origin, " yaw ", TP.get_region(id)["arrival"]["yaw_deg"])
	_expect(ResourceLoader.exists(TP.scene_path("nile")), "nile scene exists")
	_expect(TP.region_for_place("sefarrun") == "nile", "sefarrun -> nile")
	_expect(TP.nearest_region(30.0, 31.2) == "nile" and TP.nearest_region(-3.0, -60.0) == "hub", "nearest_region")
	var a: Transform3D = TP.arrival_transform("nile")
	_expect((-a.basis.z).dot(Vector3(-1150.0 + 575.0, 0.0, -170.0 + 48.0).normalized()) > 0.99, "nile arrival faces the plateau (forward = -Z)")
	for sc in ["res://planet_view/globe.tscn", "res://planet_view/globe_holo.tscn", "res://planet_view/world_map.tscn"]:
		var inst: Node3D = (load(sc) as PackedScene).instantiate()
		get_root().add_child(inst)
		await process_frame
		await process_frame
		var mk := inst.find_child("Markers", true, false)
		var n := mk.get_child_count() if mk else 0
		_expect(n >= 54, "%s builds markers (%d nodes)" % [sc, n])
		inst.queue_free()
		await process_frame
	var g: Node3D = (load("res://planet_view/globe.tscn") as PackedScene).instantiate()
	get_root().add_child(g)
	await process_frame
	g.focus_on("hub")
	var hub: Node3D = g.find_child("Place_hub", true, false)
	var tilt: Node3D = g.find_child("Tilt", true, false)
	var local_dir: Vector3 = (tilt.global_transform.affine_inverse() * hub.global_transform.origin).normalized()
	_expect(local_dir.z > 0.99, "focus_on('hub') turns the hub to face +Z (%s)" % local_dir)
	print("PLANET VIEW CHECK ", "OK" if ok else "FAILED")
	quit(0 if ok else 2)
