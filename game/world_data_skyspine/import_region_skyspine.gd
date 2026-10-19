# Skyspine region importer for Terrain3D 1.0.x (Godot 4.7), built on the Nile region's import_region_nile.gd.
#
# What it does (headless, no editor needed):
#   1. loads the 16-bit Skyspine heightmap (raw R16, 4096 x 4096, 1 m per pixel, value x 0.04 m) and the RGBA colour
#      map (alpha = glow amount)
#   2. creates a Terrain3D node (region size 1024, vertex spacing 1 m) with the alpine toon terrain shader
#      (world_data_skyspine/terrain3d_toon_alpine.gdshader = the look kit's toon terrain + glow), snow and ice settings
#   3. builds the water: the frozen lake's ice sheet (walkable: it gets a collision shape), the open glacier pool at the
#      ice cliff, the meltwater streams (strips with UVs in metres along the flow), all with the toon water shader
#   4. builds the frozen waterfall (ice columns down the alcove cliff) and the pearl-crystal spires (summit crown and
#      smaller clusters) as meshes with the toon material
#   5. adds Marker3D points (arrival pad, summit, lake, glacier, waterfall, village terraces, viewpoints)
#   6. saves the Terrain3D data folder, materials, meshes and the scene res://world_data_skyspine/region_skyspine.tscn
#   7. reloads the saved scene and checks heights at known points (verify_points.json), then writes skyspine_world.tscn
#
# Run:
#   godot --headless --path <project> --import          (first time only, registers the add-on)
#   godot --headless --path <project> --script res://world_data_skyspine/import_region_skyspine.gd
#
# Expects (copy from region_skyspine/out/maps/):
#   res://world_data_skyspine/source/region_height_4096.r16   (game metres = value * 0.04)
#   res://world_data_skyspine/source/region_colour_4096.png    (RGBA: colour + glow in alpha)
#   res://world_data_skyspine/source/region_water_mask_4096.png
#   res://world_data_skyspine/source/region_meta.json
#   res://world_data_skyspine/source/verify_points.json       (optional, for the height check)
# and the look kit at res://look/ (the terrain shader includes look/anima_world/*.gdshaderinc by full path).
#
# World placement: the frozen lake's ice surface is y = 0; the lake's centre is world (0, 0, 0).
#   region pixel (i, j)  ->  world (i - 2048,  value * 0.04 - 400,  j - 2048)
extends SceneTree

const DIR := "res://world_data_skyspine/"
const SRC := DIR + "source/"
const DATA_DIR := DIR + "region_data"
const SCENE_PATH := DIR + "region_skyspine.tscn"
const MAT_PATH := DIR + "terrain_material_skyspine.tres"
const ASSETS_PATH := DIR + "terrain_assets_skyspine.tres"
const PLACEHOLDER_TEX_PATH := DIR + "toon_placeholder_tex.res"
const ICE_MESH_PATH := DIR + "lake_ice_mesh.res"
const POOL_MESH_PATH := DIR + "glacier_pool_mesh.res"
const STREAM_MESH_PATH := DIR + "streams_mesh.res"
const FALL_MESH_PATH := DIR + "frozen_waterfall_mesh.res"
const SPIRE_MESH_PATH := DIR + "crystal_spires_mesh.res"
const ICE_SHAPE_PATH := DIR + "lake_ice_shape.res"
const ICE_MAT_PATH := DIR + "lake_ice_skyspine.tres"
const POOL_MAT_PATH := DIR + "water_glacier_pool.tres"
const STREAM_MAT_PATH := DIR + "water_meltwater.tres"
const FALL_MAT_PATH := DIR + "frozen_waterfall_ice.tres"
const SPIRE_MAT_PATH := DIR + "pearl_crystal.tres"
const WORLD_SCENE_PATH := DIR + "skyspine_world.tscn"
const ENV_PATH := DIR + "skyspine_environment.tres"
const SKY_PATH := DIR + "skyspine_sky.tres"
const TOON_SHADER := DIR + "terrain3d_toon_alpine.gdshader"
const WATER_SHADER := "res://look/anima_world/toon_water.gdshader"
const TOON_OBJ_SHADER := "res://look/anima_toon/toon.gdshader"
const SIZE := 4096
const R16_RANGE := Vector2(0.0, 2621.4)     # 16-bit value 0..65535 -> 0..2621.4 m (4 cm steps)
const BASE_Y := 400.0                        # frozen lake surface in game metres above the datum
const IMPORT_POS := Vector3(-2048.0, 0.0, -2048.0)
const MESH_SIZE := 84                        # Terrain3D clipmap size: keeps 16 m vertices out to ~2.7 km (the summit seen from the pad)

