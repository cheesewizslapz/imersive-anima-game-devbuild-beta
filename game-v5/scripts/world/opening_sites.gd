extends RefCounted
## Opening site roots and markers (first-playable S2, 2026-10-29).
## Site roots: canon 44:121-129 candidate offsets from R01 for HOME, TRAIL and CAMP; ROAD, ESCORT, TOWN and INN use the
## surveyed local positions already in data/pilot.json future_scene_exclusions (terrain fit 2026-10-18), because 44
## calls its offsets drawing-board candidates and the pilot file is the fitted version. PROVISIONAL.
## Markers: the 30 objects of canon 55:108-139, local XYZ to their site root. Height: the ground (pilot.height_at) plus
## the marker's own y; inside the homestead (|x| < 5.9, |z| < 4.4 at HOME) the floor height is used instead.
## The current terrain covers local -140..180 m; ROAD/ESCORT/TOWN/INN sit past it, so their heights are only the
## clamped edge until S3's road strip exists (S3 re-places them).

const SITES := {
	"SITE_OPEN_HOME": Vector3(0, 0, 0),
	"SITE_OPEN_TRAIL": Vector3(55, 0, 45),
	"SITE_OPEN_CAMP": Vector3(120, 0, 100),
	"SITE_OPEN_ROAD": Vector3(260, 0, 210),
	"SITE_OPEN_ESCORT": Vector3(355, 0, 285),
	"SITE_OPEN_TOWN": Vector3(432, 0, 288),
	"SITE_OPEN_INN": Vector3(472, 0, 284),
}

const MARKERS := {
	"OPEN_PACK": ["SITE_OPEN_HOME", Vector3(2, 0, 1)],
	"OPEN_KEEPSAKE_SHELF": ["SITE_OPEN_HOME", Vector3(-2, 0, 1)],
	"OPEN_HOME_TABLE": ["SITE_OPEN_HOME", Vector3(0, 0, -2)],
	"OPEN_HOME_GATE": ["SITE_OPEN_HOME", Vector3(0, 0, 8)],
	"OPEN_CAMP_WATER": ["SITE_OPEN_TRAIL", Vector3(-4, 0, 0)],
	"OPEN_CAMP_SHELTER": ["SITE_OPEN_TRAIL", Vector3(4, 0, 0)],
	"OPEN_CAMP_FIRE": ["SITE_OPEN_CAMP", Vector3(0, 0, 0)],
	"OPEN_CAMP_SUPPLIES": ["SITE_OPEN_CAMP", Vector3(-2, 0, 1)],
	"OPEN_CLASH_SAFE": ["SITE_OPEN_CAMP", Vector3(12, 0, -6)],
	"OPEN_DEBRIS_A": ["SITE_OPEN_CAMP", Vector3(-9, 0, -3)],
	"OPEN_DEBRIS_B": ["SITE_OPEN_CAMP", Vector3(4, 0, 10)],
	"OPEN_DEBRIS_C": ["SITE_OPEN_CAMP", Vector3(-4, 0, 13)],
	"OPEN_FINAL_IMPACT": ["SITE_OPEN_CAMP", Vector3(-12, 0, 16)],
	"OPEN_WAGON": ["SITE_OPEN_ROAD", Vector3(-9, 0, -8)],
	"OPEN_BARTLE": ["SITE_OPEN_ROAD", Vector3(-8, 0, -7)],
	"OPEN_PACK_ANIMAL": ["SITE_OPEN_ROAD", Vector3(-12, 0, -8)],
	"OPEN_SCAVENGER_A": ["SITE_OPEN_ROAD", Vector3(8, 0, 4)],
	"OPEN_SCAVENGER_B": ["SITE_OPEN_ROAD", Vector3(11, 0, 1)],
	"OPEN_SCAVENGER_C": ["SITE_OPEN_ROAD", Vector3(10, 0, 8)],
	"OPEN_CARGO_A": ["SITE_OPEN_ROAD", Vector3(2, 0, 0)],
	"OPEN_CARGO_B": ["SITE_OPEN_ROAD", Vector3(5, 0, -2)],
	"OPEN_CARGO_C": ["SITE_OPEN_ROAD", Vector3(6, 0, 3)],
	"OPEN_WAGON_BAY_A": ["SITE_OPEN_ESCORT", Vector3(-12, 0, -8)],
	"OPEN_WAGON_BAY_B": ["SITE_OPEN_ESCORT", Vector3(95, -24.87, 64)],
	"OPEN_KETTA": ["SITE_OPEN_TOWN", Vector3(-3, 0, 2)],
	"OPEN_ELDA": ["SITE_OPEN_TOWN", Vector3(4, 0, 3)],
	"OPEN_PUBLIC_BENCH": ["SITE_OPEN_TOWN", Vector3(7, 0, -3)],
	"OPEN_DENA": ["SITE_OPEN_INN", Vector3(0, 0, 0)],
	"OPEN_INN_TABLE": ["SITE_OPEN_INN", Vector3(3, 0, 2)],
	"OPEN_INN_BED": ["SITE_OPEN_INN", Vector3(-3, 3, 2)],
}

