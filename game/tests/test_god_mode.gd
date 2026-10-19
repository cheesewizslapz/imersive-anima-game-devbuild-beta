extends SceneTree
## God mode test (Oct 11, 2026): G starts flying, W and Space move the player through the air, G lands on
## the ground and walking physics comes back.   godot --headless --path <proj> --script res://tests/test_god_mode.gd
const SCENE := "res://scenes/hub/hub_main.tscn"
var fails := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("GOD %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _key(k: Key, down: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = k
	ev.physical_keycode = k
	ev.pressed = down
	root.push_input(ev)


func _run() -> void:
	await process_frame
	var hub: Node3D = (load(SCENE) as PackedScene).instantiate()
	hub.set_meta(&"flora_density", 0.25)
	root.add_child(hub)
	current_scene = hub
	for _i in 90:
		await physics_frame
	var player: CharacterBody3D = hub.get_node("Player")
	var god: Node = player.get_node_or_null("god_mode")
	_check(god != null, "god mode is on the player")
	var start := player.global_position
	_key(KEY_G, true); await process_frame; _key(KEY_G, false); await process_frame
	_check(bool(god.get("flying")), "G starts flying")
	Input.action_press("jump")
	Input.action_press("move_forward")
	for _i in 120:
		await physics_frame
	Input.action_release("jump")
	Input.action_release("move_forward")
	var air := player.global_position
	_check(air.y > start.y + 10.0 and Vector2(air.x - start.x, air.z - start.z).length() > 10.0, "Space and W fly up and forward", "from %s to %s" % [start, air])
	_key(KEY_G, true); await process_frame; _key(KEY_G, false)
	for _i in 240:
		await physics_frame
	var p := player.global_position
	_check(not bool(god.get("flying")) and player.is_physics_processing(), "G lands and walking comes back")
	_check(player.is_on_floor(), "standing on the ground after landing", "at %s" % p)
	print("GOD RESULT %s" % ("PASS" if fails == 0 else "FAIL"))
	quit(0 if fails == 0 else 1)
