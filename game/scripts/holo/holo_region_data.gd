class_name HoloRegionData
extends RefCounted
## What the holotable's relief map shows, read at run time (holo, Oct 12, 2026). Nothing is baked: the frame, the
## places and the picture come from data/map/<region>_places.json, the heights from the region's own Terrain3D, so a
## bigger region (4 km -> 8 km) just gives a bigger record and the disc scales to it.
##
##   var d := HoloRegionData.from_places_file("hub")       # the record from the places file (no heights yet)
##   d.sample_terrain(terrain, 0, d.resolution)            # rows of heights from a Terrain3D (call in slices)
##   d.finish()                                            # height range, water mask, ready for HoloMap
##   HoloRegionData.from_record({...})                     # a made-up region (tests): size_m, origin, places, heights
##   d.water_from_scene(scene); d.rasterize_water()        # rivers and lakes from the scene's Water meshes (r2)
##
## Coordinates: Godot world (x, z); origin = the (x, z) at the map picture's top-left (north-west) corner.

const PLACES_DIR := "res://data/map/%s_places.json"

var region_id: String = ""
var title: String = ""
var subtitle: String = ""
## Side of the square region in metres.
var size_m: float = 4096.0
## World (x, z) of the north-west corner.
var origin: Vector2 = Vector2(-2048.0, -2048.0)
var places: Array = []
var labels: Array = []
var map_image_path: String = ""
## Heights in metres, resolution x resolution, row by row (rows run north to south, columns west to east).
var heights: PackedFloat32Array = PackedFloat32Array()
var resolution: int = 320
var h_min: float = 0.0
var h_max: float = 1.0
## The map picture, shrunk (the shader finds the painted water in it when there are no water meshes).
var colour: Image
var ready: bool = false
## Water triangles in world space (x, surface y, z), three points each, from the scene's Water meshes.
var water_tris: PackedVector3Array = PackedVector3Array()
## Water at resolution * 2: R = water (0/1), G = a soft copy (rises from the bank to mid-stream; the flow lines
## follow it). Null: no water meshes, the shader falls back to the painted picture's blue.
var water: Image
## Water surface height (metres) per water cell at `resolution`, NAN where dry: the disc shows the surface there.
var water_level: PackedFloat32Array = PackedFloat32Array()


static func places_path(id: String) -> String:
	return PLACES_DIR % id


## The record for a region from its places file. Heights are flat until sample_terrain() fills them.
static func from_places_file(id: String, res: int = 320) -> HoloRegionData:
	var d := HoloRegionData.new()
	d.region_id = id
	d.resolution = res
	var path := places_path(id)
	if FileAccess.file_exists(path):
		var js: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if js is Dictionary:
			d._read(js as Dictionary)
	d._blank_heights()
	return d


## A record from a dictionary in the places-file shape: map_size_m, map_origin_godot, places, labels, title.
## Optional: "heights" (an Image, any size, metres in R), "height_fn" (Callable(x, z) -> metres), "colour" (Image).
static func from_record(rec: Dictionary, res: int = 160) -> HoloRegionData:
	var d := HoloRegionData.new()
	d.region_id = str(rec.get("region", "test"))
	d.resolution = res
	d._read(rec)
	d._blank_heights()
	var fn: Variant = rec.get("height_fn", null)
	if fn is Callable:
		d.sample_fn(fn as Callable, 0, res)
	elif rec.get("heights", null) is Image:
		var src := (rec["heights"] as Image).duplicate() as Image
		src.convert(Image.FORMAT_RF)
		src.resize(res, res, Image.INTERPOLATE_BILINEAR)
		d.heights = src.get_data().to_float32_array()
	if rec.get("colour", null) is Image:
		d.colour = (rec["colour"] as Image).duplicate() as Image
	if rec.get("water_tris", null) is PackedVector3Array:
		d.water_tris = rec["water_tris"]
		d.rasterize_water()
	d.finish()
	return d


func _read(dd: Dictionary) -> void:
	region_id = str(dd.get("region", region_id))
	title = str(dd.get("title", region_id.to_upper()))
	subtitle = str(dd.get("subtitle", ""))
	size_m = float(dd.get("map_size_m", 4096.0))
	var o: Array = dd.get("map_origin_godot", [-size_m * 0.5, -size_m * 0.5])
	origin = Vector2(float(o[0]), float(o[1]))
	places = dd.get("places", [])
	labels = dd.get("labels", [])
	map_image_path = str(dd.get("map_image", ""))


func _blank_heights() -> void:
	heights = PackedFloat32Array()
	heights.resize(resolution * resolution)
	heights.fill(0.0)


## Centre of the region in world (x, z).
func centre() -> Vector2:
	return origin + Vector2(size_m, size_m) * 0.5


