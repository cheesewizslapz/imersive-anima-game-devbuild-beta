extends RefCounted
## Load with: const WorldGrid := preload("res://scripts/world/world_grid.gd") (no class_name, so no editor scan is needed).
## The map's footprint in one place (world-build, Oct 15, 2026). Every world-sized map image (roads, plant masks,
## heights) covers the square that data/world8k/maps_8k.json names: origin_world_xz and size_m. Scripts ask here
## instead of writing -4096 / 8192 themselves, so growing the map (a ring of new Terrain3D regions round the outside,
## Tyler Oct 14: "this is the centre of it all") only means new map sheets and a new size in that one file.
## A point outside the square gives -1 cells: callers treat it as "no data here" (no road, no plants), never the edge.
const FILE := "res://data/world8k/maps_8k.json"
static var _loaded: bool = false
static var _origin := Vector2(-4096.0, -4096.0)
static var _size: float = 8192.0


static func _load() -> void:
	_loaded = true
	if not FileAccess.file_exists(FILE):
		return
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	if v is Dictionary:
		var o: Array = (v as Dictionary).get("origin_world_xz", [-4096, -4096])
		_origin = Vector2(float(o[0]), float(o[1]))
		_size = float((v as Dictionary).get("size_m", 8192))


static func origin() -> Vector2:
	if not _loaded:
		_load()
	return _origin


static func size_m() -> float:
	if not _loaded:
		_load()
	return _size


## True when world (x, z) is inside the mapped square.
static func inside(x: float, z: float) -> bool:
	var o := origin()
	return x >= o.x and z >= o.y and x < o.x + size_m() and z < o.y + size_m()


## The cell of a square map `cells` wide that covers world (x, z), or (-1, -1) outside the map.
static func cell(x: float, z: float, cells: int) -> Vector2i:
	if not inside(x, z):
		return Vector2i(-1, -1)
	var o := origin()
	var m := size_m() / float(cells)
	return Vector2i(clampi(int((x - o.x) / m), 0, cells - 1), clampi(int((z - o.y) / m), 0, cells - 1))


## True when a road-clear style image (white = set) is set at world (x, z); false outside the map.
static func image_set(img: Image, x: float, z: float) -> bool:
	if img == null:
		return false
	var c := cell(x, z, img.get_width())
	return c.x >= 0 and img.get_pixel(c.x, c.y).r > 0.5
