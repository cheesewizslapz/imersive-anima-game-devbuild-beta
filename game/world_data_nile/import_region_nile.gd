# Nile region importer for Terrain3D 1.0.x (Godot 4.7), based on the hub region's import_region.gd.
#
# What it does (headless, no editor needed):
#   1. loads the 16-bit Nile region heightmap (raw R16, 4096 x 4096, 1 m per pixel) and the colour map
#   2. creates a Terrain3D node (region size 1024, vertex spacing 1 m) with the anima toon terrain shader
#      (look/anima_world/terrain3d_toon.gdshader, desert settings) and imports both images
#   3. builds the water: a river strip mesh along the centreline (UVs in metres along the flow, for the
#      toon river water) and a still-water mesh for the harbour and the canal
#   4. adds Marker3D points (settlement centre, plateau, arrival point, harbour, viewpoints) from region_meta.json
#   5. saves the Terrain3D data folder, the material, the water meshes and the scene res://world_data_nile/region_nile.tscn
#   6. reloads the saved scene and checks heights at known points (verify_points.json)
#
# Run:
#   godot --headless --path <project> --import          (first time only, registers the add-on)
#   godot --headless --path <project> --script res://world_data_nile/import_region_nile.gd
#
# Expects (copy from region_nile/out/maps/):
#   res://world_data_nile/source/region_height_4096.r16   (metres = value * 0.01)
#   res://world_data_nile/source/region_colour_4096.png
#   res://world_data_nile/source/region_water_mask_4096.png
#   res://world_data_nile/source/region_meta.json
#   res://world_data_nile/source/verify_points.json       (optional, for the height check)
# and the look kit at res://look/anima_world/ (the Terrain3D shader override includes it by full path).
#
# World placement: the settlement centre (main plaza on the first city terrace, 112.00 m) is world (0, 0, 0).
#   region pixel (i, j)  ->  world (i - 2048,  metres - 112,  j - 2048)
# The centre already sits on Terrain3D's 1024 m region grid, so no row shift is needed (unlike the hub).
extends SceneTree

const DIR := "res://world_data_nile/"
const SRC := DIR + "source/"
const DATA_DIR := DIR + "region_data"
const SCENE_PATH := DIR + "region_nile.tscn"
const MAT_PATH := DIR + "terrain_material_nile.tres"
const ASSETS_PATH := DIR + "terrain_assets_nile.tres"
const PLACEHOLDER_TEX_PATH := DIR + "toon_placeholder_tex.res"
const RIVER_MESH_PATH := DIR + "water_river_mesh.res"
const STILL_MESH_PATH := DIR + "water_still_mesh.res"
const RIVER_MAT_PATH := DIR + "water_nile_river.tres"
const STILL_MAT_PATH := DIR + "water_nile_still.tres"
const WORLD_SCENE_PATH := DIR + "nile_world.tscn"
const ENV_PATH := DIR + "nile_environment.tres"
const TOON_SHADER := "res://look/anima_world/terrain3d_toon.gdshader"
const WATER_SHADER := "res://look/anima_world/toon_water.gdshader"
const SIZE := 4096
const R16_RANGE := Vector2(0.0, 655.35)     # 16-bit value 0..65535 -> 0..655.35 m
const BASE_Y := 112.0                        # settlement terrace height above planet sea level (m)
const IMPORT_POS := Vector3(-2048.0, 0.0, -2048.0)

var ok_all := true


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _fail(msg: String) -> void:
	push_error(msg)
	print("IMPORT FAILED: ", msg)
	quit(1)


# Desert settings for the toon terrain paint. The paint multiplies Terrain3D's colour map, so its own colours
# are near-white tones: the painted region colour map gives the hue, the paint adds blotches, the wet line at
# the water, rock plates with ledge lines on steep ground and the 2-band toon light.
static func desert_params() -> Dictionary:
	return {
		"toon_bands": 2, "toon_band_offset": -0.14, "toon_band_edge": 0.02, "toon_shadow_floor": 0.6,
		"toon_shadow_tint": Color(0.70, 0.62, 0.95),          # warm-violet desert shadows
		"water_level": 104.0 - BASE_Y, "sand_height": 0.6, "wet_sand_height": 0.15,
		"rock_slope": 0.42, "high_height": 999.0, "snow_height": 999.0, "edge_wobble": 0.6,
		"sand_color": Color(1.0, 0.97, 0.95), "wet_sand_color": Color(0.88, 0.84, 0.86),
		"underwater_color": Color(0.82, 0.96, 0.95),
		"grass_color": Color(0.96, 0.96, 0.96), "grass_dark_color": Color(0.87, 0.85, 0.90),
		"grass_light_color": Color(1.0, 1.0, 1.0),
		"rock_color": Color(0.93, 0.90, 0.94), "rock_dark_color": Color(0.78, 0.72, 0.84),
		"rock_light_color": Color(1.0, 0.98, 0.98), "cliff_rim": 0.04,
		"patch_scale": 0.035, "patch_dark": 0.36, "patch_light": 0.66,
		"moss_a_amount": 0.0, "moss_b_amount": 0.0,
		"rock_plate_scale": 0.12, "strata_spacing": 3.2,
		"biome_map_mode": 0, "spherical_world": false, "color_map_strength": 1.0,
	}