var ok_all := true


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _fail(msg: String) -> void:
	push_error(msg)
	print("IMPORT FAILED: ", msg)
	quit(1)


# Snow and ice settings for the toon terrain paint. The paint multiplies Terrain3D's colour map, so its own colours are
# near-white: the painted region colour map gives the hue (violet rock, white-teal-pink snow, pale cyan ice, mint
# meadows); the paint adds big rock plates and ledge lines on the faces, smooth snow on high gentle ground, the frost
# rim at the lake and two cool toon light bands (blue-violet shadows, as snow shadows are in anime backgrounds).
static func alpine_params() -> Dictionary:
	return {
		"toon_bands": 2, "toon_band_offset": -0.10, "toon_band_edge": 0.02, "toon_shadow_floor": 0.62,
		"toon_shadow_tint": Color(0.60, 0.66, 1.0),
		"water_level": 0.0, "sand_height": 0.45, "wet_sand_height": 0.12,
		"rock_slope": 0.34, "high_height": 9999.0, "snow_height": 380.0, "snow_max_slope": 0.30, "edge_wobble": 0.8,
		"sand_color": Color(0.98, 0.98, 1.0), "wet_sand_color": Color(0.86, 0.88, 0.95),
		"underwater_color": Color(0.84, 0.94, 1.0),
		"grass_color": Color(0.97, 0.97, 0.98), "grass_dark_color": Color(0.88, 0.88, 0.94),
		"grass_light_color": Color(1.0, 1.0, 1.0),
		"rock_color": Color(0.93, 0.91, 0.97), "rock_dark_color": Color(0.76, 0.72, 0.88),
		"rock_light_color": Color(1.0, 1.0, 1.0), "cliff_rim": 0.04, "snow_color": Color(1.0, 1.0, 1.0),
		"patch_scale": 0.03, "patch_dark": 0.36, "patch_light": 0.66,
		"moss_a_amount": 0.0, "moss_b_amount": 0.0,
		"rock_plate_scale": 0.06, "strata_spacing": 7.0,
		"biome_map_mode": 0, "spherical_world": false, "color_map_strength": 1.0,
		"glow_day": 0.35, "glow_night": 1.8, "glow_tint": Color(0.80, 1.0, 1.0),
	}


func _make_material() -> Resource:
	var mat: Resource = ClassDB.instantiate("Terrain3DMaterial")
	mat.set("shader_override_enabled", true)
	mat.set("shader_override", load(TOON_SHADER))
	mat.set("world_background", 0)       # no flat plane outside the 4 km terrain
	mat.set("show_checkered", false)
	return mat


func _make_assets() -> Resource:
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


