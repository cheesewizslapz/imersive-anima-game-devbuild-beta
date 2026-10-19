# Hollowmaw region importer for Terrain3D 1.0.x (Godot 4.7), based on the Nile importer (import_region_nile.gd).
#
# What it does (headless, no editor needed):
#   1. loads the 16-bit canyon heightmap (raw R16, 4096 x 4096, 1 m per pixel, metres = 1200 + value * 0.02)
#      and the colour map
#   2. creates a Terrain3D node (region size 1024, vertex spacing 1 m) with the canyon terrain shader
#      (terrain3d_toon_hollowmaw.gdshader: rock layers painted by height, ink ledge lines, crystal veins,
#      night layer glow) and its layer palette, and imports both images with a -1397 m offset
#   3. builds the water: the river strip (UVs in metres along the flow), the Glimmerfall creek strip with its
#      pools (split at the waterfall) and the waterfall sheet (its own toon waterfall shader)
#   4. adds markers from region_meta.json: arrival pad, river, beach, waterfall, spring, viewpoints, arches,
#      floating shards, buttes, and the switchback trail as a Path3D
#   5. saves the Terrain3D data folder, materials, meshes and res://world_data_hollowmaw/region_hollowmaw.tscn
#   6. reloads the saved scene and checks heights at known points (verify_points.json), then writes
#      hollowmaw_world.tscn (sky, low sun for long canyon shadows, depth haze, shader globals, mood, region)
#
# Run:
#   godot --headless --path <project> --import          (first time only, registers the add-on)
#   godot --headless --path <project> --script res://world_data_hollowmaw/import_region_hollowmaw.gd
#
# Expects (copy from region_hollowmaw/out/maps/ into res://world_data_hollowmaw/source/, with an empty .gdignore):
#   region_height_4096.r16, region_colour_4096.png, region_meta.json, verify_points.json, strata_palette_1024.png
# and the look kit at res://look/anima_world/ (the shaders include it by full path).
#
# World placement: the river surface at the region centre is world (0, 0, 0).
#   region pixel (i, j)  ->  world (i - 2048,  metres - 1397,  j - 2048)
extends SceneTree

const DIR := "res://world_data_hollowmaw/"
const SRC := DIR + "source/"
const DATA_DIR := DIR + "region_data"
const SCENE_PATH := DIR + "region_hollowmaw.tscn"
const MAT_PATH := DIR + "terrain_material_hollowmaw.tres"
const ASSETS_PATH := DIR + "terrain_assets_hollowmaw.tres"
const PLACEHOLDER_TEX_PATH := DIR + "toon_placeholder_tex.res"
const PALETTE_TEX_PATH := DIR + "strata_palette.res"
const RIVER_MESH_PATH := DIR + "water_river_mesh.res"
const CREEK_MESH_PATH := DIR + "water_creek_mesh.res"
const FALL_MESH_PATH := DIR + "waterfall_mesh.res"
const RIVER_MAT_PATH := DIR + "water_hollowmaw_river.tres"
const CREEK_MAT_PATH := DIR + "water_hollowmaw_creek.tres"
const FALL_MAT_PATH := DIR + "waterfall_hollowmaw.tres"
const WORLD_SCENE_PATH := DIR + "hollowmaw_world.tscn"
const ENV_PATH := DIR + "hollowmaw_environment.tres"
const TERRAIN_SHADER := DIR + "terrain3d_toon_hollowmaw.gdshader"
const WATER_SHADER := "res://look/anima_world/toon_water.gdshader"
const FALL_SHADER := DIR + "toon_waterfall.gdshader"
const SIZE := 4096
const R16_RANGE := Vector2(1200.0, 2510.7)  # 16-bit value 0..65535 -> 1200.00 .. 2510.70 m (0.02 m steps)
const BASE_Y := 1397.0                       # river surface above planet sea level (m) = world y 0
const IMPORT_POS := Vector3(-2048.0, 0.0, -2048.0)

var ok_all := true


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _fail(msg: String) -> void:
	push_error(msg)
	print("IMPORT FAILED: ", msg)
	quit(1)


