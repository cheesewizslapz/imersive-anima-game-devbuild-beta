extends Node
## Reads the new region files back and writes a check report (heights at known spots, ranges, control map unchanged).
const NEW := "C:/LocalStudio/GameEngine/_terrain_work/v10b/res/"
const OLD := "res://world_data/region_data/"
func _ready() -> void:
	var out := FileAccess.open("C:/LocalStudio/GameEngine/_terrain_work/v10b/verify_report.txt", FileAccess.WRITE)
	var ok := 0
	for f: String in DirAccess.get_files_at(NEW):
		if not f.ends_with(".res"): continue
		var a: Terrain3DRegion = ResourceLoader.load(NEW + f, "", ResourceLoader.CACHE_MODE_IGNORE)
		var b: Terrain3DRegion = ResourceLoader.load(OLD + f, "", ResourceLoader.CACHE_MODE_IGNORE)
		var same_ctl := a.get_control_map().get_data() == b.get_control_map().get_data()
		var hm := a.get_height_map()
		var tb := FileAccess.get_file_as_bytes("C:/LocalStudio/GameEngine/_terrain_work/v10b/tiles/h_" + f.trim_suffix(".res") + ".raw")
		var t00 := tb.decode_float(0)
		var t_mid := tb.decode_float((512 * 1024 + 512) * 4)
		var match_ok := absf(hm.get_pixel(0, 0).r - t00) < 0.01 and absf(hm.get_pixel(512, 512).r - t_mid) < 0.01
		out.store_line("%s loc %s range %s size %s fmt %d control_same %s h00 %.3f tile_match %s" % [f, a.get_location(), a.get_height_range(), hm.get_size(), hm.get_format(), same_ctl, hm.get_pixel(0, 0).r, match_ok])
		if same_ctl and match_ok and hm.get_format() == Image.FORMAT_RF: ok += 1
	out.store_line("VERIFY ok %d" % ok)
	out.close()
	get_tree().quit()