# kind: "ice" (frozen lake), "pool" (open glacier water), "stream" (meltwater, flows along UV)
func _water_material(kind: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(WATER_SHADER)
	var p := {
		"toon_shadow_floor": 0.64, "toon_shadow_tint": Color(0.62, 0.68, 1.0),
		"shallow_color": Color(0.55, 0.98, 0.94), "mid_color": Color(0.20, 0.86, 0.90),
		"deep_color": Color(0.10, 0.62, 0.84), "shallow_depth": 0.5, "deep_depth": 3.0, "band_wobble": 0.45,
		"shallow_alpha": 0.72, "clear_depth": 1.6, "reflect_amount": 0.30,
		"reflect_color": Color(0.76, 0.90, 1.0), "foam_width": 0.6, "foam_wave_reach": 2.0, "foam_line_width": 0.14,
		"foam_break": 0.5, "foam_max_depth": 1.4, "wave_height": 0.04, "wave_length": 9.0, "wave_speed": 0.6,
		"highlight_color": Color(0.94, 1.0, 1.0), "highlight_mid_color": Color(0.62, 0.96, 0.98),
		"highlight_scale": 0.30, "highlight_amount": 0.45, "streak_stretch": 0.9, "highlight_dashes": 0.55,
		"highlight_fade_distance": 160.0, "flow_direction": Vector2(0.2, -1.0), "flow_speed": 0.05,
		"ripple_strength": 0.25, "glint_amount": 0.4, "glint_size": 0.04,
	}
	if kind == "ice":
		# a frozen lake: nearly opaque pale ice whose colour deepens over deep water (clear "black ice" bands),
		# a white frost rim along the shore, sparkles, no waves, no drifting streaks
		p.merge({"shallow_color": Color(0.90, 0.99, 1.0), "mid_color": Color(0.70, 0.93, 0.98),
				"deep_color": Color(0.46, 0.80, 0.94), "shallow_depth": 1.2, "deep_depth": 7.0, "band_wobble": 0.6,
				"shallow_alpha": 0.93, "clear_depth": 0.8, "reflect_amount": 0.42, "reflect_color": Color(0.86, 0.94, 1.0),
				"foam_color": Color(1.0, 1.0, 1.0), "foam_width": 1.8, "foam_line_width": 0.0, "foam_max_depth": 2.5,
				"foam_min_slope": 0.05, "wave_height": 0.0, "highlight_amount": 0.0, "flow_speed": 0.0,
				"ripple_strength": 0.0, "glint_amount": 0.9, "glint_size": 0.05}, true)
	elif kind == "stream":
		p.merge({"flow_along_uv": true, "flow_speed": 1.4, "streak_stretch": 3.0, "foam_line_width": 0.0,
				"foam_width": 0.35, "shallow_alpha": 0.66, "wave_height": 0.0, "highlight_amount": 0.55,
				"highlight_scale": 0.5, "foam_max_depth": 0.9}, true)
	for k in p:
		m.set_shader_parameter(k, p[k])
	return m


func _toon_material(albedo: Color, glow: Color, glow_energy: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(TOON_OBJ_SHADER)
	m.set_shader_parameter("albedo", albedo)
	m.set_shader_parameter("emission", glow)
	m.set_shader_parameter("emission_energy", glow_energy)
	m.set_shader_parameter("toon_shadow_tint", Color(0.62, 0.68, 1.0))
	return m


# Flat water cells (4 m) from the water mask for one mask value; cells share exact edges (the water is see-through).
func _flat_mesh(px: PackedByteArray, value: int, y: float) -> ArrayMesh:
	var cell := 4
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count := 0
	for j in range(0, SIZE, cell):
		var row0 := (j + 1) * SIZE
		var row1 := (j + 3) * SIZE
		for i in range(0, SIZE, cell):
			if not (px[row0 + i + 1] == value or px[row0 + i + 3] == value or px[row1 + i + 1] == value or px[row1 + i + 3] == value):
				continue
			var x0 := float(i) - 2048.0
			var z0 := float(j) - 2048.0
			var e := float(cell)
			var c := [Vector3(x0, y, z0), Vector3(x0 + e, y, z0), Vector3(x0, y, z0 + e), Vector3(x0 + e, y, z0 + e)]
			for k in [0, 1, 2, 1, 3, 2]:
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2(c[k].x, c[k].z))
				st.add_vertex(c[k])
			count += 1
	print("flat water value %d: %d cells" % [value, count])
	st.index()
	return st.commit()


# Meltwater streams: strips along the centrelines (rows every 8 m, 5 vertices across), water height per row,
# UV.x = metres across, UV.y = metres downstream. Rows inside the lake are skipped.
func _stream_mesh(meta: Dictionary, px: PackedByteArray) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in meta["streams"]:
		var cl: Array = s["centreline_xz_every_8m"]
		var wy: Array = s["water_y_every_8m"]
		var hw: Array = s["half_width_every_8m"]
		var rows: Array = []
		var dist := 0.0
		for k in cl.size():
			var p := Vector2(cl[k][0], cl[k][1])
			if k > 0:
				dist += p.distance_to(Vector2(cl[k - 1][0], cl[k - 1][1]))
			var ii := clampi(int(round(p.x + 2048.0)), 0, SIZE - 1)
			var jj := clampi(int(round(p.y + 2048.0)), 0, SIZE - 1)
			var v := px[jj * SIZE + ii]
			if v == 1 or v == 2:
				rows.clear()            # still in the lake: start after it
				continue
			if absf(p.x) > 2047.0 or absf(p.y) > 2047.0:
				break
			var q0 := Vector2(cl[maxi(k - 1, 0)][0], cl[maxi(k - 1, 0)][1])
			var q1 := Vector2(cl[mini(k + 1, cl.size() - 1)][0], cl[mini(k + 1, cl.size() - 1)][1])
			var t := (q1 - q0).normalized()
			rows.append([p, Vector2(-t.y, t.x), float(wy[k]), float(hw[k]) + 1.2, dist])
		for r in rows.size() - 1:
			var a: Array = rows[r]
			var b: Array = rows[r + 1]
			for c in 4:
				var quad := []
				for spec in [[a, c], [a, c + 1], [b, c], [b, c + 1]]:
					var row: Array = spec[0]
					var l := lerpf(-row[3], row[3], float(spec[1]) / 4.0)
					var w: Vector2 = row[0] + row[1] * l
					quad.append([Vector3(w.x, row[2], w.y), Vector2(l, row[4])])
				for k in [0, 2, 1, 1, 2, 3]:
					st.set_normal(Vector3.UP)
					st.set_uv(quad[k][1])
					st.add_vertex(quad[k][0])
	st.index()
	return st.commit()


# Tapered six-sided tubes through [x, y, z, radius] points (the frozen waterfall's ice columns).
func _tube_mesh(columns: Array) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides := 6
	for col in columns:
		var pts: Array = col
		if pts.size() < 2:
			continue
		var rings: Array = []
		for k in pts.size():
			var c := Vector3(pts[k][0], pts[k][1], pts[k][2])
			var r: float = pts[k][3]
			var ring := []
			for s in sides:
				var a := TAU * float(s) / sides + 0.3 * k
				ring.append(c + Vector3(cos(a) * r, 0.0, sin(a) * r * 0.75))
			rings.append(ring)
		# a pointed icicle tip below the last ring
		var last := Vector3(pts[-1][0], pts[-1][1], pts[-1][2])
		for k in rings.size() - 1:
			for s in sides:
				var a0: Vector3 = rings[k][s]
				var a1: Vector3 = rings[k][(s + 1) % sides]
				var b0: Vector3 = rings[k + 1][s]
				var b1: Vector3 = rings[k + 1][(s + 1) % sides]
				var n := (a1 - a0).cross(b0 - a0).normalized()
				for v in [a0, b0, a1, a1, b0, b1]:
					st.set_normal(-n)
					st.add_vertex(v)
		var tip := last + Vector3(0, -3.0, 0)
		for s in sides:
			var a0: Vector3 = rings[-1][s]
			var a1: Vector3 = rings[-1][(s + 1) % sides]
			var n := (a1 - a0).cross(tip - a0).normalized()
			for v in [a0, tip, a1]:
				st.set_normal(-n)
				st.add_vertex(v)
	return st.commit()


# Hexagonal crystal prisms with pointed tips, tilted (the pearl-crystal spires).
func _spire_mesh(spires: Array) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in spires:
		var base := Vector3(s["x"], s["base_y"], s["z"])
		var h: float = s["height"]
		var r: float = s["radius"]
		var tilt := deg_to_rad(float(s["tilt_deg"]))
		var tdir := deg_to_rad(float(s["tilt_dir_deg"]))
		var rot := deg_to_rad(float(s["rot_deg"]))
		var axis := Vector3(sin(tilt) * cos(tdir), cos(tilt), sin(tilt) * sin(tdir)).normalized()
		var side := axis.cross(Vector3(0, 0, 1)).normalized()
		if side.length() < 0.5:
			side = Vector3(1, 0, 0)
		var side2 := axis.cross(side).normalized()
		var shoulder := base + axis * h * 0.78
		var tip := base + axis * h
		var low := []
		var high := []
		for k in 6:
			var a := rot + TAU * float(k) / 6.0
			var off := (side * cos(a) + side2 * sin(a)) * r
			low.append(base + off * 1.08 - axis * r * 0.6)
			high.append(shoulder + off * 0.92)
		for k in 6:
			var k2 := (k + 1) % 6
			var quads := [[low[k], high[k], low[k2]], [low[k2], high[k], high[k2]], [high[k], tip, high[k2]]]
			for tri in quads:
				var n: Vector3 = (tri[1] - tri[0]).cross(tri[2] - tri[0]).normalized()
				for v in tri:
					st.set_normal(-n)
					st.add_vertex(v)
	return st.commit()


# Copy the source colour map's alpha (glow amount) into every region's colour map, then rebuild the texture arrays.
func _apply_glow_alpha(terrain, cimg: Image) -> int:
	var n := 0
	for rz in range(-2, 2):
		for rx in range(-2, 2):
			var reg = terrain.data.get_region(Vector2i(rx, rz))
			if reg == null:
				continue
			var cm: Image = reg.get_map(2)
			var src := cimg.get_region(Rect2i(rx * 1024 + 2048, rz * 1024 + 2048, 1024, 1024))
			if src.get_format() != cm.get_format():
				src.convert(cm.get_format())
			cm.blit_rect(src, Rect2i(0, 0, 1024, 1024), Vector2i.ZERO)
			reg.set_map(2, cm)
			reg.set_modified(true)
			n += 1
	terrain.data.update_maps(2, true, true)
	return n


func _v(a: Array) -> Vector3:
	return Vector3(float(a[0]), float(a[1]), float(a[2]))


func _add_mesh(parent: Node, owner_root: Node, name: String, mesh: Mesh, mat: Material, path: String, mat_path: String,
		shadows: bool) -> MeshInstance3D:
	ResourceSaver.save(mesh, path)
	mesh.take_over_path(path)
	ResourceSaver.save(mat, mat_path)
	mat.take_over_path(mat_path)
	var mi := MeshInstance3D.new()
	mi.name = name
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	mi.owner = owner_root
	return mi


func _run() -> void:
	if not ClassDB.class_exists("Terrain3D"):
		_fail("Terrain3D extension not loaded (run --import once first)")
		return
	var t0 := Time.get_ticks_msec()
	var h_path := ProjectSettings.globalize_path(SRC + "region_height_4096.r16")
	var c_path := ProjectSettings.globalize_path(SRC + "region_colour_4096.png")
	var w_path := ProjectSettings.globalize_path(SRC + "region_water_mask_4096.png")
	var m_path := SRC + "region_meta.json"
	if not FileAccess.file_exists(h_path) or not FileAccess.file_exists(c_path) or not FileAccess.file_exists(m_path) \
			or not FileAccess.file_exists(w_path):
		_fail("source files missing in " + SRC)
		return
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(m_path))
	var himg: Image = Terrain3DUtil.load_image(h_path, ResourceLoader.CACHE_MODE_IGNORE, R16_RANGE, Vector2i(SIZE, SIZE))
	var cimg: Image = Terrain3DUtil.load_image(c_path, ResourceLoader.CACHE_MODE_IGNORE)
	if himg == null or himg.is_empty() or cimg == null or cimg.is_empty():
		_fail("could not load images")
		return
	if cimg.get_format() != Image.FORMAT_RGBA8:
		cimg.convert(Image.FORMAT_RGBA8)
	print("height image ", himg.get_size(), " min/max ", Terrain3DUtil.get_min_max(himg), "  colour format ", cimg.get_format())

	# ---- Terrain3D ----
	var root := Node3D.new()
	root.name = "SkyspineRegion"
	root.set_meta("region_id", "skyspine")
	root.set_meta("about", "The Skyspine (alien Everest): 4096 m x 4096 m; world origin = frozen lake centre; lake ice y = 0")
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
	terrain.mesh_size = MESH_SIZE
	mat.set("show_checkered", false)
	var ap := alpine_params()
	for k in ap:
		mat.call("set_shader_param", k, ap[k])
	var images: Array[Image] = [himg, null, cimg]
	terrain.data.import_images(images, IMPORT_POS, -BASE_Y, 1.0)
	terrain.data.calc_height_range(true)
	print("regions: ", terrain.data.get_region_count(), "  height range: ", terrain.data.get_height_range(),
		"  import took ", Time.get_ticks_msec() - t0, " ms")
	# Terrain3D's import resets the colour map's alpha (it treats it as roughness): write the glow amounts back
	print("glow alpha written into ", _apply_glow_alpha(terrain, cimg), " region colour maps")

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

	# ---- water: ice sheet (walkable), glacier pool, meltwater streams ----
	var wimg := Image.load_from_file(w_path)
	if wimg.get_format() != Image.FORMAT_L8:
		wimg.convert(Image.FORMAT_L8)
	var px := wimg.get_data()
	var water := Node3D.new()
	water.name = "Water"
	root.add_child(water)
	water.owner = root
	var ice_mesh := _flat_mesh(px, 1, 0.0)
	var ice := _add_mesh(water, root, "LakeIce", ice_mesh, _water_material("ice"), ICE_MESH_PATH, ICE_MAT_PATH, false)
	_add_mesh(water, root, "GlacierPool", _flat_mesh(px, 2, -0.02), _water_material("pool"), POOL_MESH_PATH, POOL_MAT_PATH, false)
	_add_mesh(water, root, "Meltwater", _stream_mesh(meta, px), _water_material("stream"), STREAM_MESH_PATH, STREAM_MAT_PATH, false)
	# the frozen lake carries the player: a collision sheet from the ice mesh
	var body := StaticBody3D.new()
	body.name = "LakeIceBody"
	body.collision_layer = 1
	ice.add_child(body)
	body.owner = root
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(ice_mesh.get_faces())
	ResourceSaver.save(shape, ICE_SHAPE_PATH)
	shape.take_over_path(ICE_SHAPE_PATH)
	var cs := CollisionShape3D.new()
	cs.name = "IceShape"
	cs.shape = shape
	body.add_child(cs)
	cs.owner = root

	# ---- landmarks: frozen waterfall, pearl-crystal spires ----
	var lm := Node3D.new()
	lm.name = "Landmarks"
	root.add_child(lm)
	lm.owner = root
	var fall := _add_mesh(lm, root, "FrozenWaterfall", _tube_mesh(meta["frozen_waterfall"]["columns"]),
		_toon_material(Color(0.80, 0.97, 1.0), Color(0.45, 0.95, 1.0), 0.45), FALL_MESH_PATH, FALL_MAT_PATH, true)
	fall.set_meta("note", "ice curtain down the alcove cliff under the hanging valley's lip")
	var spires := _add_mesh(lm, root, "CrystalSpires", _spire_mesh(meta["summit_spires"]),
		_toon_material(Color(0.97, 0.94, 1.0), Color(0.72, 0.62, 1.0), 0.6), SPIRE_MESH_PATH, SPIRE_MAT_PATH, true)
	spires.set_meta("note", "pearl-crystal summit crown and smaller crystal clusters (horns, buttress toe, moraine, village crag)")
	spires.visibility_range_end = 0.0

	# ---- markers ----
	var mk_root := Node3D.new()
	mk_root.name = "Markers"
	root.add_child(mk_root)
	mk_root.owner = root
	for key in meta["markers"]:
		var m: Dictionary = meta["markers"][key]
		var mk := Marker3D.new()
		mk.name = String(key).to_pascal_case()
		mk.position = _v(m["world"])
		if key == "arrival_point":
			mk.rotation_degrees.y = float(m["yaw_deg"])
			mk.set_meta("note", "spawn here: position = pad surface, rotation.y faces the Skyspine summit")
		else:
			mk.set_meta("note", m.get("note", ""))
		mk_root.add_child(mk)
		mk.owner = root
	var tr_root := Node3D.new()
	tr_root.name = "Terraces"
	mk_root.add_child(tr_root)
	tr_root.owner = root
	for t in meta["terraces"]:
		var mk := Marker3D.new()
		mk.name = String(t["name"]).to_pascal_case()
		mk.position = _v(t["centre"])
		mk.set_meta("note", "monastery terrace, flat at y %.1f" % float(t["world_y"]))
		tr_root.add_child(mk)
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
		var look := Vector3(float(v["look_at_xz"][0]), eye.y, float(v["look_at_xz"][1]))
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
	print("reloaded scene: regions ", t2.data.get_region_count(), " data_directory ", t2.data_directory,
		" shader override ", t2.material.get("shader_override_enabled"), " assets file ", t2.assets.resource_path,
		" checkered ", t2.material.get("show_checkered"), " mesh_size ", t2.mesh_size)
	if t2.assets.resource_path == "" or t2.material.get("show_checkered") or not t2.material.get("shader_override_enabled"):
		ok_all = false
		print("  FAIL: the reloaded terrain would not show the toon shader")
	_check(t2, "reloaded")
	var arrival: Marker3D = inst.get_node("Markers/ArrivalPoint")
	var ah: float = t2.data.get_height(arrival.position)
	var good := absf(ah - arrival.position.y) < 0.06
	ok_all = ok_all and good
	print("  [reloaded] ArrivalPoint marker y %.3f  terrain %.3f  %s" % [arrival.position.y, ah, "PASS" if good else "FAIL"])
	var pm: Array = meta["markers"]["arrival_point"]["world"]
	# (Terrain3D stores the colour map's alpha as "roughness": get_color() always reports alpha 1, get_roughness() reads it)
	var ring: float = t2.data.get_roughness(Vector3(float(pm[0]) + 14.5, 0.0, float(pm[2])))
	var paving: float = t2.data.get_roughness(Vector3(float(pm[0]), 0.0, float(pm[2])))
	good = ring > 0.9 and paving < 0.1
	ok_all = ok_all and good
	print("  [reloaded] glow in the colour map alpha: pad ring %.2f, paving %.2f  %s" % [ring, paving, "PASS" if good else "FAIL"])
	var ice_shape: CollisionShape3D = inst.get_node("Water/LakeIce/LakeIceBody/IceShape")
	var nfaces: int = (ice_shape.shape as ConcavePolygonShape3D).get_faces().size() / 3
	good = nfaces > 1000
	ok_all = ok_all and good
	print("  [reloaded] lake ice collision triangles %d  %s" % [nfaces, "PASS" if good else "FAIL"])
	inst.queue_free()
	await process_frame
	if not _make_world_scene():
		ok_all = false
	print("IMPORT ", "OK" if ok_all else "CHECK FAILED", " total ", Time.get_ticks_msec() - t0, " ms")
	quit(0 if ok_all else 2)