# Canyon settings for the toon terrain. The paint multiplies Terrain3D's colour map on gentle ground, so its own
# colours are near-white (the painted colour map gives the hue); on steep ground the layer palette takes over.
static func canyon_params() -> Dictionary:
	return {
		"toon_bands": 2, "toon_band_offset": -0.12, "toon_band_edge": 0.02, "toon_shadow_floor": 0.56,
		"toon_shadow_tint": Color(0.62, 0.56, 0.96),           # violet canyon shadows
		"water_level": 0.0, "sand_height": 0.5, "wet_sand_height": 0.12,
		"rock_slope": 0.30, "high_height": 9999.0, "snow_height": 9999.0, "edge_wobble": 0.5,
		"sand_color": Color(1.0, 0.97, 0.95), "wet_sand_color": Color(0.86, 0.82, 0.86),
		"underwater_color": Color(0.82, 0.96, 0.95),
		"grass_color": Color(0.96, 0.96, 0.96), "grass_dark_color": Color(0.86, 0.84, 0.90),
		"grass_light_color": Color(1.0, 1.0, 1.0),
		"rock_color": Color(0.93, 0.90, 0.94), "rock_dark_color": Color(0.78, 0.72, 0.84),
		"rock_light_color": Color(1.0, 0.98, 0.98), "cliff_rim": 0.07,
		"patch_scale": 0.035, "patch_dark": 0.36, "patch_light": 0.66,
		"moss_a_amount": 0.0, "moss_b_amount": 0.0,
		"rock_plate_scale": 0.12, "strata_spacing": 0.0,
		"biome_map_mode": 0, "spherical_world": false, "color_map_strength": 1.0,
		"strata_base": 1380.0 - BASE_Y, "strata_texels": 1024.0, "strata_dip_z": -0.03,
		"strata_rock_slope": 0.30, "strata_strength": 1.0, "ledge_line_strength": 0.6, "ledge_line_width": 0.45,
		"subline_strength": 0.16, "ledge_fade_m_per_px": 3.0, "plate_scale": 0.085,
		"vein_scale": 0.022, "vein_width": 0.008, "vein_glow_day": 0.35, "vein_glow_night": 2.6,
		"sparkle_amount": 1.6, "night_wave_period": 16.0, "night_wave_strength": 0.85, "band_count": 18.0,
	}


func _make_palette() -> Texture2D:
	var img := Image.load_from_file(ProjectSettings.globalize_path(SRC + "strata_palette_1024.png"))
	if img == null or img.is_empty():
		return null
	img.convert(Image.FORMAT_RGBA8)
	var tex := ImageTexture.create_from_image(img)
	ResourceSaver.save(tex, PALETTE_TEX_PATH)
	return load(PALETTE_TEX_PATH)


func _make_material(palette: Texture2D) -> Resource:
	var mat: Resource = ClassDB.instantiate("Terrain3DMaterial")
	mat.set("shader_override_enabled", true)
	mat.set("shader_override", load(TERRAIN_SHADER))
	mat.set("world_background", 0)       # no flat plane outside the 4 km terrain
	mat.set("show_checkered", false)
	return mat


func _make_assets() -> Resource:
	# Terrain3D shows a debug checkerboard when it has no texture: one white placeholder (never sampled by the
	# toon shader), saved as its own file so Terrain3D can free editor copies.
	var img := Image.create(64, 64, true, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1))
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	ResourceSaver.save(tex, PLACEHOLDER_TEX_PATH)
	tex = load(PLACEHOLDER_TEX_PATH)
	var ta: Resource = ClassDB.instantiate("Terrain3DTextureAsset")
	ta.set("name", "toon_placeholder")
	ta.set("albedo_texture", tex)
	var assets: Resource = ClassDB.instantiate("Terrain3DAssets")
	assets.call("set_texture", 0, ta)
	ResourceSaver.save(assets, ASSETS_PATH)
	return load(ASSETS_PATH)


