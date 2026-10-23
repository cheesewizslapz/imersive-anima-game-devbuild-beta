extends Node
## Real-world village test (Oct 13, 2026): loads the real hub, flies to each placed village, reports how its pieces
## sit on the ground and how many plants were cleared, and saves two pictures per village (overview + from the gate).

var _cam: Camera3D

func _ready() -> void:
	_run()

func _run() -> void:
	await get_tree().process_frame
	var hub: Node3D = (load("res://scenes/hub/hub_main.tscn") as PackedScene).instantiate()
	hub.set_meta(&"flora_density", 0.35)
	add_child(hub)
	for _i in 90:
		await get_tree().physics_frame
	var vw := hub.get_node_or_null(^"Villages") as Node3D
	print("VWORLD villages node=", vw != null)
	if vw == null:
		get_tree().quit()
		return
	var player: Node3D = hub.get_node("Player")
	var life := hub.get_node_or_null(^"AmbientLife")
	_cam = Camera3D.new()
	_cam.far = 2000.0
	hub.add_child(_cam)
	var out := []
	for v: Node in vw.get_children():
		var vn := v as Node3D
		var c := vn.global_position
		var gate := -vn.global_transform.basis.z.normalized()   # village local -z, world
		var spot := c + gate * 30.0
		for f in 150:
			await get_tree().process_frame
			player.global_position = Vector3(spot.x, c.y + 2.0, spot.z)
			if life:
				life.set("use_focus", true)
				life.set("focus", spot)
		var ymin := 1e9
		var ymax := -1e9
		var td: Object = vn.get("terrain_data")
		var worst := 0.0
		for p: Node in vn.get_children():
			var g := (p as Node3D).global_position
			ymin = minf(ymin, g.y)
			ymax = maxf(ymax, g.y)
			if td:
				worst = maxf(worst, absf(g.y - float(td.call("get_height", Vector3(g.x, 0, g.z)))))
		var line := "VWORLD %s centre=%s pieces=%d plants_hidden=%d y_range=%.2f..%.2f worst_off_ground=%.2f" % [vn.name, c, vn.get_child_count(), int(vn.get("plants_hidden")), ymin, ymax, worst]
		print(line)
		out.append(line)
		var shots := [[gate * 30.0 + gate.cross(Vector3.UP) * 22.0 + Vector3(0, 26, 0), Vector3(0, 0, 0)], [gate * 22.0 + Vector3(0, 2.2, 0), Vector3(0, 2.0, 0)]]
		for i in shots.size():
			_cam.global_position = c + shots[i][0]
			_cam.look_at(c + shots[i][1])
			_cam.current = true
			for _k in 4:
				await get_tree().process_frame
			get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://tests/village/world_%s_%d.png" % [vn.name, i]))
	var f := FileAccess.open("res://tests/village/village_world_result.txt", FileAccess.WRITE)
	for l: Variant in out:
		f.store_line(l)
	f.close()
	print("VWORLD DONE")
	get_tree().quit()
