extends Node
## Perf probe (world-build, Oct 14 2026): parks a camera at a few views and measures frames per second with each big
## system on, then switched off one at a time, so we know what costs what. Prints PERF lines and quits.
const VIEWS := [
	["asgard_bifrost", Vector3(-1700.0, 420.0, -2820.0), Vector3(-2000, 360.0, -3020)],
	["tree_entrance", Vector3(-800.0, 340.0, -950.0), Vector3(-1859, 900.0, -1220)],
	["garage_toward_tree", Vector3(0.0, 4.0, 40.0), Vector3(-1859, 1500.0, -1220)],
	["hub", Vector3(460.1, 71.3, -700.4), Vector3(648, 11.3, -632)],
]

func _ready() -> void:
	_run()

func _measure(n_frames: int) -> float:
	var t0 := Time.get_ticks_usec()
	for _i in n_frames:
		await get_tree().process_frame
	return n_frames / ((Time.get_ticks_usec() - t0) / 1e6)

func _run() -> void:
	await get_tree().process_frame
	var hub: Node3D = (load("res://scenes/hub/hub_main.tscn") as PackedScene).instantiate()
	add_child(hub)
	for _i in 120:
		await get_tree().physics_frame
	var player: Node3D = hub.get_node("Player")
	var cam := Camera3D.new()
	cam.far = 12000.0
	hub.add_child(cam)
	var td: Object = null
	for t: Node in hub.find_children("*", "Terrain3D", true, false):
		td = t.get("data")
	var groups := {}
	var pool: Array = hub.get_children() + hub.get_node("Terrain").get_children()
	for n: Node in pool:
		var key := String(n.name).to_lower()
		for w: String in ["layout", "flora", "life", "water8k", "village", "grass", "jungle", "plant", "wild", "sparring", "ruin"]:
			if key.contains(w):
				groups[String(n.name)] = n
				break
	print("PERF systems found: ", groups.keys())
	for v: Array in VIEWS:
		cam.global_position = v[1]
		cam.look_at(v[2], Vector3.UP)
		cam.current = true
		var stand: Vector3 = (v[1] as Vector3).lerp(v[2], 0.15)
		var g: float = td.call("get_height", Vector3(stand.x, 0, stand.z)) if td else stand.y
		player.global_position = Vector3(stand.x, g + 1.0, stand.z)
		await _measure(200)
		await _measure(300)
		var base := await _measure(240)
		cam.far = 1500.0
		await _measure(200)
		var near_only := await _measure(240)
		cam.far = 12000.0
		await _measure(200)
		base = (base + await _measure(240)) * 0.5
		var line := "PERF %s far12km %.0f | far1.5km %.0f" % [v[0], base, near_only]
		print(line + " | draws %d prims %d" % [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
		continue
		for k: String in groups:
			var n: Node = groups[k]
			if n is Node3D: (n as Node3D).visible = false
			n.process_mode = Node.PROCESS_MODE_DISABLED
			await _measure(30)
			line += " | no_%s %.0f (prims %d)" % [k, await _measure(90), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)]
			if n is Node3D: (n as Node3D).visible = true
			n.process_mode = Node.PROCESS_MODE_INHERIT
			await _measure(30)
		var info := " | draws %d prims %d objs %d" % [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)]
		print(line + info)
	print("PERF DONE")
	get_tree().quit()