# A ready-to-play wrapper: altitude sky + sun + shader globals + day/night mood + the region.
func _make_world_scene() -> bool:
	# sky: the look kit's alien sky tuned for altitude: a deeper zenith, a thin bright horizon and a white cloud sea
	# below the horizon (the region's edges fall away into it)
	var sky: Sky = (load("res://look/anima_world/alien_sky.tres") as Sky).duplicate(true)
	var smat: ShaderMaterial = sky.sky_material
	var sp := {
		"day_zenith": Color(0.02, 0.20, 0.70), "day_mid": Color(0.10, 0.45, 0.95), "day_horizon": Color(0.80, 0.91, 1.0),
		"day_below": Color(0.90, 0.93, 1.0), "horizon_reach": 0.16, "zenith_curve": 0.85,
		"night_below": Color(0.17, 0.14, 0.33), "cloud_coverage": 0.48, "cloud_tower": 0.9, "cloud_haze": 0.55,
		"cloud_high_coverage": 0.22, "star_density": 1.3, "star_brightness": 2.6,
	}
	for k in sp:
		smat.set_shader_parameter(k, sp[k])
	ResourceSaver.save(sky, SKY_PATH)
	sky.take_over_path(SKY_PATH)
	var env: Environment = (load("res://look/anima_world/anime_world_environment.tres") as Environment).duplicate()
	env.sky = sky
	env.ambient_light_color = Color(0.70, 0.76, 0.95)
	env.ambient_light_energy = 0.45
	# thin air: the haze starts far out and stays light, so the summit 2.6 km away stays crisp ...
	env.fog_depth_begin = 900.0
	env.fog_depth_end = 7000.0
	env.fog_density = 0.24
	env.fog_light_color = Color(0.90, 0.93, 1.0)
	# ... while the low ground (the gorge, the outer valleys, the region's edges) sinks into the cloud sea
	env.fog_height = -150.0
	env.fog_height_density = 0.03
	ResourceSaver.save(env, ENV_PATH)
	env.take_over_path(ENV_PATH)
	var root := Node3D.new()
	root.name = "SkyspineWorld"
	root.set_meta("region_id", "skyspine")
	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	we.environment = env
	root.add_child(we)
	we.owner = root
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-32.0, 45.0, 0.0)   # sun from the south-east, 32 deg up: lit south-east faces, blue shadow on the south-west ones
	sun.light_color = Color(1.0, 0.97, 0.92)
	sun.light_energy = 1.3
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 1200.0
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
	mood.set("day_ambient", Color(0.70, 0.76, 0.95))
	mood.set("day_ambient_energy", 0.45)
	mood.set("day_fog", Color(0.90, 0.93, 1.0))
	mood.set("night_fog", Color(0.17, 0.14, 0.33))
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
