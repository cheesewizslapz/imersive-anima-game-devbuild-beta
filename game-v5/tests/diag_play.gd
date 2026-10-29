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
	print("PLAY fails: ", fails)
	print("PLAY RESULT PASS" if fails.is_empty() else "PLAY RESULT FAIL")
	quit(0 if fails.is_empty() else 1)