## World (x, z) -> map uv (0..1 across the region).
func uv_of(x: float, z: float) -> Vector2:
	return (Vector2(x, z) - origin) / size_m


## Fills rows [from, to) of the height image from a Terrain3D node (its data.get_height). Holes (NaN) are left at
## 0 and patched by finish().
func sample_terrain(terrain: Object, from: int, to: int) -> void:
	var data: Object = terrain.get("data") if terrain else null
	if data == null or not data.has_method("get_height"):
		return
	sample_fn(func(x: float, z: float) -> float: return float(data.call("get_height", Vector3(x, 0.0, z))), from, to)


func sample_fn(fn: Callable, from: int, to: int) -> void:
	var step := size_m / float(resolution)
	for j: int in range(from, mini(to, resolution)):
		var z := origin.y + (float(j) + 0.5) * step
		for i: int in resolution:
			var x := origin.x + (float(i) + 0.5) * step
			var h := float(fn.call(x, z))
			if is_nan(h) or h < -5000.0 or h > 9000.0:
				h = NAN
			heights[j * resolution + i] = h


## Height range, holes patched, the colour picture and its water mask. Call once all rows are sampled.
func finish(map_img: Image = null) -> void:
	var lo := INF
	var hi := -INF
	for h: float in heights:
		if not is_nan(h):
			lo = minf(lo, h)
			hi = maxf(hi, h)
	if lo == INF:
		lo = 0.0
		hi = 1.0
	# holes (under the garage, outside the terrain): round 3 grows the ground in from the edges of a hole (so a model
	# standing there is not in a pit); what is still empty after 16 rings (outside the terrain) is the lowest ground
	var res := resolution
	for _ring: int in 16:
		var nxt := heights.duplicate()
		var changed := false
		for k: int in heights.size():
			if not is_nan(heights[k]):
				continue
			var cx := k % res
			var cy := int(k / float(res))
			var sum := 0.0
			var cnt := 0
			for d: Vector2i in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
				var nx := cx + d.x
				var ny := cy + d.y
				if nx >= 0 and nx < res and ny >= 0 and ny < res and not is_nan(heights[ny * res + nx]):
					sum += heights[ny * res + nx]
					cnt += 1
			if cnt > 0:
				nxt[k] = sum / float(cnt)
				changed = true
		heights = nxt
		if not changed:
			break
	for k: int in heights.size():
		if is_nan(heights[k]):
			heights[k] = lo
	# water: the disc shows the water's surface, not the river bed under it
	if water_level.size() == heights.size():
		for k: int in heights.size():
			if not is_nan(water_level[k]):
				heights[k] = maxf(heights[k], water_level[k])
				lo = minf(lo, heights[k])
	h_min = lo
	h_max = maxf(hi, lo + 1.0)
	if colour == null:
		var src := map_img
		if src == null and map_image_path != "" and FileAccess.file_exists(map_image_path):
			src = Image.load_from_file(map_image_path)
		colour = shrink_picture(src, resolution * 2)
	ready = true


## Collects the water triangles of the scene's Water meshes (any MeshInstance3D under a node named "Water"; walls
## like a waterfall's sheet are skipped). Main thread; rasterize_water() can then run on a worker thread.
func water_from_scene(scene: Node) -> void:
	water_tris = PackedVector3Array()
	if scene == null:
		return
	for w: Node in scene.find_children("Water", "Node3D", true, false):
		for c: Node in w.get_children():
			var mi := c as MeshInstance3D
			if mi == null or mi.mesh == null:
				continue
			var a := mi.mesh.get_aabb()
			if a.size.y > maxf(a.size.x, a.size.z) * 0.6:
				continue
			var xf := mi.global_transform
			for si: int in mi.mesh.get_surface_count():
				var arr := mi.mesh.surface_get_arrays(si)
				var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
				var ix: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
				if ix.is_empty():
					for k: int in v.size() - v.size() % 3:
						water_tris.append(xf * v[k])
				else:
					for k: int in ix.size() - ix.size() % 3:
						water_tris.append(xf * v[ix[k]])


