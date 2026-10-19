extends Node
## Capture tour (assembly, Oct 11, 2026): loads the hub, waits for it to settle (VoxelGI bake, plants,
## creatures), flies a camera through fixed viewpoints, saves a picture of each plus frame times and draw
## calls, then quits. Meant for the owner's real GPU; also works with the software renderer for checks.
##
## Run (from the project folder, a window opens for a minute or two):
##   godot --path . res://scenes/tools/capture_tour.tscn
## Options after `--`:  --views=clearing,door   (subset, by name)   --size=1920x1080   --out=<folder>
##                      --preview (25 % plants, quick timing)   --frames=90 (frames timed per view)
## Output: res://captures/<view>.png, res://captures/report.json and report.txt (GPU ms, CPU ms, FPS,
## draw calls, objects, triangles per view).

const HUB := "res://scenes/hub/hub_main.tscn"

## name, camera position, look-at point, field of view, night (0/1). Godot world coordinates, Y up.
## "ground" positions (y = NAN) are placed 25 m above the terrain under them.
const VIEWS := [
	["clearing", Vector3(2.0, 1.8, 41.0), Vector3(-1.0, 4.4, 8.0), 64.0, 0.0],
	["door_inside", Vector3(0.6, 1.75, 11.6), Vector3(-0.5, 2.2, -4.0), 70.0, 0.0],
	["pit_terminal", Vector3(4.6, 2.5, 6.2), Vector3(0.0, -0.2, 1.0), 62.0, 0.0],
	["loft_lounge", Vector3(-2.6, 5.75, -7.6), Vector3(-9.2, 4.5, -11.2), 66.0, 0.0],
	["gear_rack", Vector3(-6.2, 1.75, 1.6), Vector3(-13.6, 1.5, -1.0), 64.0, 0.0],
	["gazebo", Vector3(1.0, 2.2, 34.0), Vector3(-16.0, 4.6, 38.0), 60.0, 0.0],   # gazebo v2 (Oct 12): new spot
	["gazebo_deck", Vector3(-10.6, 2.3, 34.5), Vector3(-16.0, 1.8, 38.0), 66.0, 0.0],
	["gazebo_stage", Vector3(-13.1, 2.1, 35.8), Vector3(-16.0, 1.15, 38.0), 64.0, 0.0],   # gazebo round 2 (Oct 12): the floor projector
	["jungle_edge", Vector3(9.0, 2.0, 33.0), Vector3(40.0, 4.0, 28.0), 60.0, 0.0],
	["aerial", Vector3(95.0, 150.0, 175.0), Vector3(0.0, 0.0, 22.0), 55.0, 0.0],
	["river", Vector3(-540.0, NAN, 590.0), Vector3(-660.0, -38.0, 800.0), 60.0, 0.0],
	["loft_rail", Vector3(-6.2, 5.7, -9.4), Vector3(-11.0, 3.9, -5.4), 68.0, 0.0],
	["waterfall", Vector3(700.0, NAN, -770.0), Vector3(707.0, 45.0, -905.0), 60.0, 0.0],
	["clearing_night", Vector3(2.0, 1.8, 41.0), Vector3(-1.0, 4.4, 8.0), 64.0, 1.0],
	["door_inside_night", Vector3(0.6, 1.75, 11.6), Vector3(-0.5, 2.2, -4.0), 70.0, 1.0],
	["gazebo_night", Vector3(1.0, 2.2, 34.0), Vector3(-16.0, 4.6, 38.0), 60.0, 1.0],
	["gazebo_stage_night", Vector3(-13.1, 2.1, 35.8), Vector3(-16.0, 1.15, 38.0), 64.0, 1.0],
]

var hub: Node3D
var cam: Camera3D
var out_dir: String = "res://captures"
var frames_per_view: int = 90
var settle_frames: int = 45
var report: Array = []


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var wanted := PackedStringArray()
	var preview := false
	for a: String in args:
		if a.begins_with("--views="):
			wanted = a.trim_prefix("--views=").split(",", false)
		elif a.begins_with("--out="):
			out_dir = a.trim_prefix("--out=")
		elif a.begins_with("--frames="):
			frames_per_view = maxi(1, a.trim_prefix("--frames=").to_int())
		elif a.begins_with("--size="):
			var wh := a.trim_prefix("--size=").split("x")
			if wh.size() == 2 and DisplayServer.get_name() != "headless":
				DisplayServer.window_set_size(Vector2i(wh[0].to_int(), wh[1].to_int()))
				get_viewport().size = Vector2i(wh[0].to_int(), wh[1].to_int())
		elif a == "--preview":
			preview = true
	if preview:
		settle_frames = 4
		frames_per_view = mini(frames_per_view, 3)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir) if out_dir.begins_with("res://") else out_dir)
	var ps: PackedScene = load(HUB)
	hub = ps.instantiate() as Node3D
	if preview:
		hub.set_meta(&"flora_density", 0.25)
		hub.set_meta(&"flora_reach", 900.0)
	add_child(hub)
	_run.call_deferred(wanted)


