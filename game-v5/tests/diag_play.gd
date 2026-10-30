extends SceneTree
## Diagnostic play (2026-10-29, Tyler: "you can't do anything"; rewritten for click controls the same day).
## Starts the opening like Start-Game.cmd on a FRESH save and plays OPEN01 -> OPEN05 the way a person does:
## real mouse clicks at the target's screen position (left click), real key presses (1 for a choice, Space / E to
## continue lines, W held to walk out of the gate). The only shortcut: the player is placed next to each target
## (walking inside the house is tested by the gate walk at the end). FAILS if a beat does not advance.
## Logs what is on screen (objective, hint line, cursor hint, controls strip, markers, dialogue) and saves screenshots
## evidence/diag_play_NN_*.png. Isolated save folder (run through run_suite.py).
var n := 0
var scene: Node = null
var opening: Node = null
var fails: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _shot(tag: String) -> void:
	await RenderingServer.frame_post_draw
	n += 1
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://evidence/diag_play_%02d_%s.png" % [n, tag]))


func _wait(s: float) -> void:
	var t := Time.get_ticks_msec() + int(s * 1000)
	while Time.get_ticks_msec() < t:
		await process_frame


func _key(code: Key, hold: float = 0.0) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.keycode = code
	e.pressed = true
	Input.parse_input_event(e)
	await process_frame
	if hold > 0.0:
		await _wait(hold)
	var r := e.duplicate() as InputEventKey
	r.pressed = false
	Input.parse_input_event(r)
	await process_frame


func _click(at: Vector2) -> void:
	for down: bool in [true, false]:
		var m := InputEventMouseButton.new()
		m.button_index = MOUSE_BUTTON_LEFT
		m.position = at
		m.global_position = at
		m.pressed = down
		Input.parse_input_event(m)
		await process_frame


func _beat() -> String:
	return str(opening.call("beat")) if opening != null else "?"


func _dialogue() -> Node:
	return opening.get("dialogue") if opening != null else null


func _state(tag: String) -> void:
	var it: Node = opening.get("interaction")
	var d := _dialogue()
	var strip: Label = it.get("controls_label")
	var hint: Label = it.get("hint_label")
	var cur: Label = it.get("cursor_label")
	var mk := 0
	for m: Variant in opening.get("markers"):
		if (m as Node3D).visible:
			mk += 1
	print("PLAY [%s] beat=%s mouse_mode=%d busy=%s dialogue='%s' hint='%s' cursor='%s' strip_visible=%s markers=%d objective='%s'" % [
		tag, _beat(), Input.mouse_mode, str(d.call("busy")), str(d.call("current_text")).left(90), hint.text if hint else "-",
		cur.text.replace("\n", " ") if cur and cur.visible else "", str(strip.visible) if strip else "-", mk,
		str((opening.get("quest").call("tracker") as Dictionary).get("text", "")).left(70)])
	var pn: Control = d.get("panel")
	if pn != null:
		var bx: Control = pn.get("box")
		print("PLAY   panel visible=%s in_tree_visible=%s rect=%s box_rect=%s box_vis=%s parent=%s layer_vis=%s modulate=%s" % [pn.visible, pn.is_visible_in_tree(), pn.get_global_rect(), bx.get_global_rect() if bx else "-", bx.is_visible_in_tree() if bx else "-", pn.get_parent().name, (pn.get_parent() as CanvasLayer).visible if pn.get_parent() is CanvasLayer else "-", pn.modulate])


## Answers whatever is open: choice prompts with key 1 (or the given key), lines with Space, up to `limit` presses.
func _clear_dialogue(choice: Key = KEY_1, limit: int = 20) -> void:
	var d := _dialogue()
	for i: int in limit:
		if not bool(d.call("busy")):
			return
		var kind := str((d.get("session") as Dictionary).get("kind", ""))
		await _key(choice if kind == "prompt" else KEY_SPACE)
		await _wait(0.25)


