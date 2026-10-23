extends SceneTree
## The holotable's hologram and holo mode (holo, Oct 12, 2026).
##   godot --headless --debug --path <project> --script res://tests/test_holo.gd
## 1) the hub (25 % plants): the map builds from the hub's real data (places file frame, Terrain3D heights), sits on
##    the table (holo_anchor if there is one, else over the old map) and the old small map and globe hide
## 2) a made-up 8 km region record: the disc's scale doubles and everything still fits inside the disc
## 3) the markers match data/map/hub_places.json
## 4) E at the table enters holo mode (camera, frozen player); mouse drag turns, right-drag and Shift+drag tilt,
##    wheel zooms, all inside their limits; Space morphs disc -> globe -> disc (and it passes a mid-morph)
## 5) a click on a region pin opens its card and TRAVEL calls travel (a stub); a click on a place marker too
## 6) L opens the travel list and its Esc hands the table back to holo mode; Esc and E leave holo mode cleanly
##    (controls and camera back, the Esc menu stays shut, nothing paused); gamepad A / B / Y
## Round 2: the relief's vertical scale (x6 since the v3.2 merge, Shift+wheel x1 .. x12), the region's water, labels that never overlap on
## screen at three zooms (only tier-0 places at x1), the player beacon at every zoom, the holo_anchor mount over a
## floor projector (disc 2.6 m, globe 2.4 m, the light cone down to the lens).
## Round 3 (v3.2.1): tiny place models instead of pins: a mini for every tier-0 place at x1 standing on the relief
## (within 2 cm), real models for the garage / gazebo / Sparring Grounds and generic ones by kind, the garage drawn
## clearly at x1 (boost within the cap), under the triangle budget, folded away on the globe, clicking one opens the
## same card and TRAVEL; darker, solid markers and label plates.
## Also: no script errors or warnings from our files.

const HUB := "res://scenes/hub/hub_main.tscn"


class Catcher extends Logger:
	var ours: PackedStringArray = PackedStringArray()

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		var text := "%s %s %s" % [file, code, rationale]
		if text.contains("scripts/holo/") or text.contains("holo_map.gdshader") or text.contains("holo_beam.gdshader") or text.contains("holo_skirt.gdshader") or text.contains("holo_mini.gdshader") or text.contains("tests/test_holo") or text.contains("holotable_travel"):
			var kind := "WARNING" if error_type == ERROR_TYPE_WARNING else "ERROR"
			ours.append("%s %s:%d %s %s" % [kind, file, line, code, rationale])

	func _log_message(_message: String, _error: bool) -> void:
		pass


var catcher: Catcher = Catcher.new()
var results: Array[Array] = []
## reached through load(): this file compiles before the autoloads exist
var holo_map_s: GDScript
var holo_data_s: GDScript
var points_s: GDScript


func _initialize() -> void:
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(what: String, ok: bool, detail: String = "") -> void:
	results.append([what, ok, detail])