func _run(wanted: PackedStringArray) -> void:
	var player := hub.get_node_or_null(^"Player") as Player
	if player:
		player.controls_enabled = false
		player.set_physics_process(false)
		player.visible = false
	var hud := hub.get_node_or_null(^"Hud") as CanvasLayer
	if hud:
		hud.visible = false
	# wait for the bouncing-light bake (or 12 s)
	var t0 := Time.get_ticks_msec()
	var waited := 0.0
	while hub.get("bake_finished") != true and waited < 15.0:
		await get_tree().process_frame
		waited += get_process_delta_time()
	for _i in settle_frames:
		await get_tree().process_frame
	cam = Camera3D.new()
	cam.name = "TourCamera"
	cam.near = 0.05
	cam.far = 2200.0
	hub.add_child(cam)
	cam.make_current()
	if hub.has_method("set_terrain_camera"):
		hub.call("set_terrain_camera", cam)
	var dn := hub.get_node_or_null(^"Sky/DayNight")
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	for v: Array in VIEWS:
		var vname: String = v[0]
		if not wanted.is_empty() and not wanted.has(vname):
			continue
		var pos: Vector3 = v[1]
		if is_nan(pos.y):
			pos.y = _ground(pos.x, pos.z) + 25.0
		cam.fov = v[3]
		cam.look_at_from_position(pos, v[2], Vector3.UP)
		if dn and dn.has_method("snap_to"):
			dn.call("snap_to", float(v[4]))
		for _i in settle_frames:
			await get_tree().process_frame
		var gpu := 0.0
		var cpu := 0.0
		var frame := 0.0
		var draws := 0
		var objects := 0
		var prims := 0
		for _i in frames_per_view:
			await get_tree().process_frame
			gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp)
			cpu += RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu()
			frame += get_process_delta_time() * 1000.0
			draws += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
			objects += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)
			prims += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
		var n := float(frames_per_view)
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		var file := out_dir.path_join(vname + ".png")
		img.save_png(file)
		var row := {"view": vname, "gpu_ms": snappedf(gpu / n, 0.01), "cpu_ms": snappedf(cpu / n, 0.01),
			"frame_ms": snappedf(frame / n, 0.01), "fps": snappedf(1000.0 / maxf(frame / n, 0.01), 0.1),
			"draw_calls": int(float(draws) / n), "objects": int(float(objects) / n),
			"triangles_m": snappedf(float(prims) / n / 1000000.0, 0.01), "night": v[4], "image": file,
			"size": "%dx%d" % [img.get_width(), img.get_height()]}
		report.append(row)
		print("TOUR %s" % JSON.stringify(row))
	_write_report(t0)
	get_tree().quit(0)


func _ground(x: float, z: float) -> float:
	var t := hub.get_node_or_null(^"Terrain/Terrain3D")
	if t == null:
		return 0.0
	var data: Object = t.get("data")
	var h: float = data.call("get_height", Vector3(x, 0.0, z)) if data else 0.0
	return 0.0 if is_nan(h) else h


func _write_report(t0: int) -> void:
	var info := {"godot": Engine.get_version_info()["string"], "renderer": RenderingServer.get_video_adapter_name(),
		"driver": RenderingServer.get_current_rendering_driver_name(), "vendor": RenderingServer.get_video_adapter_vendor(),
		"window": "%dx%d" % [get_viewport().size.x, get_viewport().size.y], "flora_density": FloraChunk.density,
		"plants_built": FloraChunk.built_count, "bake_seconds": hub.get("bake_seconds"),
		"tour_seconds": snappedf(float(Time.get_ticks_msec() - t0) / 1000.0, 0.1), "views": report}
	var path := out_dir.path_join("report.json")
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(info, "  "))
		f.close()
	var lines := PackedStringArray()
	lines.append("Immersive Anima capture tour - %s - %s (%s) - window %s" % [Time.get_datetime_string_from_system(), info["renderer"], info["driver"], info["window"]])
	lines.append("VoxelGI bake: %s s   plants built: %d   density: %.2f" % [str(info["bake_seconds"]), FloraChunk.built_count, FloraChunk.density])
	lines.append("%-20s %8s %8s %8s %7s %9s %8s %10s" % ["view", "GPU ms", "CPU ms", "frame", "FPS", "draws", "objects", "tris (M)"])
	for r: Dictionary in report:
		lines.append("%-20s %8.2f %8.2f %8.2f %7.1f %9d %8d %10.2f" % [r["view"], r["gpu_ms"], r["cpu_ms"], r["frame_ms"], r["fps"], r["draw_calls"], r["objects"], r["triangles_m"]])
	var tf := FileAccess.open(out_dir.path_join("report.txt"), FileAccess.WRITE)
	if tf:
		tf.store_string("\n".join(lines) + "\n")
		tf.close()
	print("\n".join(lines))
