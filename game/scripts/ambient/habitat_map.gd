extends RefCounted
## The hub region's habitat grid for the ambient life spawner (life_v3, Claude, Oct 11, 2026).
## Reads res://data/life/habitat.json (baked by tools/life_v3/bake_habitat.py): a 4 m grid of habitat codes
## (water kind or dry biome), flags (fish, deep, shore, trail, steep, open, flat) and water depth, plus the
## fixed spots (camps, trail stretches, monster zones, the night valley). Ground heights come from Terrain3D.

const PATH := "res://data/life/habitat.json"
## wildlife (Oct 13, 2026): the 8 km world. Beyond the hub grid the habitat comes from this 8 m grid, and the monster zones
## from zones_8k.json (appended to the hub zones, which stay as they were).
const PATH_8K := "res://data/life/habitat_8k.json"
const ZONES_8K := "res://data/life/zones_8k.json"
const ZONE_BUCKET_M := 400.0
const F_FISH := 1
const F_DEEP := 2
const F_SHORE := 4
const F_TRAIL := 8
const F_STEEP := 16
const F_OPEN := 32
const F_FLAT := 64
const DRY_BASE := 10
const WATER_NAMES := {1: "river", 2: "lake", 3: "stream", 4: "pool"}
const JUNGLE_BIOMES := [5, 6, 7, 12]
const PLATEAU_BIOMES := [13, 14]

var cell_m: float = 4.0
var n: int = 1024
var x0: float = -2048.0
var z0: float = -2022.0
var code := PackedByteArray()
var flags := PackedByteArray()
var depth_dm := PackedByteArray()
var water_y: Dictionary = {}
var camps: Array = []
var trails: Dictionary = {}
var stretches: Array = []
var zones: Array = []
var valley: Dictionary = {}
var cell8_m: float = 8.0
var n8: int = 0
var x08: float = -4096.0
var z08: float = -4096.0
var code8 := PackedByteArray()
var flags8 := PackedByteArray()
var zone_by_id: Dictionary = {}     # zone id -> zone (find_zone is a dictionary lookup, hundreds of zones)
var _zone_buckets: Dictionary = {}  # Vector2i(bucket) -> Array of zones (zones_near)
var ok: bool = false
## Terrain3D's data object (get_height); null = flat 0 (tests without terrain).
var terrain_data: Object = null


func load_file(path: String = PATH) -> bool:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("habitat_map: can't open %s" % path)
		return false
	var d: Variant = JSON.parse_string(f.get_as_text())
	if not (d is Dictionary):
		push_error("habitat_map: %s is not valid JSON" % path)
		return false
	var h: Dictionary = d
	cell_m = float(h.get("cell_m", 4.0))
	n = int(h.get("cells", 1024))
	x0 = float(h.get("x0", -2048.0))
	z0 = float(h.get("z0", -2022.0))
	code = _unpack(str(h.get("code_b64", "")))
	flags = _unpack(str(h.get("flags_b64", "")))
	depth_dm = _unpack(str(h.get("depth_dm_b64", "")))
	water_y = h.get("water_y", {})
	camps = h.get("camps", [])
	trails = h.get("trails", {})
	stretches = h.get("stretches", [])
	zones = h.get("zones", [])
	valley = h.get("valley", {})
	ok = code.size() == n * n and flags.size() == n * n
	if not ok:
		push_error("habitat_map: grid size mismatch (%d, %d)" % [code.size(), flags.size()])
	if path == PATH:
		_load_8k()
	_index_zones()
	return ok


## The 8 km grid and zones (missing files are fine: the hub works as before).
func _load_8k() -> void:
	var g: Variant = _read_json(PATH_8K)
	if g is Dictionary:
		cell8_m = float((g as Dictionary).get("cell_m", 8.0))
		n8 = int((g as Dictionary).get("cells", 0))
		x08 = float((g as Dictionary).get("x0", -4096.0))
		z08 = float((g as Dictionary).get("z0", -4096.0))
		code8 = _unpack(str((g as Dictionary).get("code_b64", "")))
		flags8 = _unpack(str((g as Dictionary).get("flags_b64", "")))
		if code8.size() != n8 * n8 or flags8.size() != n8 * n8:
			push_error("habitat_map: 8k grid size mismatch")
			n8 = 0
	var zf: Variant = _read_json(ZONES_8K)
	if zf is Dictionary:
		var patch: Dictionary = (zf as Dictionary).get("patch", {})
		for z: Dictionary in zones:
			if patch.has(z.get("id", "")):
				z.merge(patch[z["id"]], true)
		zones.append_array((zf as Dictionary).get("zones", []))