func _run() -> void:
	await process_frame
	get_root().size = Vector2i(1280, 720)   # headless windows are 64 x 64: the HUD bar would cover every click
	await process_frame
	var t0 := Time.get_ticks_msec()
	holo_map_s = load("res://scripts/holo/holo_map.gd")
	holo_data_s = load("res://scripts/holo/holo_region_data.gd")
	points_s = load("res://planet_view/travel_points.gd")
	var hub := (load(HUB) as PackedScene).instantiate() as Node3D
	hub.set_meta(&"flora_density", 0.25)
	root.add_child(hub)
	current_scene = hub
	for _i: int in 120:
		await physics_frame

	# --- 1) built from the hub's real data --------------------------------------------------------------------
	var map: Node3D = hub.find_child("HoloMap", true, false) as Node3D
	var ht: Node = hub.find_child("HolotableTravel", true, false)
	_check("the holotable carries the hologram", map != null and ht != null, str(map.get_path()).replace("/root/HubMain/", "") if map else "missing")
	if map == null or ht == null:
		_finish(t0)
		return
	for _i: int in 60:
		if bool(map.get("is_built")):
			break
		await process_frame
	var data: Object = map.get("data")
	_check("it builds in its first frames", bool(map.get("is_built")), "")
	var places_js: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/map/hub_places.json"))
	var terrain: Object = hub.get_node("Terrain/Terrain3D")
	# a dry probe (r2: on water the disc shows the water's surface, checked below)
	var probe := Vector2(300.0, -500.0)
	var real_h := float(terrain.get("data").call("get_height", Vector3(probe.x, 0.0, probe.y)))
	var our_h := float(data.call("height_at", probe.x, probe.y))
	_check("the frame comes from the places file (4096 m, origin %s)" % str(places_js["map_origin_godot"]),
		is_equal_approx(float(data.get("size_m")), float(places_js["map_size_m"])) and (data.get("origin") as Vector2).is_equal_approx(Vector2(float(places_js["map_origin_godot"][0]), float(places_js["map_origin_godot"][1]))),
		"size %.0f, origin %s" % [float(data.get("size_m")), str(data.get("origin"))])
	_check("the heights are the region's own terrain (a real range, a probe matches Terrain3D)",
		float(data.get("h_max")) - float(data.get("h_min")) > 20.0 and absf(our_h - real_h) < 6.0,
		"range %.1f .. %.1f m, probe %.1f vs terrain %.1f" % [float(data.get("h_min")), float(data.get("h_max")), our_h, real_h])
	var anchor := hub.find_child("holo_anchor", true, false) as Node3D
	var old_map := hub.find_child("holotable_map", true, false) as Node3D
	var old_globe := hub.find_child("holotable_globe", true, false) as Node3D
	var mount_ok := false
	if anchor:
		mount_ok = map.global_position.distance_to(anchor.global_position) < 0.5
	elif old_map:
		mount_ok = Vector2(map.global_position.x - old_map.global_position.x, map.global_position.z - old_map.global_position.z).length() < 0.6 and map.global_position.y > old_map.global_position.y
	_check("mounted on %s" % ("holo_anchor" if anchor else "the old map's spot (no holo_anchor in this gazebo)"), mount_ok,
		"map at %s" % str(map.global_position))
	_check("the old small map and globe are hidden", old_map != null and not old_map.visible and (old_globe == null or not old_globe.visible), "")

	# --- 3) markers match the places file ----------------------------------------------------------------------
	var file_ids := PackedStringArray()
	for p: Dictionary in places_js["places"]:
		file_ids.append(str(p["id"]))
	var node_ids := PackedStringArray()
	for n: Node in map.find_child("Places", true, false).get_children():
		node_ids.append(String(n.name).trim_prefix("Place_"))
	var grouped := 0
	for m: Dictionary in map.call("markers"):
		grouped += 1 + int(m["members"])
	var tier0 := 0
	for p: Dictionary in places_js["places"]:
		if int(p.get("tier", 0)) == 0 or str(p.get("id", "")) == "gazebo":   # (the gazebo's model shows from x1)
			tier0 += 1
	_check("a marker for every place in hub_places.json (%d); at x1 the %d tier-0 places show, close ones grouped" % [file_ids.size(), tier0],
		node_ids == file_ids and grouped <= tier0 and grouped >= tier0 - 2,
		"nodes %d, shown + grouped %d" % [node_ids.size(), grouped])


	# --- r3: tiny place models --------------------------------------------------------------------------------
	var turn_node := map.get("_turn") as Node3D
	var mini_detail := PackedStringArray()
	var minis_ok := true
	var kinds := {}
	for p: Dictionary in places_js["places"]:
		if int(p.get("tier", 0)) != 0 and str(p.get("id", "")) != "gazebo":
			continue
		var pid := str(p["id"])
		var ent: Dictionary = map.call("place_entry", pid)
		var mn: Dictionary = ent.get("mini", {})
		var node := ent.get("node") as Node3D
		if ent.is_empty() or mn.is_empty() or node == null or not node.visible or not bool(ent["shown"]):
			minis_ok = false
			mini_detail.append("%s: NO MINI" % pid)
			continue
		kinds[str(mn["kind"])] = true
		var foot: Vector3 = map.call("mini_foot", pid)
		# the model stands on the relief where it stands now (r3b: nudged off its spot when close to another)
		var fl := turn_node.to_local(foot)
		var fw: Vector2 = map.call("world_of_disc", Vector2(fl.x, fl.z))
		var spot_y: float = turn_node.to_global(map.call("disc_point", fw.x, fw.y)).y
		var dy := absf(foot.y - spot_y)
		if dy > 0.02:
			minis_ok = false
		mini_detail.append("%s %s %d tris dy %.1f cm" % [pid, str(mn["kind"]), int(mn["tris"]), dy * 100.0])
	_check("a tiny model stands on the relief (within 2 cm) at every tier-0 place at x1", minis_ok and mini_detail.size() == tier0, ", ".join(mini_detail))
	var g_ent: Dictionary = map.call("place_entry", "garage")
	var g_mini: Dictionary = g_ent["mini"]
	var g_ext := maxf((g_mini["size"] as Vector3).x, (g_mini["size"] as Vector3).z) * float(map.call("mini_scale", g_mini))
	var g_boost := float(map.call("mini_boost", g_mini, 1.0))
	var sp_mini: Dictionary = (map.call("place_entry", "sparring") as Dictionary)["mini"]
	var gz_mini: Dictionary = (map.call("place_entry", "gazebo") as Dictionary)["mini"]
	_check("the garage, the Sparring Grounds and the gazebo are the real models; the rest are generic (%s); the garage reads %.1f cm wide at x1 (boost x%.1f)" % [", ".join(PackedStringArray(kinds.keys())), g_ext * 100.0, g_boost],
		bool(g_mini["real"]) and bool(sp_mini["real"]) and bool(gz_mini["real"]) and kinds.has("stone") and kinds.has("arch") and kinds.has("crate")
		and g_ext > 0.35 and g_ext < 0.5 and g_boost >= 3.0 and g_boost <= float(map.get("mini_boost_real")) + 0.01,
		"garage %d tris, sparring %d, gazebo %d" % [int(g_mini["tris"]), int(sp_mini["tris"]), int(gz_mini["tris"])])
	var tri_x1 := int(map.call("mini_triangles"))
	var gz_ent: Dictionary = map.call("place_entry", "gazebo")
	var glade_ent: Dictionary = map.call("place_entry", "traveller_fire")   # Oct 15: a tier-1 place that still exists (the glade is gone)
	_check("triangle budget: the minis drawn at x1 total %d (under 40,000); the gazebo shows at x1, other tier-1 places (Traveller's fire) do not" % tri_x1,
		tri_x1 > 100 and tri_x1 < 40000 and (gz_ent["node"] as Node3D).visible and bool(gz_ent["shown"]) and not (glade_ent["node"] as Node3D).visible, "%d tris" % tri_x1)
	_r3b_checks(map, places_js)
	# the loft is part of the garage: it keeps a (dark) pin, no model of its own
	var loft: Dictionary = map.call("place_entry", "loft")
	_check("a place inside another model (the loft) keeps a small pin", (loft["mini"] as Dictionary).is_empty(), "")
	# zoomed in, the gazebo and the garage minis both stand and none grow past true size x1.2 .. cap
	map.call("set_zoom", 4.0)
	map.call("set_focus", Vector2(-8.0, 25.0))
	await process_frame
	var near_ok := (gz_ent["node"] as Node3D).visible and (g_ent["node"] as Node3D).visible
	var gz_foot: Vector3 = map.call("mini_foot", "gazebo")
	var g_foot: Vector3 = map.call("mini_foot", "garage")
	var apart := Vector2(gz_foot.x - g_foot.x, gz_foot.z - g_foot.z).length()
	_check("zoomed in (x4) the garage and the gazebo both stand on the map, apart (%.0f cm), and the boost eases (x%.1f)" % [apart * 100.0, float(map.call("mini_boost", g_mini, 4.0))],
		near_ok and apart > 0.1 and float(map.call("mini_boost", g_mini, 4.0)) < g_boost, "")
	map.call("set_zoom", 1.0)
	await process_frame
	# darker, solid markers: the beacon is not additive, and dark; labels carry a heavy dark plate
	var core := ((map.find_child("You", true, false) as Node3D).get_child(0) as MeshInstance3D).material_override as StandardMaterial3D
	var pin_head := ((loft["node"] as Node3D).get_child(1) as MeshInstance3D).material_override as StandardMaterial3D
	var some_label := (g_ent["label"] as Label3D)
	_check("markers are darker and solid: beacon core luminance %.2f (not additive), loft pin %.2f, label outline %d px at %.0f %%" % [core.albedo_color.get_luminance(), pin_head.albedo_color.get_luminance(), some_label.outline_size, some_label.outline_modulate.a * 100.0],
		core.blend_mode == BaseMaterial3D.BLEND_MODE_MIX and core.albedo_color.get_luminance() < 0.6 and pin_head.albedo_color.get_luminance() < 0.5
		and some_label.outline_size >= 16 and some_label.outline_modulate.a >= 0.9, "")

	# --- r2: relief scale, water ---------------------------------------------------------------------------------
	var span := float(data.get("h_max")) - float(data.get("h_min"))
	var true_rel := span * 2.0 * float(map.get("disc_radius")) / float(data.get("size_m"))
	var mat := (map.get("surface") as MeshInstance3D).material_override as ShaderMaterial
	var cap := float(map.get("max_relief"))
	_check("the relief is drawn at x6 the map's own scale, capped at max_relief (%.0f m of ground -> %.2f m on the disc, not %.2f m)" % [span, float(map.call("current_relief")), true_rel],
		is_equal_approx(float(map.get("relief_scale")), 6.0) and absf(float(map.call("current_relief")) - minf(true_rel * 6.0, cap)) < 0.002
		and absf(float(mat.get_shader_parameter("relief")) - minf(true_rel * 6.0, cap)) < 0.002,
		"shader relief %.3f, exaggeration x%.2f" % [float(mat.get_shader_parameter("relief")), float(map.call("vertical_exaggeration"))])
	var wtris: PackedVector3Array = data.get("water_tris")
	var share := float(data.call("water_share"))
	var wet_ok := false
	var wet_detail := "no water"
	if wtris.size() >= 3:
		var cxz := (wtris[0] + wtris[1] + wtris[2]) / 3.0
		var wimg: Image = data.get("water")
		var wuv: Vector2 = data.call("uv_of", cxz.x, cxz.z)
		var wpx := Vector2i(clampi(int(wuv.x * wimg.get_width()), 0, wimg.get_width() - 1), clampi(int(wuv.y * wimg.get_height()), 0, wimg.get_height() - 1))
		var surf_h := float(data.call("height_at", cxz.x, cxz.z))
		wet_ok = wimg.get_pixelv(wpx).r > 0.5 and surf_h > cxz.y - 3.0
		wet_detail = "a river point is wet: %s, disc height there %.1f m vs water %.1f m" % [str(wimg.get_pixelv(wpx).r > 0.5), surf_h, cxz.y]
	_check("rivers and lakes come from the region's own Water meshes (%.1f %% of the map, shown at their surface)" % (share * 100.0),
		wet_ok and share > 0.005 and share < 0.3 and float(mat.get_shader_parameter("has_water")) == 1.0, wet_detail)
	var pins := PackedStringArray()
	for n: Node in map.find_child("Pins", true, false).get_children():
		pins.append(String(n.name).trim_prefix("Pin_"))
	var regs := PackedStringArray()
	for r: Dictionary in points_s.call("list_regions"):
		regs.append(str(r["id"]))
	_check("a globe pin for every region (list_regions)", pins == regs, str(pins))

	# --- 2) a made-up 8 km region ------------------------------------------------------------------------------
	var big_rec := {"region": "test8k", "title": "TEST", "map_size_m": 8192.0, "map_origin_godot": [-4096.0, -4096.0],
		"places": [{"id": "far_ne", "name": "Far corner", "type": "view", "x": 2800.0, "z": -2800.0},
			{"id": "mid", "name": "Middle", "type": "plaza", "x": 0.0, "z": 0.0}],
		"height_fn": func(x: float, z: float) -> float: return 300.0 * sin(x * 0.001) * cos(z * 0.0013)}
	var big_data: Object = holo_data_s.call("from_record", big_rec)
	var big: Node3D = holo_map_s.new()
	big.call("use_data", big_data)
	root.add_child(big)
	await process_frame
	var small_scale := float(map.call("world_per_disc_m"))
	var big_scale := float(big.call("world_per_disc_m"))
	var aabb: AABB = (big.get("surface") as MeshInstance3D).mesh.get_aabb()
	var far_pt: Vector3 = big.call("disc_point", 2800.0, -2800.0)
	_check("an 8 km region: the scale doubles, the disc keeps its size and the far place still fits",
		is_equal_approx(big_scale, small_scale * 2.0) and absf(aabb.size.x - 2.0 * float(big.get("disc_radius"))) < 0.01
		and Vector2(far_pt.x, far_pt.z).length() < float(big.get("disc_radius")),
		"%.2f -> %.2f m per disc metre, disc %.2f m across, far place at %.2f m" % [small_scale, big_scale, aabb.size.x, Vector2(far_pt.x, far_pt.z).length()])
	big.queue_free()

	# --- r2: the new gazebo's floor projector: holo_anchor 1.0 m above its centre ---------------------------
	var fake := Node3D.new()
	fake.name = "FakeGazebo"
	root.add_child(fake)
	fake.global_position = Vector3(500.0, 3.0, 500.0)
	var proj := Node3D.new()
	proj.name = "projector"
	fake.add_child(proj)
	var lens := Node3D.new()
	lens.name = "holotable_map"
	proj.add_child(lens)
	lens.position = Vector3(0.0, 0.12, 0.0)
	var lens2 := Node3D.new()
	lens2.name = "holotable_globe"
	proj.add_child(lens2)
	var anc := Node3D.new()
	anc.name = "holo_anchor"
	proj.add_child(anc)
	anc.position = Vector3(0.0, 1.12, 0.0)
	var am: Node3D = holo_map_s.call("attach", fake, "hub")
	am.call("build_now")
	await process_frame
	var beam := am.find_child("Beam", true, false) as MeshInstance3D
	var cone := beam.mesh as CylinderMesh if beam else null
	var reach := (am.global_position.y - (beam.global_position.y - cone.height * 0.5)) if cone else 0.0
	_check("the new gazebo: the map floats on holo_anchor (1.0 m over the projector), disc 2.6 m, globe 2.4 m, light cone down to the lens",
		am.global_position.distance_to(anc.global_position) < 0.01 and is_equal_approx(2.0 * float(am.get("disc_radius")), 2.6)
		and is_equal_approx(2.0 * float(am.get("globe_radius")), 2.4) and absf(reach - 1.0) < 0.03 and not lens.visible and not lens2.visible,
		"map at %.2f m over the lens, cone reaches %.2f m" % [am.global_position.y - lens.global_position.y, reach])
	fake.queue_free()

	# --- 4) E enters holo mode -------------------------------------------------------------------------------
	var player := hub.get_node("Player") as CharacterBody3D
	var hud: Node = hub.get_node("Hud")
	var hm: Node = ht.get("holo_mode")
	# v3.2 merge: stand on the deck 2.2 m from the projector, facing it (the gazebo moved, so no fixed spot)
	var ip: Vector3 = ht.call("interact_position")
	player.global_position = Vector3(ip.x + 2.2, ip.y - 0.95, ip.z)
	player.velocity = Vector3.ZERO
	for _i: int in 30:
		await physics_frame
	player.look_at(Vector3(ip.x, player.global_position.y, ip.z), Vector3.UP)
	for _i: int in 10:
		await physics_frame
	_check("the use hint at the table offers the holo map", player.call("_find_usable") == ht and str(ht.call("use_hint")).contains("holo"), str(ht.call("use_hint")))
	_key(KEY_E)
	await _frames(4)
	_check("E enters holo mode: holo camera on, player frozen", hm != null and bool(hm.get("active")) and get_root().get_camera_3d() != null
		and get_root().get_camera_3d().name == "HoloCamera" and not bool(player.get("controls_enabled")),
		"state %s, camera %s" % [str(hm.get("state")) if hm else "?", str(get_root().get_camera_3d().name) if get_root().get_camera_3d() else "none"])
	# r3b: the first look is lower (the models show some side) and the garage's big door faces the camera
	var g_e: Dictionary = map.call("place_entry", "garage")
	var g_mi := (g_e["node"] as Node3D).get_child(1).get_node("Mini") as Node3D
	var door_l: Vector2 = (g_e["mini"] as Dictionary)["door_dir"]
	var door_w := g_mi.global_basis * Vector3(door_l.x, 0.0, door_l.y)
	var look_dir: Vector3 = hm.get("_dir")
	var door_off := rad_to_deg(Vector3(door_w.x, 0.0, door_w.z).normalized().angle_to(Vector3(look_dir.x, 0.0, look_dir.z).normalized()))
	_check("on entering, the camera looks from a lower angle (%.0f deg, was 38) and the garage's door faces it (%.0f deg off, three-quarter view)" % [float(hm.get("tilt")), door_off],
		float(hm.get("tilt")) <= 32.0 and door_off < 35.0 and door_off > 8.0, "")
	await _seconds(0.8)
	var vp_size := get_root().get_visible_rect().size
	var mid := vp_size * 0.5 + Vector2(0, 120)
	var turn0 := float(map.get("turn"))
	await _drag(mid, mid + Vector2(160, 0), MOUSE_BUTTON_LEFT)
	var turn1 := float(map.get("turn"))
	var tilt0 := float(hm.get("tilt"))
	await _drag(mid, mid + Vector2(0, 80), MOUSE_BUTTON_RIGHT)
	var tilt1 := float(hm.get("tilt"))
	Input.parse_input_event(_shift(true))
	await _drag(mid, mid + Vector2(0, -60), MOUSE_BUTTON_LEFT)
	Input.parse_input_event(_shift(false))
	var tilt2 := float(hm.get("tilt"))
	await _drag(mid, mid + Vector2(0, 4000), MOUSE_BUTTON_RIGHT)
	var tilt_max := float(hm.get("tilt"))
	_check("mouse: drag turns, right-drag and Shift+drag tilt (and the tilt stops at its limit)",
		absf(turn1 - turn0) > 0.5 and tilt1 > tilt0 and tilt2 < tilt1 and is_equal_approx(tilt_max, float(hm.get("tilt_max"))),
		"turn %.2f -> %.2f, tilt %.1f -> %.1f -> %.1f, max %.1f" % [turn0, turn1, tilt0, tilt1, tilt2, tilt_max])
	_wheel(mid, MOUSE_BUTTON_WHEEL_UP, 3)
	await _frames(2)
	var z1 := float(map.get("zoom"))
	_wheel(mid, MOUSE_BUTTON_WHEEL_UP, 40)
	await _frames(2)
	var zmax := float(map.get("zoom"))
	_wheel(mid, MOUSE_BUTTON_WHEEL_DOWN, 60)
	await _frames(2)
	var zmin := float(map.get("zoom"))
	_check("wheel zooms the disc into the region, between x1 and x%.0f" % float(map.get("max_zoom")),
		z1 > 1.2 and is_equal_approx(zmax, float(map.get("max_zoom"))) and is_equal_approx(zmin, 1.0), "x%.2f, x%.2f, x%.2f" % [z1, zmax, zmin])
	hm.set("tilt", 30.0)

	# r2: Shift+wheel sets the relief (x1 .. x12; x6 by default since the v3.2 merge)
	_wheel(mid, MOUSE_BUTTON_WHEEL_UP, 2, true)
	await _frames(2)
	var rs6 := float(map.get("relief_scale"))
	var rel6 := float(mat.get_shader_parameter("relief"))
	_wheel(mid, MOUSE_BUTTON_WHEEL_UP, 10, true)
	await _frames(2)
	var rs_hi := float(map.get("relief_scale"))
	_wheel(mid, MOUSE_BUTTON_WHEEL_DOWN, 20, true)
	await _frames(2)
	var rs_lo := float(map.get("relief_scale"))
	_check("Shift+wheel raises and flattens the relief between x1 and x12 (the zoom stays)", is_equal_approx(rs6, 8.0) and absf(rel6 - minf(true_rel * 8.0, cap)) < 0.002
		and is_equal_approx(rs_hi, 12.0) and is_equal_approx(rs_lo, 1.0) and is_equal_approx(float(map.get("zoom")), 1.0),
		"x%.0f (%.3f m), x%.0f, x%.0f" % [rs6, rel6, rs_hi, rs_lo])
	map.call("set_relief_scale", 6.0)

	# r2: no two labels overlap on screen, at three zooms; at x1 only tier-0 places are named
	var overlap_detail := PackedStringArray()
	var overlap_ok := true
	var tier_ok := true
	for zz: float in [1.0, 2.6, 6.0]:
		map.call("set_zoom", zz)
		map.call("set_focus", Vector2(0.0, 40.0))
		await _frames(3)
		await _seconds(0.15)
		var rects: Array[Rect2] = []
		var names := PackedStringArray()
		for l: Node in map.find_children("*", "Label3D", true, false):
			var lab := l as Label3D
			if not lab.is_visible_in_tree() or lab.modulate.a < 0.05:
				continue
			var r := _label_box(cam_now(), lab)
			if r.size == Vector2.ZERO or not Rect2(Vector2.ZERO, vp_size).intersects(r):
				continue
			for q: Rect2 in rects:
				if q.intersects(r):
					overlap_ok = false
					overlap_detail.append("OVERLAP at x%.1f: %s" % [zz, lab.text])
			rects.append(r)
			names.append(lab.text)
			if is_equal_approx(zz, 1.0) and lab.get_parent().name.begins_with("Place_"):
				for p: Dictionary in places_js["places"]:
					if lab.get_parent().name == "Place_%s" % str(p["id"]) and int(p.get("tier", 0)) != 0 and str(p["id"]) != "gazebo":   # (the gazebo, where you stand, is named from x1)
						tier_ok = false
		overlap_detail.append("x%.1f: %d labels" % [zz, rects.size()])
		if rects.size() < 3:
			overlap_ok = false
	_check("labels never overlap on screen at x1, x2.6 and x6 (only tier-0 places named at x1)", overlap_ok and tier_ok, ", ".join(overlap_detail))

	# r2: the player beacon: on the disc with its arrow the way you face; zoomed in far away, an arrow at the rim
	map.call("set_zoom", 1.0)
	await _frames(3)
	var you := map.find_child("You", true, false) as Node3D
	var away := map.find_child("YouAway", true, false) as Node3D
	var arrow := map.find_child("Arrow", true, false) as Node3D
	var fwd := -player.global_basis.z
	var want_yaw := atan2(-fwd.x, -fwd.z)
	var beacon_x1 := you.is_visible_in_tree() and not away.visible and absf(angle_difference(arrow.rotation.y, want_yaw)) < 0.05
	map.call("zoom_at", 8.0, Vector2(1500.0, -1500.0))
	await _frames(3)
	var beacon_x8 := away.is_visible_in_tree() and not you.visible
	map.call("set_focus", Vector2(player.global_position.x, player.global_position.z))
	await _frames(3)
	var beacon_x8_here := you.is_visible_in_tree()
	_check("the player beacon shows at every zoom (x1 with its arrow the way you face; x8 elsewhere: an arrow at the rim; x8 here)",
		beacon_x1 and beacon_x8 and beacon_x8_here, "x1 %s, x8 away %s, x8 here %s" % [beacon_x1, beacon_x8, beacon_x8_here])
	map.call("set_zoom", 1.0)
	await _frames(2)

	# disc -> globe -> disc
	_key(KEY_SPACE)
	await _seconds(0.8)
	var mid_morph := float(map.get("morph"))
	await _seconds(1.4)
	var globe_morph := float(map.get("morph"))
	var pins_on := (map.find_child("Pins", true, false) as Node3D).visible
	var skirt_gone := not (map.find_child("Skirt", true, false) as Node3D).visible
	_check("Space morphs the disc into the globe (smoothly: %.2f half way; the slab side folds away)" % mid_morph, mid_morph > 0.15 and mid_morph < 0.85 and is_equal_approx(globe_morph, 1.0) and pins_on and skirt_gone and bool(map.get("showing_globe")),
		"mid %.2f, end %.2f, pins %s, skirt hidden %s" % [mid_morph, globe_morph, pins_on, skirt_gone])

	_check("the minis fold away on the globe (none drawn, none clickable)", int(map.call("mini_triangles")) == 0
		and (map.call("markers") as Array).all(func(m: Dictionary) -> bool: return str(m["kind"]) == "region"), "%d tris" % int(map.call("mini_triangles")))

	# --- 5) a pin's card and TRAVEL (stub) -------------------------------------------------------------------
	var calls: Array = []
	hm.set("travel_handler", func(kind: String, id: String) -> bool:
		calls.append([kind, id])
		return true)
	var cam := get_root().get_camera_3d()
	var to_cam := cam.global_position - map.global_position
	to_cam.y = 0.0
	map.call("face_region", "nile", to_cam.normalized())
	await _frames(3)
	var nile_pin := map.find_child("Pin_nile", true, false) as Node3D
	var at := cam.unproject_position((nile_pin.get_child(1) as Node3D).global_position)
	_click(at)
	await _frames(3)
	var sel: Dictionary = hm.get("selected")
	_check("click on the Sefarrun pin opens its card (name, distance)", bool(hm.call("is_card_open")) and str(sel.get("id", "")) == "nile"
		and str(hm.call("card_info", sel)).contains("km away"), "%s at %s: %s" % [str(sel.get("id", "none")), str(at), str(hm.call("card_info", sel)) if not sel.is_empty() else ""])
	_key(KEY_ENTER)
	await _frames(2)
	_check("TRAVEL on the card calls travel for the region", calls.size() == 1 and calls[0] == ["region", "nile"], str(calls))
	_key(KEY_ESCAPE)
	await _frames(2)
	_check("Esc closes the card first (holo mode stays on, no Esc menu)", not bool(hm.call("is_card_open")) and bool(hm.get("active")) and not bool(hud.call("is_menu_open")), "")
	_joy(JOY_BUTTON_Y)
	await _seconds(2.0)
	_check("gamepad Y morphs back to the disc", is_equal_approx(float(map.get("morph")), 0.0) and not bool(map.get("showing_globe")), "morph %.2f" % float(map.get("morph")))

	# a place on the disc
	var ms: Array = map.call("markers")
	var target: Dictionary = {}
	for m: Dictionary in ms:
		if str(m["kind"]) == "place" and int(m["members"]) == 0 and not ((map.call("place_entry", str(m["id"])) as Dictionary)["mini"] as Dictionary).is_empty():
			var p := cam.unproject_position(_head(m))
			if Rect2(Vector2(40, 80), vp_size - Vector2(80, 160)).has_point(p) and (target.is_empty() or Vector2(float(m["x"]), float(m["z"])).length() > Vector2(float(target["x"]), float(target["z"])).length()):
				target = m
	if not target.is_empty():
		_click(cam.unproject_position(_head(target)))
		await _frames(3)
	var psel: Dictionary = hm.get("selected")
	var go_btn: Button = hm.get("_card_go")
	if go_btn and not go_btn.disabled:
		go_btn.pressed.emit()
	await _frames(2)
	_check("click on a place's tiny model opens its card; TRAVEL calls fast travel", not target.is_empty() and str(psel.get("id", "")) == str(target["id"])
		and calls.size() == 2 and calls[1] == ["place", str(target["id"])], "%s: %s, calls %s" % [str(target.get("id", "none")), str(hm.call("card_info", psel)) if not psel.is_empty() else "", str(calls)])
	_joy(JOY_BUTTON_B)
	await _frames(2)

	# --- 6) the travel list and back, then leave -------------------------------------------------------------
	_key(KEY_L)
	await _frames(4)
	var panel: Node = ht.get("panel")
	_check("L opens the travel list over the table", panel != null and bool(ht.get("is_open")) and str(hm.get("state")) == "list" and not (map as Node3D).visible, "state %s" % hm.get("state"))
	_key(KEY_ESCAPE)
	await _seconds(1.0)
	_check("Esc on the list hands the table back to holo mode", not bool(ht.get("is_open")) and str(hm.get("state")) == "on" and get_root().get_camera_3d().name == "HoloCamera"
		and (map as Node3D).visible and not bool(player.get("controls_enabled")) and not bool(hud.call("is_menu_open")),
		"state %s, camera %s, controls %s" % [hm.get("state"), get_root().get_camera_3d().name, player.get("controls_enabled")])
	_key(KEY_ESCAPE)
	await _seconds(1.0)
	_check("Esc leaves holo mode cleanly: controls and the player's camera back, no Esc menu, not paused",
		str(hm.get("state")) == "off" and bool(player.get("controls_enabled")) and get_root().get_camera_3d() == player.call("active_camera")
		and not bool(hud.call("is_menu_open")) and not paused and hub.find_child("HoloCamera", true, false) == null,
		"state %s, controls %s, camera %s, menu %s" % [hm.get("state"), player.get("controls_enabled"), get_root().get_camera_3d().name, hud.call("is_menu_open")])
	_key(KEY_E)
	await _frames(4)
	var in_again := bool(hm.get("active"))
	_key(KEY_E)
	await _seconds(1.0)
	_check("E enters again and E leaves again", in_again and str(hm.get("state")) == "off" and bool(player.get("controls_enabled")), "")
	_key(KEY_ESCAPE)
	await _frames(3)
	_check("after holo mode Esc opens the Esc menu as usual", bool(hud.call("is_menu_open")), "")
	_key(KEY_ESCAPE)
	await _frames(3)
	_finish(t0)


