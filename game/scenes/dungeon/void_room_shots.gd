extends SceneTree
## Void room pictures (voidroom, Oct 12, 2026): the hall from the entrance, a wall close up (two spots a step apart, so the
## parallax shows), the ceiling, pull at 1, the whole hall from above the fight floor, and the hub's glass door.
##   DISPLAY=:N godot --rendering-driver opengl3 --resolution 1280x720 --path <proj> --script res://scenes/dungeon/void_room_shots.gd
##     -- --out=<dir> [--only=hall|hub]
## (this machine has no GPU: these come from the software OpenGL renderer; the real sky reflection and the bloom of the
## Forward+ renderer are not in them)

var out_dir := "/tmp/void_room_shots"
var only := "hall"
var cam: Camera3D


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
		elif a.begins_with("--only="):
			only = a.substr(7)
	DirAccess.make_dir_recursive_absolute(out_dir)
	create_timer(560.0).timeout.connect(func() -> void:
		print("ROOMSHOTS TIMEOUT")
		quit(1))
	_run.call_deferred()


func _run() -> void:
	if only == "hub":
		await _hub()
	else:
		await _hall()
	quit()


func _clean(scene: Node) -> void:
	var hud := scene.get_node_or_null(^"Hud") as CanvasLayer
	if hud:
		hud.visible = false
	cam = Camera3D.new()
	cam.fov = 70.0
	cam.near = 0.1
	cam.far = 400.0
	scene.add_child(cam)
	cam.make_current()


func _look(from: Vector3, at: Vector3) -> void:
	cam.global_position = from
	cam.look_at(at, Vector3.UP)


func _hall() -> void:
	var room := (load("res://scenes/dungeon/void_room_test.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(room)
	current_scene = room
	_clean(room)
	for _i in 40:
		await process_frame
	var player := room.get_node("Player") as Node3D
	# 1) from the entrance looking in (the player stands on the fight floor ahead)
	_look(Vector3(-17.2, 1.9, 0.0), Vector3(10.0, 3.0, 0.0))
	await _shot("h1_entrance")
	# 2) a wall close up from the edge of the fight floor, then a step to the side (the stars slide at different rates)
	player.global_position = Vector3(40.0, 0.0, 40.0)   # out of the way
	_look(Vector3(2.0, 1.7, 10.2), Vector3(2.0, 5.0, 14.0))
	await _shot("h2_wall_close_a")
	_look(Vector3(5.0, 1.7, 10.2), Vector3(2.0, 5.0, 14.0))
	await _shot("h2_wall_close_b")
	# 3) the west wall and the door, from the middle
	_look(Vector3(-3.0, 1.7, 0.0), Vector3(-20.0, 4.0, 0.0))
	await _shot("h3_door_wall")
	# 4) the ceiling
	_look(Vector3(0.0, 1.7, 0.0), Vector3(2.0, 15.0, 4.0))
	await _shot("h4_ceiling")
	# 5) the boss step end
	_look(Vector3(0.0, 1.7, 0.0), Vector3(19.0, 1.5, 0.0))
	await _shot("h5_boss_step")
	# 6) pull at 1: the entrance view again
	room.call("set_pull", 1.0, true)
	for _i in 60:
		await process_frame
	_look(Vector3(-17.2, 1.9, 0.0), Vector3(10.0, 3.0, 0.0))
	await _shot("h6_pull_1_entrance")
	_look(Vector3(2.0, 1.7, 10.2), Vector3(2.0, 5.0, 14.0))
	await _shot("h6_pull_1_wall")
	_look(Vector3(0.0, 1.7, 0.0), Vector3(2.0, 15.0, 4.0))
	await _shot("h6_pull_1_ceiling")
	room.call("set_pull", 0.0, true)
	# 7) high view across the whole hall
	_look(Vector3(-19.0, 11.0, -9.0), Vector3(6.0, 2.0, 2.0))
	await _shot("h7_overview")
	# 8) a pillar and the floor edge
	_look(Vector3(-7.0, 1.7, 5.0), Vector3(-16.5, 4.0, 10.5))
	await _shot("h8_pillar")


func _hub() -> void:
	var hub := (load("res://scenes/hub/hub_main.tscn") as PackedScene).instantiate() as Node3D
	hub.set_meta(&"flora_density", 0.2)   # software rendering: every frame of the whole hub is slow
	root.add_child(hub)
	current_scene = hub
	_clean(hub)
	for _i in 20:
		await process_frame
	var door := get_first_node_in_group(&"void_door") as Node3D
	var p := door.global_position
	var front := door.global_transform.basis.z
	var pl := hub.get_node("Player") as Node3D
	pl.global_position = p + front * 9.0 + door.global_transform.basis.x * 4.0
	_look(p + front * 7.5 + Vector3(2.0, 1.8, 0.0), p + Vector3(0, 2.4, 0))
	await _shot("d1_hub_door_day")
	var dn := hub.get_node_or_null(^"Sky/DayNight")
	if dn:
		dn.call("snap_to", 1.0)
	for _i in 5:
		await process_frame
	_look(p + front * 6.0 + Vector3(1.5, 1.7, 0.0), p + Vector3(0, 2.4, 0))
	await _shot("d2_hub_door_night")
	pl.global_position = p + front * 1.4
	for _i in 8:
		await process_frame
	_look(p + front * 3.6 + Vector3(0.8, 1.6, 0.0), p + Vector3(0, 2.4, 0))
	await _shot("d3_hub_door_close")
	# the Sparring Grounds and the door in one view
	_look(p + front * 14.0 + Vector3(0, 6.0, 0), p + Vector3(-14.0, 0.5, 0.0))
	await _shot("d4_hub_door_and_ring")


func _shot(shot_name: String) -> void:
	for _i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png(out_dir.path_join(shot_name + ".png"))
	print("ROOMSHOTS saved ", shot_name)