func _read_json(path: String) -> Variant:
	var f := FileAccess.open(path, FileAccess.READ)
	return JSON.parse_string(f.get_as_text()) if f else null


func _index_zones() -> void:
	zone_by_id.clear()
	_zone_buckets.clear()
	for z: Dictionary in zones:
		zone_by_id[str(z.get("id", ""))] = z
		var c := v3(z.get("centre", [0, 0, 0]))
		var b := Vector2i(int(floor(c.x / ZONE_BUCKET_M)), int(floor(c.z / ZONE_BUCKET_M)))
		if not _zone_buckets.has(b):
			_zone_buckets[b] = []
		(_zone_buckets[b] as Array).append(z)


## Zones whose centre is within r of (x, z) (square test on the buckets, then exact).
func zones_near(x: float, z: float, r: float) -> Array:
	var out: Array = []
	var b0 := Vector2i(int(floor((x - r) / ZONE_BUCKET_M)), int(floor((z - r) / ZONE_BUCKET_M)))
	var b1 := Vector2i(int(floor((x + r) / ZONE_BUCKET_M)), int(floor((z + r) / ZONE_BUCKET_M)))
	for bx in range(b0.x, b1.x + 1):
		for bz in range(b0.y, b1.y + 1):
			for zn: Dictionary in _zone_buckets.get(Vector2i(bx, bz), []):
				var c: Array = zn.get("centre", [0, 0, 0])
				if Vector2(float(c[0]) - x, float(c[2]) - z).length() <= r:
					out.append(zn)
	return out


func _idx8(x: float, z: float) -> int:
	if n8 <= 0:
		return -1
	var ci := int(floor((x - x08) / cell8_m))
	var cj := int(floor((z - z08) / cell8_m))
	if ci < 0 or cj < 0 or ci >= n8 or cj >= n8:
		return -1
	return cj * n8 + ci


func _unpack(b64: String) -> PackedByteArray:
	if b64 == "":
		return PackedByteArray()
	var z := Marshalls.base64_to_raw(b64)
	return z.decompress_dynamic(-1, FileAccess.COMPRESSION_DEFLATE)


func _idx(x: float, z: float) -> int:
	var ci := int(floor((x - x0) / cell_m))
	var cj := int(floor((z - z0) / cell_m))
	if ci < 0 or cj < 0 or ci >= n or cj >= n:
		return -1
	return cj * n + ci


func code_at(x: float, z: float) -> int:
	var i := _idx(x, z)
	if i >= 0:
		return int(code[i])
	i = _idx8(x, z)   # wildlife: outside the hub grid, the 8 km grid
	return int(code8[i]) if i >= 0 else 0


func flags_at(x: float, z: float) -> int:
	var i := _idx(x, z)
	if i >= 0:
		return int(flags[i])
	i = _idx8(x, z)
	return int(flags8[i]) if i >= 0 else 0


func has_flag(x: float, z: float, bit: int) -> bool:
	return (flags_at(x, z) & bit) != 0


func depth_at(x: float, z: float) -> float:
	var i := _idx(x, z)
	return float(depth_dm[i]) * 0.1 if i >= 0 and depth_dm.size() == n * n else 0.0


func is_dry(x: float, z: float) -> bool:
	return code_at(x, z) >= DRY_BASE


func biome_at(x: float, z: float) -> int:
	var c := code_at(x, z)
	return c - DRY_BASE if c >= DRY_BASE else -1


func water_name(x: float, z: float) -> String:
	return str(WATER_NAMES.get(code_at(x, z), ""))


