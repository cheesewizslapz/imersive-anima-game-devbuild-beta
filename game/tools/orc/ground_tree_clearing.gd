extends SceneTree
## Remove the v3 raised clearing while keeping its walk-in chamber usable.
## Writes a candidate outside the game; install only after checking the output.
const SRC := "res://world_data/region_data/"
const OUT := "C:/LocalStudio/GameEngine/_terrain_work/codex-tree-check/grounded-terrain/"
const CENTER := Vector2(-1859.0, -1220.0)
## Median of 32 surrounding-ground samples at radius 850 m, October 16.
const GROUND := 293.24
const INNER := 350.0
const OUTER := 900.0

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	var forward := Vector2(sin(deg_to_rad(76.8)), cos(deg_to_rad(76.8)))
	var side := Vector2(-forward.y, forward.x)
	var failures := 0
	for iz in range(-3, 0):
		for ix in range(-3, 0):
			var name := "terrain3d%03d%03d.res" % [ix, iz]
			var region := ResourceLoader.load(SRC + name, "", ResourceLoader.CACHE_MODE_IGNORE) as Terrain3DRegion
			if region == null:
				failures += 1
				continue
			region.set_location(Vector2i(ix, iz))
			var img := region.get_height_map()
			var changed := 0
			var max_cut := 0.0
			var lo := INF
			var hi := -INF
			for z in img.get_height():
				for x in img.get_width():
					var old := img.get_pixel(x, z).r
					var h := old
					var q := Vector2(ix * 1024 + x + 0.5, iz * 1024 + z + 0.5) - CENTER
					var radius := q.length()
					if radius < OUTER:
						var weight := 1.0 - smoothstep(INNER, OUTER, radius)
						# Small ground relief breaks up the apron; it fades out inside the chamber.
						var relief := (sin(q.x * 0.013 + q.y * 0.004) + sin(q.y * 0.019)) * 1.1 * smoothstep(INNER, 480.0, radius)
						h = minf(old, lerpf(old, GROUND + relief, weight))
						var u := q.dot(forward)
						var v := absf(q.dot(side))
						if u > 0.0 and u < 800.0:
							var path_weight := (1.0 - smoothstep(80.0, 150.0, v)) * (1.0 - smoothstep(720.0, 800.0, u))
							h = minf(h, lerpf(old, GROUND, path_weight))
					if old - h > 0.001:
						img.set_pixel(x, z, Color(h, 0, 0, 1))
						changed += 1
						max_cut = maxf(max_cut, old - h)
					lo = minf(lo, h)
					hi = maxf(hi, h)
			if changed > 0:
				region.set_height_map(img)
				region.set_height_range(Vector2(lo, hi))
				region.set_modified(true)
				var result := region.save(OUT + name, false)
				if result != OK: failures += 1
				print("GROUND ", name, " pixels=", changed, " max_cut=", max_cut, " save=", error_string(result))
	print("GROUND RESULT ", "PASS" if failures == 0 else "FAIL")
	quit(failures)
