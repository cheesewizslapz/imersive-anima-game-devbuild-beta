extends Node
## Scene version of tools/terrain8k/export_old.gd (Oct 13, 2026, relief pass): dumps height (float32), control and
## colour (RGBA8) of every region to C:/LocalStudio/GameEngine/_terrain_work/raw, read-only. Run this scene, it quits itself.
const OUT := "C:/LocalStudio/GameEngine/_terrain_work/raw"

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	var n := 0
	var log_file := FileAccess.open(OUT + "/_export_log.txt", FileAccess.WRITE)
	for f in DirAccess.get_files_at("res://world_data/region_data"):
		if not f.ends_with(".res"):
			continue
		var r := ResourceLoader.load("res://world_data/region_data/" + f, "", ResourceLoader.CACHE_MODE_IGNORE) as Terrain3DRegion
		if r == null:
			log_file.store_line("FAIL " + f)
			continue
		var maps := {"h": r.get_height_map(), "c": r.get_control_map(), "col": r.get_color_map()}
		log_file.store_line("%s loc %s h %d c %d col %d hr %s" % [f, r.location, maps["h"].get_format(), maps["c"].get_format(), maps["col"].get_format() if maps["col"] else -1, r.height_range])
		for k: String in maps:
			var img: Image = maps[k]
			if img == null:
				continue
			if img.has_mipmaps():
				img = img.duplicate()
				img.clear_mipmaps()
			var fa := FileAccess.open(OUT + "/" + k + "_" + f.get_basename() + ".raw", FileAccess.WRITE)
			fa.store_buffer(img.get_data())
			fa.close()
		n += 1
	log_file.store_line("EXPORTED %d" % n)
	log_file.close()
	get_tree().quit()
