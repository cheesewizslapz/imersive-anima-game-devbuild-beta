extends Node
## World Tree clearing (world-build, Oct 14, 2026; Tyler approved "a simple level clearing, no 290 m plateau").
## Heights only, near the tree; the colour and control maps are kept. Two jobs:
##  1. inside the trunk: the hill (about 332 m) came up through the walk-in tunnel and the chamber (floor 316.7 m),
##     so under the chamber (r < 350 m) and along the tunnel the ground is set to 0.1 m under the floor (the tree's
##     floor has no collision of its own, so this ground is what you walk on; v10h, Oct 14 late);
##  2. in front of the entrance: a flat terrace (80 m deep, 200 m wide; the land falls away beyond it) at the floor height, blended into the land
##     over 60 m, so the roads arrive level with the doorway.
## Reads the installed regions, writes the changed ones to an outside folder; the caller backs up and copies.
const SRC := "res://world_data/region_data/"
const OUT := "C:/LocalStudio/GameEngine/_terrain_work/v10h/res/"
const NAMES := ["terrain3d-02-02", "terrain3d-01-02", "terrain3d-02-01", "terrain3d-01-01", "terrain3d-03-02", "terrain3d-03-01"]
const C := Vector2(-1859.0, -1220.0)        # tree centre
const YAW := 76.8                           # the tree prop's yaw (entrance faces glTF +Z)
const FLOOR := 316.72                       # tunnel and chamber floor: prop y (ground 332.72 - sink 10) + local -6
const INSIDE_H := 316.6   # 0.1 m under the tunnel floor: the floor mesh has no collision, the land is what you walk on
const PLAZA_H := 316.4
const MOUTH_U := 640.0
const PLAZA_DEPTH := 80.0
const PLAZA_HALF := 100.0
const BLEND := 60.0


func _ready() -> void:
	var d := Vector2(sin(deg_to_rad(YAW)), cos(deg_to_rad(YAW)))
	var p := Vector2(-d.y, d.x)
	DirAccess.make_dir_recursive_absolute(OUT)
	var bad := 0
	for nm: String in NAMES:
		var r: Terrain3DRegion = ResourceLoader.load(SRC + nm + ".res", "", ResourceLoader.CACHE_MODE_IGNORE)
		if r == null:
			print("CLEAR BAD ", nm); bad += 1; continue
		var loc: Vector2i = r.get_location()
		if loc.x == 2147483647:
			var sx := nm.substr(9, 3); var sz := nm.substr(12, 3)
			loc = Vector2i(int(sx.substr(1)) * (-1 if sx[0] == "-" else 1), int(sz.substr(1)) * (-1 if sz[0] == "-" else 1))
			r.set_location(loc)
		var img: Image = r.get_height_map()
		var w := img.get_width()
		var changed := 0
		var lo := INF
		var hi := -INF
		for z: int in w:
			for x: int in w:
				var q := Vector2(float(loc.x * 1024 + x) + 0.5, float(loc.y * 1024 + z) + 0.5) - C
				var u := q.dot(d)
				var v := q.dot(p)
				var h := img.get_pixel(x, z).r
				var nh := h
				# 1. inside the trunk: under the chamber and along the tunnel
				if q.length() < 350.0 or (absf(v) < 85.0 and u > -20.0 and u < MOUTH_U + 20.0):
					nh = INSIDE_H
				# 2. the plaza in front of the doorway
				if u > MOUTH_U - 40.0:
					var du := maxf(maxf((MOUTH_U - 20.0) - u, u - (MOUTH_U + PLAZA_DEPTH)), 0.0)
					var dv := maxf(absf(v) - PLAZA_HALF, 0.0)
					var dd := Vector2(du, dv).length()
					if dd < BLEND:
						var t := dd / BLEND
						var k := 1.0 - t * t * (3.0 - 2.0 * t)
						nh = lerpf(nh, PLAZA_H, k)
				if absf(nh - h) > 0.001:
					img.set_pixel(x, z, Color(nh, 0, 0, 1))
					changed += 1
				lo = minf(lo, nh)
				hi = maxf(hi, nh)
		if changed == 0:
			print("CLEAR ", nm, " untouched")
			continue
		r.set_height_map(img)
		if r.has_method("set_height_range"):
			r.set_height_range(Vector2(lo, hi))
		if r.has_method("set_modified"): r.set_modified(true)
		var err := r.save(OUT + nm + ".res", false)
		print("CLEAR ", nm, " changed ", changed, " px, range ", Vector2(lo, hi), " save ", error_string(err))
		if err != OK: bad += 1
	print("CLEAR RESULT ", "OK" if bad == 0 else "FAILED")
	get_tree().quit()
