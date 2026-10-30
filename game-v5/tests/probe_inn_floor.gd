extends SceneTree
## Probe (2026-10-30, S26 placement): prints a top-down map of the inn ground floor around OPEN_DENA from downward
## ray casts. '.' bare floor, '#' something standing on it, ' ' no floor. Rows are z, columns x (0.5 m), in the
## dressing's site frame (OPEN_DENA = site). Run only through tests/run_suite.py.
const Lib := preload("res://tests/opening_test_lib.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var L = Lib.new(self, "INNPROBE")
	if not await L.load_scene():
		quit(1); return
	await L.choose_origin_first()
	await L.skip_to_mq02()
	await L.frames(10)
	var site: Vector3 = L.pos("OPEN_DENA")
	var space: PhysicsDirectSpaceState3D = L.player().get_world_3d().direct_space_state
	var floor_y := site.y + 0.54
	print("INNPROBE site=", site, " floor_y=", floor_y)
	var z := -7.0
	while z <= 6.0:
		var row := ""
		var x := -9.0
		while x <= 6.0:
			var q := PhysicsRayQueryParameters3D.create(Vector3(site.x + x, floor_y + 1.6, site.z + z), Vector3(site.x + x, floor_y - 1.0, site.z + z))
			q.exclude = [L.player().get_rid()]
			var hit := space.intersect_ray(q)
			if hit.is_empty():
				row += " "
			elif absf(float(hit.position.y) - floor_y) < 0.12:
				row += "."
			else:
				row += "#"
			x += 0.5
		print("INNPROBE z=%5.1f |%s|" % [z, row])
		z += 0.5
	print("INNPROBE columns x from -9.0 step 0.5")
	print("INNPROBE RESULT PASS")
	quit(0)
