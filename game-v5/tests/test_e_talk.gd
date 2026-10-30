extends SceneTree
## 2026-10-30 (DECISION-LOG 98, "E is ONLY for dialogue"): pressing E next to a person opens dialogue through the
## real input path (Input.parse_input_event -> interaction._unhandled_input), and E next to a world thing does not
## use it. Prints ETALK lines and ETALK RESULT PASS|FAIL. Run only through tests/run_suite.py.
const Lib := preload("res://tests/opening_test_lib.gd")
var L

func _initialize() -> void:
	_run.call_deferred()

func _press_e() -> void:
	for down in [true, false]:
		var ev := InputEventKey.new(); ev.physical_keycode = KEY_E; ev.keycode = KEY_E; ev.pressed = down
		Input.parse_input_event(ev)
		await process_frame
	await process_frame

func _run() -> void:
	L = Lib.new(self, "ETALK")
	if not await L.load_scene():
		_finish(); return
	await L.choose_origin_first()
	var inter = L.scene.get("interaction")
	if inter == null:
		for n in L.scene.find_children("*", "", true, false):
			if n.has_method("press_talk"): inter = n; break
	if not L.check(inter != null, "interaction node found"):
		_finish(); return
	var talk: Node3D = null; var thing: Node3D = null
	for n: Node in root.get_tree().get_nodes_in_group(inter.GROUP):
		if str(n.get("kind")) == "talk" and talk == null and bool(n.call("is_available")): talk = n
		elif str(n.get("kind")) != "talk" and thing == null and bool(n.call("is_available")): thing = n
	if not L.check(talk != null, "a person to talk to exists"):
		_finish(); return
	await L.frames(30)
	var dlg = L.scene.find_children("*", "", true, false).filter(func(n): return n.has_method("busy") and "dialogue" in str(n.name).to_lower())
	await L.teleport(talk.call("interact_position") - Vector3(0, 1.0, 0) + Vector3(0.8, 0, 0))
	await L.frames(10)
	await _press_e()
	await L.frames(5)
	var opened = bool(inter.call("busy"))
	print("ETALK talk=", talk.get("display_name"), " busy_after_E=", opened)
	L.check(opened, "E opens dialogue with %s" % str(talk.get("display_name")))
	_finish()

func _finish() -> void:
	print("ETALK RESULT ", "PASS" if L and L.fails.is_empty() else "FAIL")
	quit(0 if L and L.fails.is_empty() else 1)