## Clash safe box (55:116): 4 by 3 by 4 m, centred on OPEN_CLASH_SAFE (base on the ground).
const SAFE_BOX := Vector3(4, 3, 4)
const HOUSE_HALF := Vector2(5.9, 4.4)

## S3: the inn floor (local to SITE_OPEN_INN): footprint x -7..7, z -6..7; markers of the inn sit on its floor.
const INN_X := Vector2(-7.0, 7.0)
const INN_Z := Vector2(-6.0, 7.0)

var host: Node = null
var roots: Dictionary = {}     ## site id -> Node3D
var markers: Dictionary = {}   ## marker id -> Marker3D
var strip: RefCounted = null   ## S3 standin_road_strip.gd (ground past the pilot patch), or null
var inn_floor_y: float = NAN   ## S3: finished floor of the STANDIN inn (highest ground under it + 0.15)


func ground(x: float, z: float) -> float:
	if strip != null and bool(strip.call("owns", x, z)):
		return float(strip.call("height_at", x, z))
	var h: float = host.call("height_at", x, z) if host != null and host.has_method("height_at") else 0.0
	if absf(x) < HOUSE_HALF.x and absf(z) < HOUSE_HALF.y and host != null and host.get("floor_y") != null:
		h = maxf(h, float(host.get("floor_y")) + 0.08)
	return h


## Builds the 7 roots and the 30 markers under parent. Returns self.
func build(p_host: Node, parent: Node3D) -> RefCounted:
	host = p_host
	var holder := Node3D.new()
	holder.name = "OpeningSites"
	parent.add_child(holder)
	for sid: String in SITES:
		var r := Node3D.new()
		r.name = sid
		var p: Vector3 = SITES[sid]
		r.position = Vector3(p.x, ground(p.x, p.z) + p.y, p.z)
		holder.add_child(r)
		roots[sid] = r
	for mid: String in MARKERS:
		var m := Marker3D.new()
		m.name = mid
		var w := world_xz(mid)
		# A negative canon y (bay B, -24.87: the downhill grade from the ESCORT root) is a height difference the
		# ground already holds, so markers snap to the ground and only a positive y (the inn's upper room) is added.
		m.position = Vector3(w.x, ground(w.x, w.y) + maxf(float((MARKERS[mid][1] as Vector3).y), 0.0), w.y)
		holder.add_child(m)
		markers[mid] = m
	return self


## S3: use the road strip for the ground past the pilot patch, then put every root and marker back on the ground
## (only ROAD/ESCORT/TOWN/INN move: HOME/TRAIL/CAMP are on the pilot patch, where the strip owns nothing).
func set_strip(p_strip: RefCounted) -> void:
	strip = p_strip
	var inn: Vector3 = SITES["SITE_OPEN_INN"]
	var top := -INF
	for x: int in range(int(INN_X.x), int(INN_X.y) + 1):
		for z: int in range(int(INN_Z.x), int(INN_Z.y) + 1):
			top = maxf(top, ground(inn.x + x, inn.z + z))
	inn_floor_y = top + 0.15
	for sid: String in SITES:
		var p: Vector3 = SITES[sid]
		(roots[sid] as Node3D).position = Vector3(p.x, inn_floor_y if sid == "SITE_OPEN_INN" else ground(p.x, p.z) + p.y, p.z)
	for mid: String in MARKERS:
		var w := world_xz(mid)
		var y := ground(w.x, w.y)
		if str(MARKERS[mid][0]) == "SITE_OPEN_INN":
			y = inn_floor_y
		(markers[mid] as Node3D).position = Vector3(w.x, y + maxf(float((MARKERS[mid][1] as Vector3).y), 0.0), w.y)


func world_xz(mid: String) -> Vector2:
	var row: Array = MARKERS[mid]
	var site: Vector3 = SITES[str(row[0])]
	var loc: Vector3 = row[1]
	return Vector2(site.x + loc.x, site.z + loc.z)


func pos(id: String) -> Vector3:
	if markers.has(id):
		return (markers[id] as Node3D).position
	if roots.has(id):
		return (roots[id] as Node3D).position
	return Vector3.ZERO


## True when p is inside the clash safe box.
func in_safe_box(p: Vector3) -> bool:
	var c := pos("OPEN_CLASH_SAFE")
	var d := p - c
	return absf(d.x) <= SAFE_BOX.x * 0.5 and absf(d.z) <= SAFE_BOX.z * 0.5 and d.y >= -0.5 and d.y <= SAFE_BOX.y
