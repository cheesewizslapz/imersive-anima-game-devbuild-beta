extends SceneTree
const C := Vector2(-1859.0, -1220.0)
var maps := {}
func _initialize() -> void:
	for iz in range(-3, 0):
		for ix in range(-3, 0):
			var path := "res://world_data/region_data/terrain3d%03d%03d.res" % [ix, iz]
			var region: Variant = load(path)
			maps[Vector2i(ix, iz)] = region.get_height_map()
	var points := []
	for radius: float in [350.0, 550.0, 720.0, 850.0, 1000.0]:
		var heights := []
		for i in 32:
			var angle := TAU * float(i) / 32.0
			var p := C + Vector2(cos(angle), sin(angle)) * radius
			var h := height(p)
			heights.append(h)
			points.append([p.x, p.y, h, radius])
		heights.sort()
		print("GROUND ring ", radius, " min=", heights[0], " median=", heights[16], " max=", heights[31])
	FileAccess.open("C:/LocalStudio/GameEngine/_terrain_work/codex-tree-check/ground-ring-samples.json", FileAccess.WRITE).store_string(JSON.stringify(points))
	quit()
func height(p: Vector2) -> float:
	var loc := Vector2i(floori(p.x / 1024.0), floori(p.y / 1024.0))
	var img := maps[loc] as Image
	return img.get_pixel(floori(p.x) - loc.x * 1024, floori(p.y) - loc.y * 1024).r