func _head(m: Dictionary) -> Vector3:
	return ((m["node"] as Node3D).get_child(1) as Node3D).global_position


func _shift(down: bool) -> InputEventKey:
	var ev := InputEventKey.new()
	ev.keycode = KEY_SHIFT
	ev.physical_keycode = KEY_SHIFT
	ev.pressed = down
	return ev


func _drag(from: Vector2, to: Vector2, button: MouseButton) -> void:
	var down := InputEventMouseButton.new()
	down.button_index = button
	down.position = from
	down.global_position = from
	down.pressed = true
	get_root().push_input(down)
	var steps := 8
	var last := from
	for i: int in steps:
		var p := from.lerp(to, float(i + 1) / float(steps))
		var mv := InputEventMouseMotion.new()
		mv.position = p
		mv.global_position = p
		mv.relative = p - last
		mv.button_mask = MOUSE_BUTTON_MASK_LEFT if button == MOUSE_BUTTON_LEFT else MOUSE_BUTTON_MASK_RIGHT
		last = p
		get_root().push_input(mv)
		await process_frame
	var up := InputEventMouseButton.new()
	up.button_index = button
	up.position = to
	up.global_position = to
	up.pressed = false
	get_root().push_input(up)
	await process_frame


func _wheel(at: Vector2, b: MouseButton, n: int, shift: bool = false) -> void:
	for _i: int in n:
		for down: bool in [true, false]:
			var ev := InputEventMouseButton.new()
			ev.button_index = b
			ev.position = at
			ev.global_position = at
			ev.pressed = down
			ev.shift_pressed = shift
			get_root().push_input(ev)


