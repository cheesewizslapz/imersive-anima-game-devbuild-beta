extends SceneTree
## One initial street placement establishes the test start. All route movement
## thereafter uses the ordinary W/A/D input path and the real player controller.

var held := {}
func _initialize() -> void:
	_run.call_deferred()

func _key(code: Key, down: bool) -> void:
	if held.get(code, false) == down:
		return
	held[code] = down
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = down
	Input.parse_input_event(event)

func _run() -> void:
	var scene: Node = load("res://pilot.tscn").instantiate()
	root.add_child(scene)
	for i in 180:
		await physics_frame
	var opening: Node = scene.find_child("OpeningMQ01", true, false)
	var dialogue: Node = opening.get("dialogue")
	if bool(dialogue.call("busy")):
		_key(KEY_1, true)
		await process_frame
		_key(KEY_1, false)
		for frame in 10: await process_frame
		if bool(dialogue.call("busy")):
			print("INN_ROUTE RESULT FAIL: initial origin prompt did not close")
			quit(1)
			return
	# Use the normal mouse-wheel control to bring the camera closer under the porch.
	for step in 4:
		var wheel := InputEventMouseButton.new()
		wheel.button_index = MOUSE_BUTTON_WHEEL_UP
		wheel.pressed = true
		Input.parse_input_event(wheel)
		await process_frame
	var sites: RefCounted = opening.get("sites")
	var site: Vector3 = sites.call("pos", "SITE_OPEN_INN")
	var bed: Vector3 = sites.call("pos", "OPEN_INN_BED")
	var p: CharacterBody3D = scene.player
	var start := site + Vector3(-8.0, 0.0, -0.15)
	start.y = float(sites.call("ground", start.x, start.z)) + 0.1
	p.global_position = start
	p.velocity = Vector3.ZERO
	p.set("yaw", -PI / 2.0)
	var route := [Vector3(-4.55, 0, -0.15), Vector3(-3.30, 0, -0.15),
		Vector3(-3.20, 0, 3.8), Vector3(-3.60, 0, 5.06),
		Vector3(-0.48, 0, 5.06), Vector3(-2.20, 0, 2.3)]
	var i := 0
	var start_ms := Time.get_ticks_msec()
	var progress_ms := start_ms
	var progress_pos := p.global_position
	var fail := ""
	var capture := OS.get_cmdline_user_args().has("--route-capture")
	if capture:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://evidence/inn_route_motion"))
	while i < route.size() and Time.get_ticks_msec() - start_ms < 40000:
		var target: Vector3 = site + route[i]
		var delta := target - p.global_position
		delta.y = 0
		if delta.length() < (0.42 if i != route.size() - 1 else 0.65):
			print("INN_ROUTE waypoint ", i, " position=", p.global_position - site)
			if capture:
				# Do not keep walking while a screenshot is read back to disk.
				_key(KEY_W, false); _key(KEY_A, false); _key(KEY_D, false)
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://evidence/inn_route_motion/waypoint_%d.png" % i))
			i += 1
			progress_ms = Time.get_ticks_msec()
			progress_pos = p.global_position
			continue
		var desired := atan2(-delta.x, -delta.z)
		var error := wrapf(desired - float(p.get("facing")), -PI, PI)
		_key(KEY_A, error > 0.04)
		_key(KEY_D, error < -0.04)
		_key(KEY_W, absf(error) < 0.5)
		await physics_frame
		if p.global_position.distance_to(progress_pos) >= 0.25:
			progress_ms = Time.get_ticks_msec()
			progress_pos = p.global_position
		elif Time.get_ticks_msec() - progress_ms > 2000:
			fail = "stuck over 2 seconds at waypoint %d, local %s, facing %.2f, velocity %s, floor %s, W %s" % [i, str(p.global_position - site), float(p.get("facing")), str(p.velocity), str(p.is_on_floor()), str(held.get(KEY_W, false))]
			break
	_key(KEY_W, false); _key(KEY_A, false); _key(KEY_D, false)
	var elapsed := (Time.get_ticks_msec() - start_ms) / 1000.0
	if fail.is_empty() and i < route.size():
		fail = "route exceeded 40 seconds"
	if fail.is_empty() and (absf(p.global_position.y - bed.y) > 0.4 or Vector2(p.global_position.x - bed.x, p.global_position.z - bed.z).length() > 1.5):
		fail = "did not reach bed interaction height and range"
	print("INN_ROUTE elapsed=", elapsed, " final=", p.global_position - site, " bed=", bed - site, " failure=", fail)
	print("INN_ROUTE RESULT ", "PASS" if fail.is_empty() else "FAIL")
	quit(0 if fail.is_empty() else 1)
