extends Node
## Colour-only terrain patch (world-build, Oct 14 2026): the orc land's ash ground. For each listed region, loads the
## installed .res, swaps ONLY its colour map for the new tile, keeps heights and the control map, and writes the result
## to an outside folder; the caller backs up and copies it into res://world_data/region_data after checking.
const SRC := "res://world_data/region_data/"
const TILES := "C:/LocalStudio/GameEngine/_terrain_work/v10d/tiles/"
const OUT := "C:/LocalStudio/GameEngine/_terrain_work/v10d/res/"
const NAMES := ["terrain3d-02-04", "terrain3d-02-03", "terrain3d-01-04", "terrain3d_00-04", "terrain3d_00-03", "terrain3d_00-02", "terrain3d_00-01", "terrain3d_01-03", "terrain3d_01-02", "terrain3d_01-01", "terrain3d_02-03", "terrain3d_02-02"]
const SIZE := 1024

func _ready() -> void:
	var bad := 0
	DirAccess.make_dir_recursive_absolute(OUT)
	for nm: String in NAMES:
		var r: Terrain3DRegion = ResourceLoader.load(SRC + nm + ".res", "", ResourceLoader.CACHE_MODE_IGNORE)
		var cb := FileAccess.get_file_as_bytes(TILES + "col_" + nm + ".raw")
		if r == null or cb.size() != SIZE * SIZE * 4:
			print("COLPATCH BAD ", nm); bad += 1; continue
		var hr: Vector2 = r.get_height_range()
		var col := Image.create_from_data(SIZE, SIZE, false, Image.FORMAT_RGBA8, cb)
		col.generate_mipmaps()
		r.set_color_map(col)
		if r.get_location().x == 2147483647:
			var sx := nm.substr(9, 3); var sz := nm.substr(12, 3)
			r.set_location(Vector2i(int(sx.substr(1)) * (-1 if sx[0] == "-" else 1), int(sz.substr(1)) * (-1 if sz[0] == "-" else 1)))
		if r.has_method("set_modified"): r.set_modified(true)
		var err := r.save(OUT + nm + ".res", false)
		print("COLPATCH ", nm, " height range kept ", hr, " save ", error_string(err))
		if err != OK: bad += 1
	print("COLPATCH RESULT ", "OK" if bad == 0 else "FAILED")
	get_tree().quit()
