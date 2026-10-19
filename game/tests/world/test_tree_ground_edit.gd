extends SceneTree
const BACKUP := "C:/LocalStudio/GameEngine/_checkpoints_v43/before-grounded-terrain-20261016/"
const CENTER := Vector2(-1859.0, -1220.0)
func _initialize() -> void:
	var raised := 0
	var outside := 0
	var material_changes := 0
	var files := 0
	for name in DirAccess.get_files_at(BACKUP):
		if not name.ends_with(".res"): continue
		files += 1
		var before := load(BACKUP + name) as Terrain3DRegion
		var after := load("res://world_data/region_data/" + name) as Terrain3DRegion
		var a := before.get_height_map()
		var b := after.get_height_map()
		# Terrain3D reconstructs region location from the filename when loading a directory.
		var loc := Vector2i(int(name.substr(9, 3)), int(name.substr(12, 3)))
		if before.get_control_map().get_data() != after.get_control_map().get_data(): material_changes += 1
		if before.get_color_map().get_data() != after.get_color_map().get_data(): material_changes += 1
		for z in a.get_height():
			for x in a.get_width():
				var delta := b.get_pixel(x, z).r - a.get_pixel(x, z).r
				if delta > 0.001: raised += 1
				if absf(delta) > 0.001:
					var p := Vector2(loc.x * 1024 + x + 0.5, loc.y * 1024 + z + 0.5)
					if p.distance_to(CENTER) >= 900.0: outside += 1
	var ok := files == 7 and raised == 0 and outside == 0 and material_changes == 0
	print("GROUNDVERIFY files=", files, " raised_pixels=", raised, " outside_footprint=", outside, " material_changes=", material_changes)
	print("GROUNDVERIFY RESULT ", "PASS" if ok else "FAIL")
	quit(0 if ok else 1)
