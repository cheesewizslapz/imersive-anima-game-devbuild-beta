extends SceneTree
## terrain8k (Oct 12, 2026): dumps every Terrain3D region file's height (float32), control (uint32 bits) and
## colour (RGBA8) maps to raw files, read-only. Based on world_plan/tools/export_regions.gd.
## Run: godot --headless --path <proj> --script res://tools/terrain8k/export_old.gd -- <out_dir>


func _initialize() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	var d := DirAccess.open("res://world_data/region_data")
	var n := 0
	for f in d.get_files():
		if not f.ends_with(".res"):
			continue
		var r := ResourceLoader.load("res://world_data/region_data/" + f, "", ResourceLoader.CACHE_MODE_IGNORE) as Terrain3DRegion
		if r == null:
			print("EXPORT FAIL load ", f)
			continue
		var maps := {"h": r.get_height_map(), "c": r.get_control_map(), "col": r.get_color_map()}
		print("EXPORT ", f, " loc ", r.location, " h ", maps["h"].get_format(), " c ", maps["c"].get_format(),
			" col ", maps["col"].get_format() if maps["col"] else -1, " mip ", maps["col"].has_mipmaps() if maps["col"] else false,
			" vs ", r.vertex_spacing, " rs ", r.region_size, " hr ", r.height_range)
		for k: String in maps:
			var img: Image = maps[k]
			if img == null:
				continue
			if img.has_mipmaps():
				img = img.duplicate()
				img.clear_mipmaps()
			var fa := FileAccess.open(out + "/" + k + "_" + f.get_basename() + ".raw", FileAccess.WRITE)
			fa.store_buffer(img.get_data())
			fa.close()
		n += 1
	print("EXPORTED ", n)
	quit(0)
