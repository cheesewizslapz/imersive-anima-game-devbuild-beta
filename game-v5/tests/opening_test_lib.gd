extends RefCounted
## Shared steps for the opening tests (first-playable S2, 2026-10-29). Each step drives the REAL scene: it moves the
## player next to a stand-in, lets physics settle, then presses Use through the Interaction driver (the same path as
## the E key, including the 3 m range check), and answers the dialogue panel through DialogueRunner.

var tree: SceneTree
var scene: Node
var op: Node                 ## OpeningMQ01
var fails: PackedStringArray = PackedStringArray()
var prefix: String = "OPENING"


func _init(p_tree: SceneTree, p_prefix: String) -> void:
	tree = p_tree
	prefix = p_prefix
	# 2026-10-30 (Tyler kept seeing test windows replaying the chop): Windows clamps --position to the screen, so
	# move the window far off every monitor after it opens. run_suite.py sets ANIMA_OFFSCREEN for windowed jobs.
	if OS.get_environment("ANIMA_OFFSCREEN") == "1" and DisplayServer.get_name() != "headless":
		DisplayServer.window_set_position(Vector2i(-30000, -30000))
		print(prefix, " window moved off-screen to ", DisplayServer.window_get_position())


func check(ok: bool, what: String) -> bool:
	if not ok:
		fails.append(what)
		print(prefix, " FAIL ", what)
	return ok


func frames(n: int) -> void:
	for i: int in n:
		await tree.physics_frame


func load_scene() -> bool:
	var packed: PackedScene = load("res://pilot.tscn")
	scene = packed.instantiate()
	tree.root.add_child(scene)
	await frames(6)
	op = scene.get_node_or_null("OpeningMQ01")
	return check(op != null and bool(op.get("active")), "OpeningMQ01 built and active")


func unload_scene() -> void:
	if scene != null:
		scene.queue_free()
		scene = null
		op = null
	await frames(4)


func campaign() -> Node:
	return op.get("campaign")


func quest() -> Node:
	return op.get("quest")


func dialogue() -> Node:
	return op.get("dialogue")


func beat() -> String:
	return str(quest().call("active_beat"))


func player() -> Node3D:
	return scene.get("player")


func teleport(at: Vector3) -> void:
	var p := player()
	p.global_position = at + Vector3(0, 0.15, 0)
	p.velocity = Vector3.ZERO
	await frames(3)


func pos(id: String) -> Vector3:
	return op.get("sites").call("pos", id)


## Stands 1.2 m from target id (marker, or a family member) and presses Use. True when something took the press.
func use_at(id: String) -> bool:
	var at: Vector3
	var npcs: Dictionary = op.get("npcs")
	var op_b: Node = scene.get_node_or_null("OpeningMQ02")   # S3 people (Bartle, Ketta, Elda, Dena)
	if not npcs.has(id) and op_b != null and (op_b.get("npcs") as Dictionary).has(id):
		npcs = op_b.get("npcs")
	if npcs.has(id):
		at = (npcs[id] as Node3D).global_position + Vector3(0, 0, 1.2)
	else:
		at = pos(id) + Vector3(1.2, 0, 0)
	await teleport(at)
	var took := bool(op.get("interaction").call("press_use"))
	check(took, "Use at %s was taken (beat %s)" % [id, beat()])
	await frames(1)
	return took


func busy() -> bool:
	return bool(dialogue().call("busy"))


## Continues lines until the panel closes or a prompt shows (at most n).
func advance_all(n: int = 12) -> void:
	for i: int in n:
		if not busy() or str(dialogue().get("session").get("kind", "")) == "prompt":
			return
		dialogue().call("advance")
		await frames(1)


func prompt_ids() -> Array:
	var s: Dictionary = dialogue().get("session")
	var out: Array = []
	if str(s.get("kind", "")) == "prompt":
		for o: Variant in s.options:
			out.append(str(o.id))
	return out


func choose(id: String) -> bool:
	var ok := check(prompt_ids().has(id), "prompt offers %s (has %s)" % [id, str(prompt_ids())])
	if ok:
		dialogue().call("choose", id)
	await frames(1)
	return ok


func choose_origin_first() -> String:
	var ids := prompt_ids()
	check(not ids.is_empty(), "origin prompt open on a fresh profile")
	if ids.is_empty():
		return ""
	await choose(str(ids[0]))
	return str(ids[0])


## Walks the player (automatic mode, its own movement code) through points; waits until it is done or timeout.
func walk(points: Array, timeout_s: float = 20.0) -> void:
	var p := player()
	p.set("auto_targets", points)
	p.set("auto_index", 0)
	p.set("done", false)
	p.set("automatic", true)
	var t0 := Time.get_ticks_msec()
	while not bool(p.get("done")) and Time.get_ticks_msec() - t0 < int(timeout_s * 1000.0):
		await frames(1)
	p.set("automatic", false)


func wait_beat(b: String, timeout_s: float) -> bool:
	var t0 := Time.get_ticks_msec()
	while beat() != b and Time.get_ticks_msec() - t0 < int(timeout_s * 1000.0):
		await frames(1)
	return check(beat() == b, "reached %s within %.0f s (at %s)" % [b, timeout_s, beat()])


func xp() -> int:
	return int(campaign().class_progress.xp)


func bag(id: String) -> int:
	return int(campaign().inventory.count(id))


## OPEN01-OPEN04 the plain way (talk to parent A, pack, keepsake, walk out of the gate).
func play_home(keepsake: String = "token") -> void:
	await use_at("ROLE_PARENT_A")
	await advance_all()
	await use_at("OPEN_PACK")
	await advance_all()
	await use_at("OPEN_KEEPSAKE_SHELF")
	await choose(keepsake)
	await advance_all()
	await teleport(Vector3(0, float(op.get("sites").call("ground", 0.0, 2.5)), 2.5))
	var g := Vector3(0, 0, 12)
	await walk([Vector3(0, 0, 6), g])
	await wait_beat("OPEN05", 5.0)


## S3: jumps a fresh profile straight to OPEN10 the way MQ01 would leave it (all six MQ01 stage receipts paid through
## the same reward data, MQ01 complete, MQ02 offered), so MQ02 tests do not replay the clash. Returns the result.
func skip_to_mq02() -> Dictionary:
	var c := campaign()
	var cmds: Array = []
	for st: String in ["MQ01_01", "MQ01_02", "MQ01_03", "MQ01_04", "MQ01_05", "MQ01_06"]:
		cmds.append(c.stage_grant_command(st))
		cmds.append({"type": "flag", "flag": st + "_complete", "value": true})
	for f: String in ["home_departed", "clash_shelter_reached", "pack_recovered", "MQ01_accepted", "MQ01_complete", "MQ02_offered"]:
		cmds.append({"type": "flag", "flag": f, "value": true})
	cmds.append({"type": "beat", "beat": "OPEN10"})
	cmds.append({"type": "site", "site": "SITE_OPEN_ROAD"})
	var r: Dictionary = c.submit_now("test:skip_mq01", {"type": "batch", "commands": cmds})
	await frames(3)
	return r


func op2() -> Node:
	return scene.get_node_or_null("OpeningMQ02")


func melee() -> Node:
	return op2().get("melee")