## Paints water_tris into the water picture and the water levels. Safe on a worker thread.
func rasterize_water() -> void:
	if water_tris.is_empty():
		water = null
		water_level = PackedFloat32Array()
		return
	var wr := resolution * 2
	var mask := PackedByteArray()
	mask.resize(wr * wr)
	mask.fill(0)
	var lvl := PackedFloat32Array()
	lvl.resize(resolution * resolution)
	lvl.fill(NAN)
	var px := float(wr) / size_m
	for t: int in range(0, water_tris.size() - 2, 3):
		var a := water_tris[t]
		var b := water_tris[t + 1]
		var c := water_tris[t + 2]
		var pa := (Vector2(a.x, a.z) - origin) * px
		var pb := (Vector2(b.x, b.z) - origin) * px
		var pc := (Vector2(c.x, c.z) - origin) * px
		var x0 := maxi(floori(minf(pa.x, minf(pb.x, pc.x))), 0)
		var x1 := mini(ceili(maxf(pa.x, maxf(pb.x, pc.x))), wr - 1)
		var y0 := maxi(floori(minf(pa.y, minf(pb.y, pc.y))), 0)
		var y1 := mini(ceili(maxf(pa.y, maxf(pb.y, pc.y))), wr - 1)
		if x1 < x0 or y1 < y0:
			continue
		var area := (pb - pa).cross(pc - pa)
		var surf := (a.y + b.y + c.y) / 3.0
		for y: int in range(y0, y1 + 1):
			for x: int in range(x0, x1 + 1):
				var p := Vector2(float(x) + 0.5, float(y) + 0.5)
				var inside := true
				if absf(area) > 1e-6:
					var w0 := (pb - p).cross(pc - p) / area
					var w1 := (pc - p).cross(pa - p) / area
					inside = w0 >= -0.05 and w1 >= -0.05 and 1.0 - w0 - w1 >= -0.05
				if inside or (x1 - x0 < 1 and y1 - y0 < 1):
					mask[y * wr + x] = 255
					var k := (y >> 1) * resolution + (x >> 1)
					lvl[k] = surf if is_nan(lvl[k]) else maxf(lvl[k], surf)
	var hard := Image.create_from_data(wr, wr, false, Image.FORMAT_L8, mask)
	var soft := hard.duplicate() as Image
	soft.resize(maxi(wr >> 3, 2), maxi(wr >> 3, 2), Image.INTERPOLATE_BILINEAR)
	soft.resize(wr, wr, Image.INTERPOLATE_CUBIC)
	var rg := PackedByteArray()
	rg.resize(wr * wr * 2)
	var sd := soft.get_data()
	for k: int in wr * wr:
		rg[k * 2] = mask[k]
		rg[k * 2 + 1] = sd[k]
	water = Image.create_from_data(wr, wr, false, Image.FORMAT_RG8, rg)
	water_level = lvl


## Share of the region under water (0..1; tests and notes).
func water_share() -> float:
	if water == null:
		return 0.0
	var n := 0
	var d := water.get_data()
	for k: int in range(0, d.size(), 2):
		if d[k] > 127:
			n += 1
	return float(n) / (float(d.size()) * 0.5)


## The water picture for the shader (a 1 x 1 dry picture when there is none).
func water_texture() -> ImageTexture:
	if water == null:
		var dry := Image.create_empty(1, 1, false, Image.FORMAT_RG8)
		return ImageTexture.create_from_image(dry)
	var img := water.duplicate() as Image
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## The map picture at `res` x `res` (a plain teal card if there is none). Safe on a worker thread.
static func shrink_picture(src: Image, res: int) -> Image:
	var img: Image
	if src and not src.is_empty():
		img = src.duplicate() as Image
		img.convert(Image.FORMAT_RGB8)
		img.resize(res, res, Image.INTERPOLATE_BILINEAR)
	else:
		img = Image.create_empty(res, res, false, Image.FORMAT_RGB8)
		img.fill(Color(0.2, 0.5, 0.4))
	return img


## Height in metres at world (x, z), bilinear from the sampled image.
func height_at(x: float, z: float) -> float:
	var uv := uv_of(x, z) * float(resolution) - Vector2(0.5, 0.5)
	var i0 := clampi(floori(uv.x), 0, resolution - 1)
	var j0 := clampi(floori(uv.y), 0, resolution - 1)
	var i1 := mini(i0 + 1, resolution - 1)
	var j1 := mini(j0 + 1, resolution - 1)
	var fx := clampf(uv.x - float(i0), 0.0, 1.0)
	var fz := clampf(uv.y - float(j0), 0.0, 1.0)
	var a := lerpf(heights[j0 * resolution + i0], heights[j0 * resolution + i1], fx)
	var b := lerpf(heights[j1 * resolution + i0], heights[j1 * resolution + i1], fx)
	return lerpf(a, b, fz)


## 0..1 across the region's height range.
func height01(x: float, z: float) -> float:
	return clampf((height_at(x, z) - h_min) / (h_max - h_min), 0.0, 1.0)


## The heights as 0..1 (what the disc's shader reads).
func height_texture() -> ImageTexture:
	var span := h_max - h_min
	var n := PackedFloat32Array()
	n.resize(heights.size())
	for k: int in heights.size():
		n[k] = (heights[k] - h_min) / span
	return ImageTexture.create_from_image(Image.create_from_data(resolution, resolution, false, Image.FORMAT_RF, n.to_byte_array()))


func colour_texture() -> ImageTexture:
	var img := colour.duplicate() as Image
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)
