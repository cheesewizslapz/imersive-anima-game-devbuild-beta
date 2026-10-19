extends Node
## World shaping v8 (smooth 1 m heights, creek sources) (Oct 13 2026): replaces height + colour of all 64 regions of the 8 km map, keeps each region's
## control map (texture bits, cave holes) exactly as it is. Reads the shipped .res, writes NEW files to an outside folder;
## the caller copies them into res://world_data/region_data after checking. Heights stay 32-bit (save(path, false)).

const SRC := "res://world_data/region_data/"
const TILES := "C:/LocalStudio/GameEngine/_terrain_work/v8/tiles/"
const OUT := "C:/LocalStudio/GameEngine/_terrain_work/v8/res/"
const SIZE := 1024

func _ready() -> void:
	var t0 := Time.get_ticks_msec()
	var n := 0
	var bad := 0
	DirAccess.make_dir_recursive_absolute(OUT)
	for f: String in DirAccess.get_files_at(SRC):
		if not f.ends_with(".res"):
			continue
		var nm := f.trim_suffix(".res")
		var r: Terrain3DRegion = ResourceLoader.load(SRC + f, "", ResourceLoader.CACHE_MODE_IGNORE)
		if r == null:
			print("IMPORTV8 LOAD FAILED ", nm); bad += 1; continue
		var hb := FileAccess.get_file_as_bytes(TILES + "h_" + nm + ".raw")
		var cb := FileAccess.get_file_as_bytes(TILES + "col_" + nm + ".raw")
		if hb.size() != SIZE * SIZE * 4 or cb.size() != SIZE * SIZE * 4:
			print("IMPORTV8 BAD SIZE ", nm, " ", hb.size(), " ", cb.size()); bad += 1; continue
		var old_range: Vector2 = r.get_height_range()
		r.set_height_map(Image.create_from_data(SIZE, SIZE, false, Image.FORMAT_RF, hb))
		var col := Image.create_from_data(SIZE, SIZE, false, Image.FORMAT_RGBA8, cb)
		col.generate_mipmaps()
		r.set_color_map(col)
		r.calc_height_range()
		var err := r.save(OUT + f, false)
		if err != OK:
			print("IMPORTV8 SAVE FAILED ", nm, " err ", err); bad += 1; continue
		n += 1
		print("IMPORTV8 ", nm, " height range ", old_range, " -> ", r.get_height_range())
	print("IMPORTV8 RESULT ", "OK" if bad == 0 else "FAILED", " wrote ", n, " bad ", bad, " ms ", Time.get_ticks_msec() - t0)
	get_tree().quit(0 if bad == 0 else 1)