func cam_now() -> Camera3D:
	return get_root().get_camera_3d()


## A Label3D's box on screen, measured here from its font (not the map's own declutter maths).
func _label_box(cam: Camera3D, l: Label3D) -> Rect2:
	var at := l.global_position
	if cam.is_position_behind(at):
		return Rect2()
	var px := get_root().get_visible_rect().size.y / (2.0 * tan(deg_to_rad(cam.fov) * 0.5))
	var k := l.pixel_size * px * l.global_basis.get_scale().y
	var f: Font = l.font if l.font else ThemeDB.fallback_font
	var wh := f.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.font_size) * k
	return Rect2(cam.unproject_position(at) + Vector2(l.offset.x, -l.offset.y) * k - wh * 0.5, wh)


func _seconds(t: float) -> void:
	await create_timer(t).timeout


func _frames(n: int) -> void:
	for _i: int in n:
		await process_frame


func _key(k: Key) -> void:
	for down: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = k
		ev.physical_keycode = k
		ev.pressed = down
		get_root().push_input(ev)


func _joy(b: JoyButton) -> void:
	for down: bool in [true, false]:
		var ev := InputEventJoypadButton.new()
		ev.button_index = b
		ev.pressed = down
		get_root().push_input(ev)


func _click(at: Vector2) -> void:
	var mv := InputEventMouseMotion.new()
	mv.position = at
	mv.global_position = at
	get_root().push_input(mv)
	for down: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.position = at
		ev.global_position = at
		ev.pressed = down
		get_root().push_input(ev)