func _make_material() -> Resource:
	var mat: Resource = ClassDB.instantiate("Terrain3DMaterial")
	mat.set("shader_override_enabled", true)
	mat.set("shader_override", load(TOON_SHADER))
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


func _water_material(river: bool) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(WATER_SHADER)
	var p := {
		"toon_shadow_floor": 0.62, "toon_shadow_tint": Color(0.70, 0.66, 0.98),
		"shallow_color": Color(0.46, 0.97, 0.90), "mid_color": Color(0.16, 0.84, 0.88),
		"deep_color": Color(0.08, 0.60, 0.80), "shallow_depth": 0.6, "deep_depth": 3.2, "band_wobble": 0.45,
		"shallow_alpha": 0.72, "clear_depth": 1.8, "reflect_amount": 0.28,
		"foam_width": 0.35, "foam_wave_reach": 1.2, "foam_line_width": 0.0, "foam_break": 0.5,
		"foam_max_depth": 1.2, "wave_height": 0.0, "wave_length": 12.0, "wave_speed": 0.8,
		"highlight_color": Color(0.94, 1.0, 1.0), "highlight_mid_color": Color(0.58, 0.95, 0.98),
		"highlight_scale": 0.30, "highlight_amount": 0.45, "streak_stretch": 3.0, "highlight_dashes": 0.5,
		"highlight_fade_distance": 160.0, "flow_speed": 0.7, "flow_along_uv": true,
		"ripple_strength": 0.25, "glint_amount": 0.3, "glint_size": 0.035,
	}
	if not river:
		p.merge({"flow_along_uv": false, "flow_direction": Vector2(0.3, -1.0), "flow_speed": 0.05,
				"streak_stretch": 0.8, "highlight_amount": 0.35, "foam_line_width": 0.12,
				"foam_wave_reach": 1.6, "foam_wave_speed": 0.25}, true)
	for k in p:
		m.set_shader_parameter(k, p[k])
	return m


# River strip along the centreline: rows every 8 m, columns spread across the channel (+ 12 m over each bank,
# hidden where the ground is above the water). UV.x = metres across, UV.y = metres downstream (north).
func _river_mesh(meta: Dictionary) -> ArrayMesh:
	var cl: Array = meta["river"]["centreline_xz_every_8m"]
	var hws: Array = meta["river"]["half_width_every_8m"]
	var y := float(meta["heights"]["water_level_m"]) - BASE_Y
	var cols := 0
	for hw in hws:
		cols = maxi(cols, int(ceil((2.0 * (float(hw) + 12.0)) / 8.0)))
	cols = maxi(cols, 8)
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var norms := PackedVector3Array()
	var idx := PackedInt32Array()
	var s := 0.0
	var rows := cl.size()
	for k in rows:
		var p := Vector2(cl[k][0], cl[k][1])
		var q0 := Vector2(cl[maxi(k - 1, 0)][0], cl[maxi(k - 1, 0)][1])
		var q1 := Vector2(cl[mini(k + 1, rows - 1)][0], cl[mini(k + 1, rows - 1)][1])
		var t := (q1 - q0).normalized()
		var n := Vector2(-t.y, t.x)          # +lateral = east bank when flowing north
		if k > 0:
			s += p.distance_to(Vector2(cl[k - 1][0], cl[k - 1][1]))
		var half := float(hws[k]) + 12.0
		for c in cols + 1:
			var l := lerpf(-half, half, float(c) / cols)
			var w := p + n * l
			verts.append(Vector3(w.x, y, w.y))
			uvs.append(Vector2(l, s))
			norms.append(Vector3.UP)
	for k in rows - 1:
		for c in cols:
			var a := k * (cols + 1) + c
			var b := a + cols + 1
			idx.append_array([a, b, a + 1, a + 1, b, b + 1])     # clockwise seen from above = front face up
	return _mesh(verts, uvs, norms, idx)


