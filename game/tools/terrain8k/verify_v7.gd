extends Node
## Reads the new region files back and writes a check report (heights at known spots, ranges, control map unchanged).
const NEW := "C:/LocalStudio/GameEngine/_terrain_work/v7/res/"
const OLD := "res://world_data/region_data/"
func _ready() -> void:
	var out := FileAccess.open("C:/LocalStudio/GameEngine/_terrain_work/v7/verify_report.txt", FileAccess.WRITE)
	var ok := 0
	for f: String in DirAccess.get_files_at(NEW):
		if not f.ends_with(".res"): continue
		var a: Terrain3DRegion = ResourceLoader.load(NEW + f, "", ResourceLoader.CACHE_MODE_IGNORE)
		var b: Terrain3DRegion = ResourceLoader.load(OLD + f, "", ResourceLoader.CACHE_MODE_IGNORE)
		var same_ctl := a.get_control_map().get_data() == b.get_control_map().get_data()
		var hm := a.get_height_map()
		out.store_line("%s loc %s range %s size %s fmt %d control_same %s h00 %.3f" % [f, a.get_location(), a.get_height_range(), hm.get_size(), hm.get_format(), same_ctl, hm.get_pixel(0, 0).r])
		if same_ctl and hm.get_format() == Image.FORMAT_RF: ok += 1
	out.store_line("VERIFY ok %d" % ok)
	out.close()
	get_tree().quit()