func _finish(t0: int) -> void:
	_check("no script errors or warnings from the holo files", catcher.ours.is_empty(), "%d" % catcher.ours.size())
	var passed := 0
	for r: Array in results:
		if r[1]:
			passed += 1
		print("HOLO %s  %s  %s" % ["PASS" if r[1] else "FAIL", r[0], r[2]])
	for line: String in catcher.ours:
		print("HOLO   ", line)
	var all_ok := passed == results.size()
	print("HOLO %d/%d checks passed in %.1f s (real time); RESULT %s" % [passed, results.size(), float(Time.get_ticks_msec() - t0) / 1000.0, "PASS" if all_ok else "FAIL"])
	quit(0 if all_ok else 1)


# --- round 3b: real colours, outline, no platter, x1 spacing ----------------------------------------------------

const REAL_SOURCES := {
	"garage": ["res://assets/hub/hub_shell.glb", "res://assets/hub/hub_mound.glb", "res://assets/hub/hub_door.glb", "res://assets/hub/hub_loft.glb"],
	"gazebo": ["res://assets/stations/gazebo_holotable.glb"],
}


func _r3b_checks(map: Node3D, _places_js: Dictionary) -> void:
	# 1) the minis show their models' own colours: average colour of the mini against the average of the source materials
	var sparring_paths: Array = []
	var gd: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/sparring/grounds.json"))
	for pc: Variant in gd.get("pieces", []):
		var gp := "res://assets/sparring/%s.glb" % str((pc as Dictionary).get("piece", ""))
		if ResourceLoader.exists(gp):
			sparring_paths.append(gp)   # one entry per placement, like the mini (a piece standing twice counts twice)
	var target_glb := {"dummy": "training_dummy", "construct": "crystal_construct"}
	for tg: Variant in gd.get("targets", []):
		var tgp := "res://assets/sparring/%s.glb" % str(target_glb.get(str((tg as Dictionary).get("type", "")), ""))
		if ResourceLoader.exists(tgp):
			sparring_paths.append(tgp)
	var sources := REAL_SOURCES.duplicate()
	sources["sparring"] = sparring_paths
	var col_detail := PackedStringArray()
	var col_ok := true
	for id: String in sources:
		var mdl: Dictionary = (map.call("place_entry", id) as Dictionary)["mini"]
		var got := _mesh_mean_colour(mdl["mesh"] as Mesh)
		var want := _source_mean_colour(sources[id])
		var dh := absf(got.h - want.h)
		dh = minf(dh, 1.0 - dh)
		# a grey has no real hue: only compare hues when both are coloured
		var hue_ok := dh < 0.07 or (got.s < 0.12 and want.s < 0.12)
		var ok := hue_ok and absf(got.s - want.s) < 0.2 and absf(got.v - want.v) < 0.2
		# and the colours are not one flat grey: the real models carry several different paints
		var seen := {}
		for cv: Color in (mdl["mesh"] as Mesh).surface_get_arrays(0)[Mesh.ARRAY_COLOR]:
			seen[Vector3i((cv.r * 40.0) as int, (cv.g * 40.0) as int, (cv.b * 40.0) as int)] = true
		ok = ok and seen.size() >= 4
		col_ok = col_ok and ok
		col_detail.append("%d colours; " % seen.size() + "%s mini h%.2f s%.2f v%.2f vs model h%.2f s%.2f v%.2f" % [id, got.h, got.s, got.v, want.h, want.s, want.v])
	_check("the minis keep their models' own colours (average hue, saturation and brightness match the source materials)", col_ok, "; ".join(col_detail))
	# not one tint over everything: the shader has no tint, each mini's colours vary
	var any_tint := false
	for e: Dictionary in map.get("_places"):
		if (e["mini"] as Dictionary).is_empty():
			continue
		var mi := (e["node"] as Node3D).get_child(1).get_node("Mini") as MeshInstance3D
		var sm := mi.material_override as ShaderMaterial
		any_tint = any_tint or sm.get_shader_parameter("tint") != null
	_check("no single tint colour is laid over the minis", not any_tint, "")
	# 2) outline pass and the smoothed-normal channel
	var outline_ok := true
	var ring_ok := true
	var n_min := 0
	var feet: Array[Vector3] = []
	var leader_ok := true
	var leaders := 0
	for e: Dictionary in map.get("_places"):
		if (e["mini"] as Dictionary).is_empty() or not bool(e["shown"]) or not (e["node"] as Node3D).visible:
			continue
		n_min += 1
		var node := e["node"] as Node3D
		var mi := node.get_child(1).get_node("Mini") as MeshInstance3D
		var sm := mi.material_override as ShaderMaterial
		var line := sm.next_pass as ShaderMaterial
		outline_ok = outline_ok and line != null and line.shader.code.contains("cull_front") and float(line.get_shader_parameter("inv_k")) > 0.0 \
			and (mi.mesh.surface_get_format(0) & Mesh.ARRAY_FORMAT_CUSTOM0) != 0
		# no dark platter: only a thin ring on the ground
		var pad := node.get_child(0) as Node3D
		for c: Node in pad.get_children():
			var mm := (c as MeshInstance3D).mesh
			ring_ok = ring_ok and mm is TorusMesh and (mm as TorusMesh).inner_radius >= 0.95
		feet.append(map.call("mini_foot", str((e["p"] as Dictionary)["id"])))
		var nudged := (e["nudge"] as Vector2).length() > 0.012
		var lv := (e["leader"] as Node3D).visible
		leader_ok = leader_ok and (lv == nudged)
		if lv:
			leaders += 1
	_check("every mini has a dark outline pass (inverted hull, %d minis) and the platter is gone (only a thin ring)" % n_min, outline_ok and ring_ok and n_min >= 7, "")
	# 3) readable at x1: no two minis closer than 6 cm, a leader line for every nudged one
	var min_gap := 9.0
	for i: int in feet.size():
		for j: int in range(i + 1, feet.size()):
			min_gap = minf(min_gap, Vector2(feet[i].x - feet[j].x, feet[i].z - feet[j].z).length())
	_check("at x1 no two minis stand closer than 6 cm (closest %.1f cm), and nudged ones have a leader line (%d)" % [min_gap * 100.0, leaders],
		min_gap >= 0.0595 and leader_ok and leaders >= 1, "")