## Stands next to a target, clicks it on screen, returns true if the click hit it.
func _click_target(id: String, tag: String) -> bool:
	var it: Node3D = null
	for x: Node in get_root().get_tree().get_nodes_in_group(&"campaign_interactable"):
		if str(x.get("id")) == id:
			it = x
	if it == null:
		fails.append("no interactable " + id)
		return false
	var p: Node3D = scene.player
	var to := it.global_position
	var stand := to + (Vector3(0, 0, 1.8) if to.z < 4.0 else Vector3(0, 0, -1.8))
	stand.y = float(opening.get("sites").call("ground", stand.x, stand.z)) + 0.1
	p.global_position = stand
	p.velocity = Vector3.ZERO
	p.set("yaw", atan2(stand.x - to.x, stand.z - to.z))   # camera behind the player, looking at the target
	await _wait(0.8)
	var cam: Camera3D = p.get("camera")
	var aim := it.global_position + Vector3(0, 1.05 if bool(it.get("chest")) else 0.45, 0)
	var at := cam.unproject_position(aim)
	Input.warp_mouse(at)
	await _wait(0.3)
	_state("hover " + id)
	await _shot("hover_" + id)
	var was := _beat()
	await _click(at)
	await _wait(0.6)
	_state("clicked " + id)
	await _shot("clicked_" + id)
	var hit := bool(_dialogue().call("busy")) or _beat() != was
	if not hit:
		fails.append("click on %s did nothing (beat %s)" % [id, was])
	return hit


func _expect(beat: String, why: String) -> void:
	if _beat() != beat:
		fails.append("%s: expected %s, at %s" % [why, beat, _beat()])
		print("PLAY FAIL ", fails[-1])