func _water_material(kind: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(WATER_SHADER)
	var p := {
		"toon_shadow_floor": 0.6, "toon_shadow_tint": Color(0.62, 0.62, 0.98),
		"shallow_color": Color(0.46, 0.97, 0.92), "mid_color": Color(0.14, 0.82, 0.88),
		"deep_color": Color(0.07, 0.56, 0.78), "shallow_depth": 0.5, "deep_depth": 2.8, "band_wobble": 0.45,
		"shallow_alpha": 0.72, "clear_depth": 1.6, "reflect_amount": 0.24,
		"foam_width": 0.35, "foam_wave_reach": 1.2, "foam_line_width": 0.0, "foam_break": 0.5,
		"foam_max_depth": 1.2, "wave_height": 0.0, "wave_length": 12.0, "wave_speed": 0.8,
		"highlight_color": Color(0.94, 1.0, 1.0), "highlight_mid_color": Color(0.58, 0.95, 0.98),
		"highlight_scale": 0.30, "highlight_amount": 0.5, "streak_stretch": 3.2, "highlight_dashes": 0.5,
		"highlight_fade_distance": 180.0, "flow_speed": 1.1, "flow_along_uv": true,
		"ripple_strength": 0.25, "glint_amount": 0.35, "glint_size": 0.035,
	}
	if kind == "creek":       # turquoise travertine water, faster streaks, foam on the cascades
		p.merge({"shallow_color": Color(0.62, 1.0, 0.90), "mid_color": Color(0.30, 0.92, 0.86),
				"deep_color": Color(0.12, 0.74, 0.84), "shallow_depth": 0.35, "deep_depth": 1.6,
				"flow_speed": 1.4, "foam_width": 0.5, "foam_max_depth": 0.9, "streak_stretch": 2.4,
				"highlight_scale": 0.45, "highlight_fade_distance": 120.0}, true)
	for k in p:
		m.set_shader_parameter(k, p[k])
	return m


func _fall_material(meta: Dictionary) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(FALL_SHADER)
	var wf: Dictionary = meta["waterfall"]
	m.set_shader_parameter("fall_width", float(wf["width_m"]))
	m.set_shader_parameter("fall_height", float(wf["height_m"]) + 0.6)
	return m


func _mesh(verts: PackedVector3Array, uvs: PackedVector2Array, norms: PackedVector3Array, idx: PackedInt32Array) -> ArrayMesh:
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


# A water strip along a centreline: rows at the given points (x, z, y, half-width), columns across.
# UV.x = metres across, UV.y = metres downstream. Rows must be ordered downstream. A row whose height jumps by
# more than `split_m` from the previous one starts a new strip (the waterfall is its own mesh).
func _strip(rows: Array, cols: int, split_m: float, verts: PackedVector3Array, uvs: PackedVector2Array,
		norms: PackedVector3Array, idx: PackedInt32Array) -> void:
	var s := 0.0
	var n_rows := rows.size()
	for k in n_rows:
		var r: Array = rows[k]
		var p := Vector2(r[0], r[1])
		var q0: Array = rows[maxi(k - 1, 0)]
		var q1: Array = rows[mini(k + 1, n_rows - 1)]
		var t := (Vector2(q1[0], q1[1]) - Vector2(q0[0], q0[1])).normalized()
		var n := Vector2(-t.y, t.x)
		if k > 0:
			s += p.distance_to(Vector2(rows[k - 1][0], rows[k - 1][1]))
		var half := float(r[3])
		var base := verts.size()
		for c in cols + 1:
			var l := lerpf(-half, half, float(c) / cols)
			var w := p + n * l
			verts.append(Vector3(w.x, float(r[2]), w.y))
			uvs.append(Vector2(l, s))
			norms.append(Vector3.UP)
		if k > 0 and absf(float(r[2]) - float(rows[k - 1][2])) <= split_m:
			for c in cols:
				var a := base - (cols + 1) + c
				var b := base + c
				idx.append_array([a, b, a + 1, a + 1, b, b + 1])     # clockwise seen from above = front face up


func _river_mesh(meta: Dictionary) -> ArrayMesh:
	var cl: Array = meta["river"]["centreline_xz_every_8m"]
	var hws: Array = meta["river"]["half_width_every_8m"]
	var y := float(meta["heights"]["water_level_m"]) - BASE_Y
	var rows := []
	var cols := 8
	for k in cl.size():
		rows.append([cl[k][0], cl[k][1], y, float(hws[k]) + 12.0])
		cols = maxi(cols, int(ceil((2.0 * (float(hws[k]) + 12.0)) / 8.0)))
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var norms := PackedVector3Array()
	var idx := PackedInt32Array()
	_strip(rows, cols, 1000.0, verts, uvs, norms, idx)
	return _mesh(verts, uvs, norms, idx)


# The Glimmerfall creek: rows every 2 m from the spring down to the river, each at its own water level; the pools
# are wide rows at one level; the strip breaks at the waterfall.
func _creek_mesh(meta: Dictionary) -> ArrayMesh:
	var pts: Array = meta["creek"]["points_every_2m"]
	var rows := []
	for k in range(pts.size() - 1, -1, -1):          # spring -> river = downstream
		var p: Array = pts[k]
		rows.append([p[0], p[1], float(p[2]) - BASE_Y, float(p[3]) + 1.5])
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var norms := PackedVector3Array()
	var idx := PackedInt32Array()
	_strip(rows, 6, 3.0, verts, uvs, norms, idx)
	return _mesh(verts, uvs, norms, idx)


# The waterfall sheet: leaves the lip a little in front of the cliff and curves out as it falls into the pool.
# UV.x = metres across (0 .. width), UV.y = metres down from the lip.
func _fall_mesh(meta: Dictionary) -> ArrayMesh:
	var wf: Dictionary = meta["waterfall"]
	var lip := Vector2(wf["lip_xz"][0], wf["lip_xz"][1])
	var down_dir := Vector2(wf["downstream_dir_xz"][0], wf["downstream_dir_xz"][1]).normalized()
	var across := Vector2(-down_dir.y, down_dir.x)
	var top := float(wf["top_m"]) - BASE_Y
	var bottom := float(wf["bottom_m"]) - BASE_Y - 0.6
	var width := float(wf["width_m"])
	var cols := 12
	var rows := 24
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var norms := PackedVector3Array()
	var idx := PackedInt32Array()
	for r in rows + 1:
		var f := float(r) / rows
		var y := lerpf(top, bottom, f)
		var out := 0.6 + 2.8 * f * f
		for c in cols + 1:
			var a := lerpf(-width * 0.5, width * 0.5, float(c) / cols) * (1.0 + 0.12 * f)
			var w := lip + down_dir * out + across * a
			verts.append(Vector3(w.x, y, w.y))
			uvs.append(Vector2(float(c) / cols * width, (top - y)))
			norms.append(Vector3(down_dir.x, 0.0, down_dir.y))
	for r in rows:
		for c in cols:
			var a := r * (cols + 1) + c
			var b := a + cols + 1
			idx.append_array([a, a + 1, b, a + 1, b + 1, b])
	return _mesh(verts, uvs, norms, idx)


# The layer palette stored in the Terrain3D material (get_shader_param() only answers once a live terrain
# has built the material, so read the stored parameters).
static func _palette_of(mat: Resource) -> Variant:
	var sp: Variant = mat.get("_shader_parameters")
	if sp is Dictionary:
		return (sp as Dictionary).get(&"strata_palette", null)
	return null


func _v(a: Array) -> Vector3:
	return Vector3(float(a[0]), float(a[1]), float(a[2]))


func _add_marker(parent: Node, owner_node: Node, name: String, pos: Vector3, yaw_deg: float, metas: Dictionary) -> Marker3D:
	var mk := Marker3D.new()
	mk.name = name
	mk.position = pos
	mk.rotation_degrees.y = yaw_deg
	for k in metas:
		mk.set_meta(k, metas[k])
	parent.add_child(mk)
	mk.owner = owner_node
	return mk


func _group(parent: Node, owner_node: Node, name: String) -> Node3D:
	var g := Node3D.new()
	g.name = name
	parent.add_child(g)
	g.owner = owner_node
	return g


func _run() -> void:
	if not ClassDB.class_exists("Terrain3D"):
		_fail("Terrain3D extension not loaded (run --import once first)")
		return
	var t0 := Time.get_ticks_msec()
	var h_path := ProjectSettings.globalize_path(SRC + "region_height_4096.r16")
	var c_path := ProjectSettings.globalize_path(SRC + "region_colour_4096.png")
	var m_path := SRC + "region_meta.json"
	if not FileAccess.file_exists(h_path) or not FileAccess.file_exists(c_path) or not FileAccess.file_exists(m_path):
		_fail("source files missing in " + SRC)
		return
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(m_path))
	var himg: Image = Terrain3DUtil.load_image(h_path, ResourceLoader.CACHE_MODE_IGNORE, R16_RANGE, Vector2i(SIZE, SIZE))
	var cimg: Image = Terrain3DUtil.load_image(c_path, ResourceLoader.CACHE_MODE_IGNORE)
	if himg == null or himg.is_empty() or cimg == null or cimg.is_empty():
		_fail("could not load images")
		return
	print("height image ", himg.get_size(), " min/max ", Terrain3DUtil.get_min_max(himg))
	var palette := _make_palette()
	if palette == null:
		_fail("could not load strata_palette_1024.png")
		return

	# ---- Terrain3D ----
	var root := Node3D.new()
	root.name = "HollowmawRegion"
	root.set_meta("region_id", "hollowmaw")
	root.set_meta("about", "The Hollowmaw (alien Grand Canyon): 4096 m x 4096 m; world origin = river surface at the region centre; rim lookout y = %.2f" % (float(meta["heights"]["arrival_pad_m"]) - BASE_Y))
	get_root().add_child(root)
	var cam := Camera3D.new()          # keeps Terrain3D quiet in headless runs (not saved)
	get_root().add_child(cam)
	var terrain = ClassDB.instantiate("Terrain3D")
	terrain.name = "Terrain3D"
	var mat := _make_material(palette)
	terrain.set("material", mat)
	root.add_child(terrain)
	terrain.owner = root
	terrain.set_camera(cam)
	await process_frame
	terrain.change_region_size(1024)
	terrain.vertex_spacing = 1.0
	terrain.mesh_lods = 7
	terrain.mesh_size = 48
	mat.set("show_checkered", false)
	var cp := canyon_params()
	for k in cp:
		mat.call("set_shader_param", k, cp[k])
	mat.call("set_shader_param", "strata_palette", palette)
	var images: Array[Image] = [himg, null, cimg]
	terrain.data.import_images(images, IMPORT_POS, -BASE_Y, 1.0)
	terrain.data.calc_height_range(true)
	print("regions: ", terrain.data.get_region_count(), "  height range: ", terrain.data.get_height_range(),
		"  import took ", Time.get_ticks_msec() - t0, " ms")

	# ---- save data, material, assets ----
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DATA_DIR))
	terrain.data.save_directory(DATA_DIR)
	terrain.data_directory = DATA_DIR
	terrain.set("assets", _make_assets())
	await process_frame
	mat.set("show_checkered", false)
	var err := ResourceSaver.save(mat, MAT_PATH)
	if err != OK:
		_fail("saving material failed")
		return
	mat.take_over_path(MAT_PATH)
	print("assets: ", terrain.get("assets").resource_path, " textures ", terrain.get("assets").get_texture_count(),
		"  checkered ", mat.get("show_checkered"), "  palette ", _palette_of(mat))

	# ---- water ----
	var water := _group(root, root, "Water")
	var meshes := [["RiverWater", _river_mesh(meta), _water_material("river"), RIVER_MESH_PATH, RIVER_MAT_PATH],
		["GlimmerfallCreek", _creek_mesh(meta), _water_material("creek"), CREEK_MESH_PATH, CREEK_MAT_PATH],
		["Glimmerfall", _fall_mesh(meta), _fall_material(meta), FALL_MESH_PATH, FALL_MAT_PATH]]
	for spec in meshes:
		ResourceSaver.save(spec[1], spec[3])
		ResourceSaver.save(spec[2], spec[4])
		spec[1].take_over_path(spec[3])
		spec[2].take_over_path(spec[4])
		var mi := MeshInstance3D.new()
		mi.name = spec[0]
		mi.mesh = spec[1]
		mi.material_override = spec[2]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		water.add_child(mi)
		mi.owner = root
	print("water: river verts ", meshes[0][1].surface_get_array_len(0), ", creek verts ", meshes[1][1].surface_get_array_len(0),
		", fall verts ", meshes[2][1].surface_get_array_len(0))

	# ---- markers ----
	var mk_root := _group(root, root, "Markers")
	var names := {"arrival_point": "ArrivalPoint", "travel_pad": "TravelPad", "river_centre": "RiverCentre",
		"river_beach": "RiverBeach", "trailhead": "Trailhead", "waterfall_top": "WaterfallTop",
		"waterfall_bottom": "WaterfallBottom", "plunge_pool": "PlungePool", "creek_spring": "CreekSpring",
		"north_rim_point": "NorthRimPoint"}
	for key in names:
		var m: Dictionary = meta["markers"][key]
		var yaw := float(m.get("yaw_deg", 0.0))
		var notes := {"note": m.get("note", "")}
		if key == "arrival_point":
			notes = {"note": "spawn here: position = pad surface, rotation.y faces across the canyon toward the Glimmerfall"}
		_add_marker(mk_root, root, names[key], _v(m["world"]), yaw, notes)
	var vp_root := _group(mk_root, root, "Viewpoints")
	for v in meta["viewpoints"]:
		_add_marker(vp_root, root, String(v["name"]).to_pascal_case(), _v(v["eye_world"]), float(v["yaw_deg"]),
			{"note": v["note"], "look_at_xz": v["look_at"]})
	var arch_root := _group(mk_root, root, "Arches")
	for a in meta["arches"]:
		_add_marker(arch_root, root, String(a["name"]).to_pascal_case(), _v(a["world_base"]), float(a["yaw_deg"]),
			{"span_m": a["span_m"], "opening_height_m": a["opening_height_m"], "thickness_m": a["thickness_m"],
			"depth_m": a["depth_m"], "note": a["note"]})
	var sh_root := _group(mk_root, root, "FloatingShards")
	for s in meta["floating_shards"]:
		var mk := _add_marker(sh_root, root, String(s["name"]).to_pascal_case(), _v(s["world"]), float(s["yaw_deg"]),
			{"length_m": s["length_m"], "width_m": s["width_m"], "height_m": s["height_m"], "tilt_deg": s["tilt_deg"],
			"bob_m": s["bob_m"], "bob_period_s": s["bob_period_s"], "clearance_m": s["clearance_m"], "note": s["note"]})
		mk.rotation_degrees.z = float(s["tilt_deg"])
	var bt_root := _group(mk_root, root, "Buttes")
	for b in meta["buttes"]:
		_add_marker(bt_root, root, String(b["name"]).to_pascal_case(), _v(b["world_top"]), 0.0, {"note": b["note"]})
	# the switchback trail as a path (tread centre, 5 cm above the ground)
	var path := Path3D.new()
	path.name = "SpiralStairTrail"
	var curve := Curve3D.new()
	for p in meta["trail"]["points_xzy"]:
		curve.add_point(Vector3(float(p[0]), float(p[2]) - BASE_Y + 0.05, float(p[1])))
	path.curve = curve
	path.set_meta("length_m", meta["trail"]["length_m"])
	path.set_meta("note", "switchback trail from the rim pad to Ripple Beach; tread 3.2 m wide, carved into the terrain")
	mk_root.add_child(path)
	path.owner = root

	var ps := PackedScene.new()
	err = ps.pack(root)
	if err != OK:
		_fail("pack failed %d" % err)
		return
	err = ResourceSaver.save(ps, SCENE_PATH)
	if err != OK:
		_fail("save scene failed %d" % err)
		return
	print("saved ", SCENE_PATH, " and ", DATA_DIR)
	_check(terrain, "in-memory")
	root.queue_free()
	await process_frame
	await process_frame

	# ---- reload the saved scene and check again ----
	var loaded: PackedScene = ResourceLoader.load(SCENE_PATH, "", ResourceLoader.CACHE_MODE_IGNORE)
	var inst = loaded.instantiate()
	get_root().add_child(inst)
	var t2 = inst.get_node("Terrain3D")
	t2.set_camera(cam)
	await process_frame
	await process_frame
	print("reloaded scene: regions ", t2.data.get_region_count(), " data_directory ", t2.data_directory,
		" shader override ", t2.material.get("shader_override_enabled"), " assets file ", t2.assets.resource_path,
		" checkered ", t2.material.get("show_checkered"), " palette ", _palette_of(t2.material))
	if t2.assets.resource_path == "" or t2.material.get("show_checkered") or not t2.material.get("shader_override_enabled") \
			or _palette_of(t2.material) == null:
		ok_all = false
		print("  FAIL: the reloaded terrain would not show the canyon shader")
	_check(t2, "reloaded")
	var arrival: Marker3D = inst.get_node("Markers/ArrivalPoint")
	var ah: float = t2.data.get_height(arrival.position)
	var good := absf(ah - arrival.position.y) < 0.06
	ok_all = ok_all and good
	print("  [reloaded] ArrivalPoint marker y %.3f  terrain %.3f  %s" % [arrival.position.y, ah, "PASS" if good else "FAIL"])
	inst.queue_free()
	await process_frame
	if not _make_world_scene():
		ok_all = false
	print("IMPORT ", "OK" if ok_all else "CHECK FAILED", " total ", Time.get_ticks_msec() - t0, " ms")
	quit(0 if ok_all else 2)