func _mesh_mean_colour(m: Mesh) -> Color:
	var cs := m.surface_get_arrays(0)[Mesh.ARRAY_COLOR] as PackedColorArray
	var sum := Vector3.ZERO
	for c: Color in cs:
		sum += Vector3(c.r, c.g, c.b)
	sum /= float(maxi(cs.size(), 1))
	return Color(sum.x, sum.y, sum.z).linear_to_srgb()


## Average colour of the source models, read straight from the .glb files' own material list (glTF baseColorFactor,
## linear), weighted by triangles, in sRGB: independent of the code that builds the minis.
func _source_mean_colour(paths: Array) -> Color:
	var sum := Vector3.ZERO
	var wsum := 0.0
	for path: Variant in paths:
		var f := FileAccess.open(str(path), FileAccess.READ)
		if f == null:
			continue
		f.seek(12)
		var jlen := f.get_32()
		f.get_32()
		var j: Variant = JSON.parse_string(f.get_buffer(jlen).get_string_from_utf8())
		if not j is Dictionary:
			continue
		var jd: Dictionary = j
		var mats: Array = jd.get("materials", [])
		var accs: Array = jd.get("accessors", [])
		var meshes: Array = jd.get("meshes", [])
		for nd: Variant in jd.get("nodes", []):
			var nn := nd as Dictionary
			var low := str(nn.get("name", "")).to_lower()
			if not nn.has("mesh") or low.contains("collision") or low.contains("col_"):
				continue
			var fiddly := false
			for w: String in HoloMinis.DETAIL_SKIP:
				fiddly = fiddly or low.contains(w)
			if fiddly:
				continue   # (thin roots, vines and the like are left out of a mini on purpose)
			for pr: Variant in (meshes[int(nn["mesh"])] as Dictionary).get("primitives", []):
				var prd := pr as Dictionary
				var tris := 0.0
				if prd.has("indices"):
					tris = float((accs[int(prd["indices"])] as Dictionary)["count"]) / 3.0
				else:
					tris = float((accs[int((prd["attributes"] as Dictionary)["POSITION"])] as Dictionary)["count"]) / 3.0
				var bc := [1.0, 1.0, 1.0]
				if prd.has("material"):
					var pbr: Dictionary = (mats[int(prd["material"])] as Dictionary).get("pbrMetallicRoughness", {})
					bc = pbr.get("baseColorFactor", [1.0, 1.0, 1.0])
				sum += Vector3(float(bc[0]), float(bc[1]), float(bc[2])) * tris
				wsum += tris
	sum /= maxf(wsum, 1.0)
	return Color(sum.x, sum.y, sum.z).linear_to_srgb()