# Still water (harbour basin and canal) from the water mask, 4 m cells, minus the cells the river strip covers.
func _still_mesh(meta: Dictionary) -> ArrayMesh:
	var img := Image.load_from_file(ProjectSettings.globalize_path(SRC + "region_water_mask_4096.png"))
	if img.get_format() != Image.FORMAT_L8:
		img.convert(Image.FORMAT_L8)
	var px := img.get_data()
	var cl: Array = meta["river"]["centreline_xz_every_8m"]
	var hws: Array = meta["river"]["half_width_every_8m"]
	var y := float(meta["heights"]["water_level_m"]) - BASE_Y - 0.01
	var cell := 4
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var norms := PackedVector3Array()
	var idx := PackedInt32Array()
	for j in range(0, SIZE, cell):
		var row0 := (j + 1) * SIZE
		var row1 := (j + 3) * SIZE
		for i in range(0, SIZE, cell):
			var v0 := px[row0 + i + 1]
			var v1 := px[row0 + i + 3]
			var v2 := px[row1 + i + 1]
			var v3 := px[row1 + i + 3]
			if not (v0 == 2 or v0 == 3 or v1 == 2 or v1 == 3 or v2 == 2 or v2 == 3 or v3 == 2 or v3 == 3):
				continue
			var x0 := float(i) - 2048.0 - 1.0
			var z0 := float(j) - 2048.0 - 1.0
			var cx := x0 + cell * 0.5
			var cz := z0 + cell * 0.5
			# skip cells inside the river strip
			var inside := false
			var best := 1e9
			var bk := 0
			for k in range(0, cl.size(), 2):
				var d := Vector2(cl[k][0] - cx, cl[k][1] - cz).length_squared()
				if d < best:
					best = d
					bk = k
			if sqrt(best) < float(hws[bk]) + 10.0:
				inside = true
			if inside:
				continue
			var e := float(cell)             # cells share exact edges (no overlap: the water is see-through)
			var base := verts.size()
			for c: Vector2 in [Vector2(0, 0), Vector2(e, 0), Vector2(0, e), Vector2(e, e)]:
				var w := Vector2(x0, z0) + c
				verts.append(Vector3(w.x, y, w.y))
				uvs.append(w)
				norms.append(Vector3.UP)
			idx.append_array([base, base + 1, base + 2, base + 1, base + 3, base + 2])
	print("still water quads: ", idx.size() / 6)
	return _mesh(verts, uvs, norms, idx)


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