# A ready-to-play wrapper: sky + low sun + shader globals + day/night mood + the region.
# Haze tuned for depth: it starts at 380 m so the near walls stay crisp while the far wall and the canyon floor
# fall back in soft lilac-blue layers, and ends at 4.3 km (no height fog: it filled the canyon like milk).
func _make_world_scene() -> bool:
	var env: Environment = (load("res://look/anima_world/anime_world_environment.tres") as Environment).duplicate()
	env.fog_depth_begin = 380.0
	env.fog_depth_end = 4300.0
	env.fog_density = 0.36
	env.fog_depth_curve = 1.3
	env.fog_light_color = Color(0.74, 0.80, 1.0)
	ResourceSaver.save(env, ENV_PATH)
	env.take_over_path(ENV_PATH)
	var root := Node3D.new()
	root.name = "HollowmawWorld"
	root.set_meta("region_id", "hollowmaw")
	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	we.environment = env
	root.add_child(we)
	we.owner = root
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-22.0, -68.0, 0.0)   # late-afternoon sun from the west-south-west, 22 deg up: long canyon shadows
	sun.light_color = Color(1.0, 0.93, 0.84)
	sun.light_energy = 1.3
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 2400.0
	root.add_child(sun)
	sun.owner = root
	var glob := Node.new()
	glob.name = "ShaderGlobals"
	glob.set_script(load("res://look/anima_toon/shader_globals_driver.gd"))
	root.add_child(glob)
	glob.owner = root
	var mood := Node.new()
	mood.name = "WorldMood"
	mood.set_script(load("res://look/anima_world/world_mood.gd"))
	root.add_child(mood)
	mood.owner = root
	mood.set("sun", sun)
	mood.set("drive_sun", true)       # the sun fades at night, so the glowing layers and veins carry the canyon
	mood.set("day_fog", Color(0.74, 0.80, 1.0))
	mood.set("day_sun_color", Color(1.0, 0.93, 0.84))
	mood.set("day_sun_energy", 1.3)
	var region: Node3D = (load(SCENE_PATH) as PackedScene).instantiate()
	root.add_child(region)
	region.owner = root
	var ps := PackedScene.new()
	var err := ps.pack(root)
	if err == OK:
		err = ResourceSaver.save(ps, WORLD_SCENE_PATH)
	root.free()
	print("saved ", WORLD_SCENE_PATH, " ", "OK" if err == OK else "FAILED %d" % err)
	return err == OK


func _check(terrain, label: String) -> void:
	var vp := SRC + "verify_points.json"
	if not FileAccess.file_exists(vp):
		print("(no verify_points.json, skipping height check)")
		return
	var js = JSON.parse_string(FileAccess.get_file_as_string(vp))
	var tol: float = js.get("tolerance_m", 0.06)
	for p in js["points"]:
		var w := Vector3(p["world"][0], 0.0, p["world"][2])
		var got: float = terrain.data.get_height(w)
		var exp_y: float = p["expected_y"]
		var good: bool = absf(got - exp_y) <= tol
		if not good:
			ok_all = false
		print("  [%s] %-22s world(%7.1f, %7.1f)  height %8.3f  expected %8.3f  %s" % [label, p["name"], w.x, w.z, got, exp_y, "PASS" if good else "FAIL"])
