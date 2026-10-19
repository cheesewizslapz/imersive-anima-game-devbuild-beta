# Hub region importer for Terrain3D 1.0.x (Godot 4.7).
#
# What it does (headless, no editor needed):
#   1. loads the 16-bit hub-region heightmap (raw R16, 4096 x 4096, 1 m per pixel) and the colour map
#   2. creates a Terrain3D node (region size 1024, vertex spacing 1 m) and imports both images
#   3. saves the Terrain3D data folder and a scene  res://world_data/region.tscn
#   4. reloads the saved scene and checks heights at known points (verify_points.json)
#
# Run:
#   godot --headless --path <project> --script res://world_data/import_region.gd
#
# Expects (copy from world_data/out/region_hub/):
#   res://world_data/source/region_height_4096.r16   (metres = value * 0.01)
#   res://world_data/source/region_colour_4096.png
#   res://world_data/source/verify_points.json       (optional, for the height check)
#   res://world_data/source/region_meta.json         (optional, adds Marker3D nodes: lip, pool, trail ends)
#
# World placement used here: the garage origin (interior floor centre) is world (0, 0, 0).
#   region pixel (i, j)  ->  world (i - 2048,  metres - 60,  j - 2048 + 26)
# so the clearing centre is world (0, 0, 26) and the big river's water surface is at y = -38.
# Terrain3D only imports at region-grid positions, so the 26 m offset is applied by shifting the
# image rows (the region's southernmost 26 m strip, open floodplain far from the hub, is dropped;
# the terrain covers world x -2048..2047, z -2048..2047).
extends SceneTree

const SRC := "res://world_data/source/"
const DATA_DIR := "res://world_data/region_data"
const SCENE_PATH := "res://world_data/region.tscn"
const SIZE := 4096
const R16_RANGE := Vector2(0.0, 655.35)     # 16-bit value 0..65535 -> 0..655.35 m
const HUB_Y := 60.0                          # clearing height above planet sea level (m)
const IMPORT_POS := Vector3(-2048.0, 0.0, -2048.0)   # Terrain3D snaps imports to its region grid (1024 m)
const Z_SHIFT := 26          # so the image rows are shifted instead: garage origin = world origin

var ok_all := true


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _fail(msg: String) -> void:
	push_error(msg)
	print("IMPORT FAILED: ", msg)
	quit(1)


