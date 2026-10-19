extends Node
## Wild flora check (Oct 13, 2026): loads the real hub, visits a few spots (near the garage, the jungle edge, the far
## map), waits for the wild flora cells to build, records counts and frame time, and saves a picture per spot.

const SPOTS := [["garage", Vector3(30, 0, 90), Vector3(0, 0, 1)], ["edge_1150m", Vector3(-1150, 0, 300), Vector3(-1, 0, 0)],
	["mistwood_2400m", Vector3(1250, 0, -2000), Vector3(0.6, 0, -0.8)], ["far_west_3000m", Vector3(-3000, 0, 400), Vector3(-1, 0, 0.2)],
	["south_2500m", Vector3(400, 0, 2500), Vector3(0, 0, 1)]]

func _ready() -> void:
	_run()

func _run() -> void:
	await get_tree().process_frame
	var hub: Node3D = (load("res://scenes/hub/hub_main.tscn") as PackedScene).instantiate()
	add_child(hub)
	for _i in 90:
		await get_tree().physics_frame
	var wf := hub.get_node_or_null(^"WildFlora")
	var player: Node3D = hub.get_node("Player")
	var cam := Camera3D.new()
	cam.far = 2500.0
	hub.add_child(cam)
	var td: Object = wf.get("terrain_data") if wf else null
	var out := ["wild flora node=%s" % str(wf != null)]
	for s: Array in SPOTS:
		var p: Vector3 = s[1]
		var y := float(td.call("get_height", Vector3(p.x, 0, p.z))) if td else 0.0
		cam.global_position = Vector3(p.x, y + 2.0, p.z)
		cam.look_at(cam.global_position + (s[2] as Vector3) * 10.0 + Vector3(0, -1.5, 0))
		cam.current = true
		var t0 := Time.get_ticks_msec()
		var frames := 0
		for _f in 200:
			player.global_position = Vector3(p.x, y + 1.0, p.z) - (s[2] as Vector3) * 3.0
			await get_tree().process_frame
			frames += 1
		var ms := float(Time.get_ticks_msec() - t0) / frames
		var st: Dictionary = wf.call("stats") if wf else {}
		var line := "%s ground=%.1f wild=%s avg_frame_ms=%.1f fps_now=%d" % [s[0], y, str(st), ms, Engine.get_frames_per_second()]
		print("FLORA ", line)
		out.append(line)
		get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://tests/village/flora_%s.png" % s[0]))
	var f := FileAccess.open("res://tests/village/flora_world_result.txt", FileAccess.WRITE)
	for l: String in out:
		f.store_line(l)
	f.close()
	get_tree().quit()
