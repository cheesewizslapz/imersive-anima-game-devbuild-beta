extends SceneTree
## Exact stored height sample maximum; no terrain or save mutations.
func _initialize() -> void:
	var peak := -INF
	var peak_region := ""
	var peak_pixel := Vector2i.ZERO
	var count := 0
	var region_count := 0
	for name in DirAccess.get_files_at("res://world_data/region_data/"):
		if not name.ends_with(".res"): continue
		var region := load("res://world_data/region_data/" + name) as Terrain3DRegion
		if region == null: continue
		var image := region.get_height_map()
		var values := image.get_data().to_float32_array()
		for i in values.size():
			if is_finite(values[i]) and values[i] > peak:
				peak = values[i]
				peak_region = name
				peak_pixel = Vector2i(i % image.get_width(), int(i / float(image.get_width())))
		count += values.size()
		region_count += 1
	var report := {"highest_y": peak, "region": peak_region, "pixel": [peak_pixel.x, peak_pixel.y], "sample_count": count, "regions": region_count}
	var file := FileAccess.open("res://tools/island_planner/terrain-peak.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "  "))
	file.close()
	print("TERRAIN PEAK ", report)
	quit()