func _run() -> void:
	if not ClassDB.class_exists("Terrain3D"):
		_fail("Terrain3D extension not loaded (open the project once in the editor or run --import first)")
		return
	var t0 := Time.get_ticks_msec()
	# ---- 1. images ----
	var h_path := ProjectSettings.globalize_path(SRC + "region_height_4096.r16")
	var c_path := ProjectSettings.globalize_path(SRC + "region_colour_4096.png")
	if not FileAccess.file_exists(h_path) or not FileAccess.file_exists(c_path):
		_fail("source images missing in " + SRC)
		return
	var himg: Image = Terrain3DUtil.load_image(h_path, ResourceLoader.CACHE_MODE_IGNORE, R16_RANGE, Vector2i(SIZE, SIZE))
	var cimg: Image = Terrain3DUtil.load_image(c_path, ResourceLoader.CACHE_MODE_IGNORE)
	if himg == null or himg.is_empty() or cimg == null or cimg.is_empty():
		_fail("could not load images")
		return
	print("height image ", himg.get_size(), " format ", himg.get_format(), " min/max ", Terrain3DUtil.get_min_max(himg))
	print("colour image ", cimg.get_size(), " format ", cimg.get_format())

	# ---- 2. Terrain3D node ----
	var root := Node3D.new()
	root.name = "HubRegion"
	get_root().add_child(root)
	var terrain = ClassDB.instantiate("Terrain3D")
	terrain.name = "Terrain3D"
	root.add_child(terrain)
	terrain.owner = root
	await process_frame
	terrain.change_region_size(1024)
	terrain.vertex_spacing = 1.0
	terrain.mesh_lods = 7
	terrain.mesh_size = 48
	if terrain.material:
		terrain.material.show_checkered = false
		terrain.material.show_colormap = true      # painted colour map visible without texture assets
	himg = _shift_rows(himg, Z_SHIFT)
	cimg = _shift_rows(cimg, Z_SHIFT)
	var images: Array[Image] = [himg, null, cimg]
	terrain.data.import_images(images, IMPORT_POS, -HUB_Y, 1.0)
	terrain.data.calc_height_range(true)
	print("regions: ", terrain.data.get_region_count(), "  height range: ", terrain.data.get_height_range(),
		"  import took ", Time.get_ticks_msec() - t0, " ms")

	# ---- 3. save data + scene ----
	var abs_dir := ProjectSettings.globalize_path(DATA_DIR)
	DirAccess.make_dir_recursive_absolute(abs_dir)
	terrain.data.save_directory(DATA_DIR)
	terrain.data_directory = DATA_DIR
	var info := Node3D.new()
	info.name = "Markers"
	root.add_child(info)
	info.owner = root
	var markers := [["GarageOrigin", Vector3(0, 0, 0)], ["ClearingCentre", Vector3(0, 0, 26)]]
	var mp := ProjectSettings.globalize_path(SRC + "region_meta.json")
	if FileAccess.file_exists(mp):
		var meta = JSON.parse_string(FileAccess.get_file_as_string(mp))
		var wf = meta["waterfall"]
		var rv = meta["river"]["nearest_point_to_clearing"]
		var hy: Dictionary = meta["heights"]
		markers.append(["RiverNearestPoint", Vector3(rv[0], hy["river_water_level_m"] - HUB_Y, rv[1] + Z_SHIFT)])
		markers.append(["WaterfallLip", Vector3(wf["lip"][0], wf["lip_water_level_m"] - HUB_Y, wf["lip"][1] + Z_SHIFT)])
		markers.append(["WaterfallPool", Vector3(wf["pool_centre"][0], wf["pool_water_level_m"] - HUB_Y, wf["pool_centre"][1] + Z_SHIFT)])
		for tname in meta["trails"]:
			var pts: Array = meta["trails"][tname]["points"]
			markers.append([tname.to_pascal_case() + "End", Vector3(pts[-1][0], pts[-1][2] - HUB_Y, pts[-1][1] + Z_SHIFT)])
	for m in markers:
		var mk := Marker3D.new()
		mk.name = m[0]
		mk.position = m[1]
		info.add_child(mk)
		mk.owner = root
	var ps := PackedScene.new()
	var err := ps.pack(root)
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

	# ---- 4. reload the saved scene and check again ----
	var loaded: PackedScene = ResourceLoader.load(SCENE_PATH, "", ResourceLoader.CACHE_MODE_IGNORE)
	var inst = loaded.instantiate()
	get_root().add_child(inst)
	await process_frame
	await process_frame
	var t2 = inst.get_node("Terrain3D")
	print("reloaded scene: regions ", t2.data.get_region_count(), " data_directory ", t2.data_directory)
	_check(t2, "reloaded")
	print("IMPORT ", "OK" if ok_all else "CHECK FAILED", " total ", Time.get_ticks_msec() - t0, " ms")
	quit(0 if ok_all else 2)


# new row k = old row k - shift (rows above the north edge repeat the first row; the last
# `shift` rows of the south edge fall outside the 4096 m terrain and are dropped)
func _shift_rows(img: Image, shift: int) -> Image:
	var w := img.get_width()
	var h := img.get_height()
	var out := Image.create_empty(w, h, false, img.get_format())
	out.blit_rect(img, Rect2i(0, 0, w, h - shift), Vector2i(0, shift))
	for k in range(shift):
		out.blit_rect(img, Rect2i(0, 0, w, 1), Vector2i(0, k))
	return out


func _check(terrain, label: String) -> void:
	var vp := ProjectSettings.globalize_path(SRC + "verify_points.json")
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