func _v(a: Array) -> Vector3:
	return Vector3(float(a[0]), float(a[1]), float(a[2]))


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

	# ---- Terrain3D ----
	var root := Node3D.new()
	root.name = "NileRegion"
	root.set_meta("region_id", "nile")
	root.set_meta("about", "Alien Nile at Sefarrun: 4096 m x 4096 m; world origin = settlement centre; water y = -8")
	get_root().add_child(root)
	var cam := Camera3D.new()          # keeps Terrain3D quiet in headless runs (not saved)
	get_root().add_child(cam)
	var terrain = ClassDB.instantiate("Terrain3D")
	terrain.name = "Terrain3D"
	var mat := _make_material()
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
	var dp := desert_params()
	for k in dp:
		mat.call("set_shader_param", k, dp[k])
	var images: Array[Image] = [himg, null, cimg]
	terrain.data.import_images(images, IMPORT_POS, -BASE_Y, 1.0)
	terrain.data.calc_height_range(true)
	print("regions: ", terrain.data.get_region_count(), "  height range: ", terrain.data.get_height_range(),
		"  import took ", Time.get_ticks_msec() - t0, " ms")

	# ---- save data, material, assets ----
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DATA_DIR))
	terrain.data.save_directory(DATA_DIR)
	terrain.data_directory = DATA_DIR
	# assets last (Terrain3D swaps in an empty set while it initialises); a texture turns the checkerboard off
	terrain.set("assets", _make_assets())
	await process_frame
	mat.set("show_checkered", false)
	var err := ResourceSaver.save(mat, MAT_PATH)
	if err != OK:
		_fail("saving material failed")
		return
	mat.take_over_path(MAT_PATH)
	print("assets: ", terrain.get("assets").resource_path, " textures ", terrain.get("assets").get_texture_count(),
		"  checkered ", mat.get("show_checkered"))

	# ---- water ----
	var water := Node3D.new()
	water.name = "Water"
	root.add_child(water)
	water.owner = root
	var rmesh := _river_mesh(meta)
	var smesh := _still_mesh(meta)
	var rmat := _water_material(true)
	var smat := _water_material(false)
	ResourceSaver.save(rmesh, RIVER_MESH_PATH)
	ResourceSaver.save(smesh, STILL_MESH_PATH)
	ResourceSaver.save(rmat, RIVER_MAT_PATH)
	ResourceSaver.save(smat, STILL_MAT_PATH)
	rmesh.take_over_path(RIVER_MESH_PATH)
	smesh.take_over_path(STILL_MESH_PATH)
	rmat.take_over_path(RIVER_MAT_PATH)
	smat.take_over_path(STILL_MAT_PATH)
	for spec in [["RiverWater", rmesh, rmat], ["HarbourCanalWater", smesh, smat]]:
		var mi := MeshInstance3D.new()
		mi.name = spec[0]
		mi.mesh = spec[1]
		mi.material_override = spec[2]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		water.add_child(mi)
		mi.owner = root

	# ---- markers ----
	var mk_root := Node3D.new()
	mk_root.name = "Markers"
	root.add_child(mk_root)
	mk_root.owner = root
	var names := {"settlement_centre": "SettlementCentre", "landmark_plateau": "LandmarkPlateau",
		"arrival_point": "ArrivalPoint", "harbour_centre": "HarbourCentre", "harbour_mole_head": "HarbourMoleHead",
		"quay_front": "QuayFront", "citadel": "Citadel", "river_at_city": "RiverAtCity"}
	for key in names:
		var m: Dictionary = meta["markers"][key]
		var mk := Marker3D.new()
		mk.name = names[key]
		mk.position = _v(m["world"])
		if key == "arrival_point":
			mk.rotation_degrees.y = float(m["yaw_deg"])
			mk.set_meta("note", "spawn here: position = pad surface, rotation.y faces the plateau")
		mk_root.add_child(mk)
		mk.owner = root
	var vp_root := Node3D.new()
	vp_root.name = "Viewpoints"
	mk_root.add_child(vp_root)
	vp_root.owner = root
	for v in meta["viewpoints"]:
		var mk := Marker3D.new()
		mk.name = String(v["name"]).to_pascal_case()
		var eye := _v(v["eye_world"])
		mk.position = eye
		var look := Vector3(float(v["look_at"][0]), eye.y, float(v["look_at"][1]))
		mk.rotation.y = atan2(-(look.x - eye.x), -(look.z - eye.z))
		mk.set_meta("note", v["note"])
		vp_root.add_child(mk)
		mk.owner = root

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
	# (Terrain3D frees the placeholder's editor copy once its texture arrays are built, so the texture count of
	# the cached assets reads 0 here; a fresh load has 1. What matters: assets saved to a file, checkerboard off.)
	print("reloaded scene: regions ", t2.data.get_region_count(), " data_directory ", t2.data_directory,
		" shader override ", t2.material.get("shader_override_enabled"), " assets file ", t2.assets.resource_path,
		" checkered ", t2.material.get("show_checkered"))
	if t2.assets.resource_path == "" or t2.material.get("show_checkered") or not t2.material.get("shader_override_enabled"):
		ok_all = false
		print("  FAIL: the reloaded terrain would not show the toon shader")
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


# A ready-to-play wrapper: sky + light + shader globals + day/night mood + the region.
# The environment is the look kit's anime world environment with the haze pushed out for a 4 km desert view.
func _make_world_scene() -> bool:
	var env: Environment = (load("res://look/anima_world/anime_world_environment.tres") as Environment).duplicate()
	env.fog_depth_begin = 450.0
	env.fog_depth_end = 4200.0
	env.fog_density = 0.32
	ResourceSaver.save(env, ENV_PATH)
	env.take_over_path(ENV_PATH)
	var root := Node3D.new()
	root.name = "NileWorld"
	root.set_meta("region_id", "nile")
	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	we.environment = env
	root.add_child(we)
	we.owner = root
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-38.0, -160.0, 0.0)   # sun from the north-north-west, 38 deg up: dune slip faces and cliffs get the toon shadow band
	sun.light_color = Color(1.0, 0.96, 0.9)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 600.0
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
		print("  [%s] %-24s world(%7.1f, %7.1f)  height %8.3f  expected %8.3f  %s" % [label, p["name"], w.x, w.z, got, exp_y, "PASS" if good else "FAIL"])