func _run() -> void:
	scene = load("res://pilot.tscn").instantiate()
	root.add_child(scene)
	await _wait(8.0)
	opening = scene.find_child("OpeningMQ01", true, false)
	_state("start")
	await _shot("start")
	# Fresh save: the stand-in origin prompt comes first. Answer it with key 1.
	if str(_dialogue().call("origin")) == "":
		await _clear_dialogue(KEY_1, 2)
	await _wait(1.0)
	_state("after origin")
	await _shot("after_origin")
	# OPEN01: click a family member and go through breakfast with Space.
	if await _click_target("ROLE_PARENT_A", "family"):
		await _clear_dialogue()
	_expect("OPEN02", "breakfast")
	# OPEN02: click the pack (it packs the kit; a line follows).
	if await _click_target("OPEN_PACK", "pack"):
		await _clear_dialogue()
	_expect("OPEN03", "pack")
	# OPEN03: click the shelf, choose 3 (the family token).
	if await _click_target("OPEN_KEEPSAKE_SHELF", "shelf"):
		await _clear_dialogue(KEY_3)
	_expect("OPEN04", "keepsake")
	# OPEN04: walk out of the garden gate holding W (no teleport across the line).
	var p: Node3D = scene.player
	p.global_position = Vector3(0, float(opening.get("sites").call("ground", 0.0, 5.0)) + 0.1, 5.0)
	p.set("yaw", PI)
	await _wait(0.5)
	await _key(KEY_W, 2.5)
	await _wait(0.5)
	_state("after gate walk z=%.1f" % p.global_position.z)
	await _shot("after_gate")
	_expect("OPEN05", "gate")
	# Movement port (v4.3 controller): Space jumps (and once more in the air); a left drag turns the camera only.
	await _wait(0.5)
	p.set("cam_off", 1.45)   # side view of the jump for the pictures
	await _wait(0.3)
	var y0 := p.global_position.y
	await _key(KEY_SPACE)
	var top := y0
	var t0 := Time.get_ticks_msec()
	var air_ms := 0
	for i: int in 120:
		await physics_frame
		top = maxf(top, p.global_position.y)
		if i == 12:
			await _shot("jump_air")
		if i > 3 and p.is_on_floor() and air_ms == 0:
			air_ms = Time.get_ticks_msec() - t0
			await physics_frame
			await physics_frame
			await _shot("jump_land")
	print("PLAY jump rise=%.2f m air=%.2f s" % [top - y0, air_ms / 1000.0])
	p.set("cam_off", 0.0)
	if top - y0 < 0.5:
		fails.append("Space did not jump (rise %.2f m)" % (top - y0))
	await _wait(1.0)
	# Feet must not slide: while running, the clip and its playback speed follow the real speed.
	var e := InputEventKey.new(); e.physical_keycode = KEY_W; e.keycode = KEY_W; e.pressed = true
	Input.parse_input_event(e)
	await _wait(0.8)
	# Codex #36 finding 4: measure the planted foot in the WORLD (not the formula). While running steadily, a foot near
	# its lowest point should stay put; its horizontal world speed there, against the body speed, is the slide.
	var rig: Skeleton3D = p.get("rig")
	var feet := [rig.find_bone("LeftFoot"), rig.find_bone("RightFoot")]
	var samples: Array = []   # [foot y, foot xz position, time] per foot per physics frame
	for k: int in 2:
		samples.append([])
	var tstart := Time.get_ticks_msec()
	for f: int in 90:
		await physics_frame
		for k: int in 2:
			var wp: Vector3 = rig.global_transform * rig.get_bone_global_pose(feet[k]).origin
			samples[k].append([wp.y, Vector2(wp.x, wp.z), Time.get_ticks_msec() - tstart])
	var planted: Array = []
	for k: int in 2:
		var ys: Array = samples[k].map(func(x: Array) -> float: return x[0])
		var low: float = ys.min()
		for i: int in range(1, samples[k].size()):
			var a0: Array = samples[k][i - 1]
			var a1: Array = samples[k][i]
			var dt := maxf((a1[2] - a0[2]) / 1000.0, 0.001)
			if a0[0] - low < 0.03 and a1[0] - low < 0.03:
				planted.append((a1[1] - a0[1]).length() / dt)
	planted.sort()
	var plant_speed: float = planted[planted.size() / 2] if not planted.is_empty() else -1.0
	var an: AnimationPlayer = p.get("animator")
	var v := Vector2(p.velocity.x, p.velocity.z).length()
	var clip := str(an.current_animation)
	var shown: float = an.speed_scale * float((p.get("STRIDE") as Dictionary).get(clip, 0.0))
	print("PLAY run speed=%.2f clip=%s rate=%.2f (formula check only, not a slide measurement)" % [v, clip, an.speed_scale])
	await _shot("running")
	var r2 := e.duplicate() as InputEventKey; r2.pressed = false
	Input.parse_input_event(r2)
	if p.get("p0_body") != null:
		# P0 code walk (Oct 8-9): the legs are driven from the real speed every frame, no clip; check it is running
		var pb: Node = p.get("p0_body")
		print("PLAY p0 body amount=%.2f (speed %.2f)" % [float(pb.get("_amount")), v])
		if float(pb.get("_amount")) < 0.8:
			fails.append("P0 walk not following the speed (amount %.2f)" % float(pb.get("_amount")))
	print("PLAY planted foot world speed=%.2f m/s while the body runs %.2f m/s (slide %.0f%%; 0%% = foot fixed to the ground)" % [plant_speed, v, 100.0 * plant_speed / maxf(v, 0.01)])
	# REPORT ONLY (2026-10-29): two runs of the same build gave 34 % and 48 % (real-time frames, and the 3 cm "planted"
	# band catches heel-toe roll), so it cannot pass or fail a build. Both say the feet slide by a third or more.
	if plant_speed < 0.0:
		fails.append("planted foot could not be measured")
	await _wait(0.8)
	var off0: float = p.get("cam_off")
	var c := Vector2(800, 300)
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT; down.position = c; down.pressed = true
	Input.parse_input_event(down); await process_frame
	for i: int in 10:
		var mm := InputEventMouseMotion.new(); mm.position = c + Vector2(10 * (i + 1), 0); mm.relative = Vector2(10, 0)
		mm.button_mask = MOUSE_BUTTON_MASK_LEFT
		Input.parse_input_event(mm); await process_frame
	var up := down.duplicate() as InputEventMouseButton; up.pressed = false; up.position = c + Vector2(100, 0)
	Input.parse_input_event(up); await process_frame
	await _wait(0.2)
	print("PLAY left drag cam_off %.2f -> %.2f mouse_mode=%d" % [off0, float(p.get("cam_off")), Input.mouse_mode])
	if absf(float(p.get("cam_off")) - off0) < 0.1:
		fails.append("left drag did not orbit the camera")
	if Input.mouse_mode != Input.MOUSE_MODE_VISIBLE:
		fails.append("cursor not freed after the drag")
	# Tyler's play: stuck at the inn (no jump, ramp lip). Walk up the stair from its foot holding W.
	var inn: Vector3 = opening.get("sites").call("pos", "SITE_OPEN_INN")
	var floor_y: float = float(opening.get("sites").get("inn_floor_y"))
	p.global_position = Vector3(inn.x + 6.3, floor_y + 0.15, inn.z - 4.6)
	p.velocity = Vector3.ZERO
	p.set("yaw", PI * 0.5)   # facing -x, up the ramp
	await _wait(0.6)
	await _key(KEY_W, 3.2)
	await _wait(0.4)
	var rise := p.global_position.y - floor_y
	print("PLAY inn stair: rise=%.2f m at local x=%.1f" % [rise, p.global_position.x - inn.x])
	await _shot("inn_stair")
	if rise < 2.8:
		fails.append("inn stair not climbable (rise %.2f m)" % rise)
	print("PLAY fails: ", fails)
	print("PLAY RESULT PASS" if fails.is_empty() else "PLAY RESULT FAIL")
	quit(0 if fails.is_empty() else 1)