## Water surface height at (x, z), NAN on dry land. The stream (waterfall run) has no fixed level.
func water_surface(x: float, z: float) -> float:
	var nm := water_name(x, z)
	if nm == "" or not water_y.has(nm):
		return NAN
	return float(water_y[nm])


## Fish may swim here: water at least 1.2 m deep all around the cell (the bake checked the neighbours).
func fishable(x: float, z: float, deep: bool = false) -> bool:
	return has_flag(x, z, F_DEEP if deep else F_FISH)


## What kind of place this is for land creatures: shore, shallows, open, jungle, plateau, dry, or "" (deep water, steep).
func habitat(x: float, z: float) -> String:
	var c := code_at(x, z)
	if c < DRY_BASE:
		# shallow river or lake edge (0.15-0.9 m): waders stand here
		if (c == 1 or c == 2) and depth_at(x, z) >= 0.15 and depth_at(x, z) <= 0.9:
			return "shallows"
		return ""
	var f := flags_at(x, z)
	if f & F_STEEP:
		return ""
	if f & F_SHORE:
		return "shore"
	var b := c - DRY_BASE
	if b in PLATEAU_BIOMES:
		return "plateau"
	if (f & F_OPEN) and (f & F_FLAT):
		return "open"
	if b in JUNGLE_BIOMES:
		return "jungle"
	return "dry"


## want: one habitat, "any_dry", or several joined by "|" (e.g. "shore|shallows").
func matches(x: float, z: float, want: String) -> bool:
	var h := habitat(x, z)
	if want == "any_dry":
		return h != "" and h != "shallows" and not has_flag(x, z, F_TRAIL)
	if want.contains("|"):
		for w: String in want.split("|"):
			if (w == "bank" and _bank(x, z, h)) or w == h:
				return true
		return false
	if want == "bank":
		return _bank(x, z, h)
	return h == want


## Walkable dry ground within 12 m of river or lake water (the river's banks are often too high for "shore").
func _bank(x: float, z: float, h: String) -> bool:
	if h == "" or h == "shallows":
		return false
	for r: float in [4.0, 8.0, 12.0]:
		for k in 8:
			var a := float(k) * TAU / 8.0
			var c := code_at(x + cos(a) * r, z + sin(a) * r)
			if c == 1 or c == 2:
				return true
	return false


func ground_y(x: float, z: float) -> float:
	if terrain_data:
		var h: Variant = terrain_data.call("get_height", Vector3(x, 0.0, z))
		if h != null and not is_nan(float(h)) and float(h) > -1000.0:
			return float(h)
	return 0.0


## A point on a trail at arc length s, and the trail's direction there (flat).
func trail_point(trail: String, s: float) -> Array:
	var t: Dictionary = trails.get(trail, {})
	var pts: Array = t.get("points", [])
	var ss: Array = t.get("s", [])
	if pts.size() < 2:
		return [Vector3.ZERO, Vector3.FORWARD]
	s = clampf(s, 0.0, float(ss[ss.size() - 1]))
	var k := 1
	while k < ss.size() - 1 and float(ss[k]) < s:
		k += 1
	var a := Vector3(pts[k - 1][0], pts[k - 1][1], pts[k - 1][2])
	var b := Vector3(pts[k][0], pts[k][1], pts[k][2])
	var seg := maxf(float(ss[k]) - float(ss[k - 1]), 0.001)
	var f := clampf((s - float(ss[k - 1])) / seg, 0.0, 1.0)
	var d := Vector3(b.x - a.x, 0.0, b.z - a.z)
	return [a.lerp(b, f), d.normalized() if d.length() > 0.001 else Vector3.FORWARD]


func find_camp(id: String) -> Dictionary:
	for c: Dictionary in camps:
		if str(c.get("id", "")) == id:
			return c
	return {}


func find_stretch(id: String) -> Dictionary:
	for s: Dictionary in stretches:
		if str(s.get("id", "")) == id:
			return s
	return {}


func find_zone(id: String) -> Dictionary:
	return zone_by_id.get(id, {})


static func v3(a: Variant) -> Vector3:
	if a is Array and (a as Array).size() >= 3:
		return Vector3(float(a[0]), float(a[1]), float(a[2]))
	return Vector3.ZERO
