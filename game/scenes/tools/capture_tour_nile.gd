extends Node
## Capture tour for Sefarrun, region 2 (nile assembly, Oct 11, 2026): the same tour as the hub's
## (scenes/tools/capture_tour.tscn), through the region's own viewpoints. It loads the region, lets it settle,
## flies a camera through the views, saves a picture of each plus GPU and CPU frame times, FPS, draw calls, objects
## and triangles, and the video memory used at the start and at the end, then quits.
##
## Run (from the project folder, a window opens for a minute or two):
##   godot --path . res://scenes/tools/capture_tour_nile.tscn
## Options after `--`:  --views=arrival,plaza   (subset, by name)   --size=1920x1080   --out=<folder>
##                      --preview (25 % plants, quick timing)   --frames=90 (frames timed per view)
##                      --quick (quick timing at full plant density: counts only)
## Output: res://captures/nile/<view>.png, report.json and report.txt.

const SCENE := "res://scenes/regions/nile_main.tscn"

## name, camera position, look-at point, field of view, night (0/1). Godot world coordinates, Y up.
## A camera y of NAN means "this many metres above the ground there" (the 6th value).
const VIEWS := [
	["arrival", Vector3(-575.0, 15.8, -48.0), Vector3(-1253.6, 62.0, -182.5), 62.0, 0.0, 0.0],
	["avenue", Vector3(-947.3, 39.8, -139.5), Vector3(-1253.6, 70.0, -182.5), 66.0, 0.0, 0.0],
	["guardian", Vector3(-958.0, 44.0, -142.0), Vector3(-990.0, 47.0, -96.0), 60.0, 0.0, 0.0],
	["plaza", Vector3(26.0, 1.75, 24.0), Vector3(-8.0, 8.0, -62.0), 66.0, 0.0, 0.0],
	["bazaar", Vector3(40.0, NAN, 104.6), Vector3(-50.0, 3.0, 120.8), 66.0, 0.0, 1.75],
	["harbour", Vector3(226.0, -3.3, 62.0), Vector3(140.0, 4.0, 98.0), 64.0, 0.0, 0.0],
	["riverbank", Vector3(742.0, NAN, 1296.0), Vector3(778.0, -7.5, 1350.0), 62.0, 0.0, 4.5],
	["strip_fields", Vector3(230.0, NAN, 468.0), Vector3(305.0, -6.0, 656.0), 60.0, 0.0, 22.0],
	["aerial", Vector3(380.0, 185.0, 300.0), Vector3(-60.0, 0.0, -10.0), 58.0, 0.0, 0.0],
	["plaza_night", Vector3(26.0, 1.75, 24.0), Vector3(-8.0, 8.0, -62.0), 66.0, 1.0, 0.0],
	["harbour_night", Vector3(226.0, -3.3, 62.0), Vector3(140.0, 4.0, 98.0), 64.0, 1.0, 0.0],
	["arrival_night", Vector3(-575.0, 15.8, -48.0), Vector3(-1253.6, 62.0, -182.5), 62.0, 1.0, 0.0],
]

var region: Node3D
var cam: Camera3D
var out_dir: String = "res://captures/nile"
var frames_per_view: int = 90
var settle_frames: int = 45
var report: Array = []
var mem_start: Dictionary = {}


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
		elif a == "--quick":
			settle_frames = 6
			frames_per_view = mini(frames_per_view, 3)
	if preview:
		settle_frames = 6
		frames_per_view = mini(frames_per_view, 3)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir) if out_dir.begins_with("res://") else out_dir)
	var ps: PackedScene = load(SCENE)
	region = ps.instantiate() as Node3D
	if preview:
		region.set_meta(&"flora_density", 0.25)
	add_child(region)
	_run.call_deferred(wanted)


func _mem() -> Dictionary:
	return {"video_mb": snappedf(float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)) / 1048576.0, 0.1),
		"texture_mb": snappedf(float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)) / 1048576.0, 0.1),
		"buffer_mb": snappedf(float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED)) / 1048576.0, 0.1),
		"static_mb": snappedf(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, 0.1)}


func _run(wanted: PackedStringArray) -> void:
	var player := region.get_node_or_null(^"Player") as Player
	if player:
		player.controls_enabled = false
		player.set_physics_process(false)
		player.visible = false
	var hud := region.get_node_or_null(^"Hud") as CanvasLayer
	if hud:
		hud.visible = false
	var t0 := Time.get_ticks_msec()
	for _i in 30:
		await get_tree().process_frame
	mem_start = _mem()
	print("TOUR memory at start %s" % JSON.stringify(mem_start))
	cam = Camera3D.new()
	cam.name = "TourCamera"
	cam.near = 0.05
	cam.far = 9000.0
	region.add_child(cam)
	cam.make_current()
	if region.has_method("set_terrain_camera"):
		region.call("set_terrain_camera", cam)
	var dn := region.get_node_or_null(^"Sky/DayNight")
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	for v: Array in VIEWS:
		var vname: String = v[0]
		if not wanted.is_empty() and not wanted.has(vname):
			continue
		var pos: Vector3 = v[1]
		if is_nan(pos.y):
			pos.y = _ground(pos.x, pos.z) + float(v[5])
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
	var t := region.find_child("Terrain3D", true, false)
	if t == null:
		return 0.0
	var data: Object = t.get("data")
	var h: float = data.call("get_height", Vector3(x, 0.0, z)) if data else 0.0
	return 0.0 if is_nan(h) else h


func _write_report(t0: int) -> void:
	var mem_end := _mem()
	var towns := region.find_child("Townsfolk", true, false)
	var info := {"godot": Engine.get_version_info()["string"], "renderer": RenderingServer.get_video_adapter_name(),
		"driver": RenderingServer.get_current_rendering_driver_name(), "vendor": RenderingServer.get_video_adapter_vendor(),
		"window": "%dx%d" % [get_viewport().size.x, get_viewport().size.y], "flora_density": FloraChunk.density,
		"plants_and_pieces_built": FloraChunk.built_count, "townsfolk_out_last": int(towns.get("out_count")) if towns else -1,
		"memory_start": mem_start, "memory_end": mem_end,
		"tour_seconds": snappedf(float(Time.get_ticks_msec() - t0) / 1000.0, 0.1), "views": report}
	var path := out_dir.path_join("report.json")
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(info, "  "))
		f.close()
	var lines := PackedStringArray()
	lines.append("Immersive Anima capture tour: Sefarrun - %s - %s (%s) - window %s" % [Time.get_datetime_string_from_system(), info["renderer"], info["driver"], info["window"]])
	lines.append("plant density: %.2f   video memory at start: %.1f MB (textures %.1f, buffers %.1f), at the end: %.1f MB" % [FloraChunk.density,
		float(mem_start.get("video_mb", 0.0)), float(mem_start.get("texture_mb", 0.0)), float(mem_start.get("buffer_mb", 0.0)), float(mem_end["video_mb"])])
	lines.append("%-16s %8s %8s %8s %7s %9s %8s %10s" % ["view", "GPU ms", "CPU ms", "frame", "FPS", "draws", "objects", "tris (M)"])
	for r: Dictionary in report:
		lines.append("%-16s %8.2f %8.2f %8.2f %7.1f %9d %8d %10.2f" % [r["view"], r["gpu_ms"], r["cpu_ms"], r["frame_ms"], r["fps"], r["draw_calls"], r["objects"], r["triangles_m"]])
	var tf := FileAccess.open(out_dir.path_join("report.txt"), FileAccess.WRITE)
	if tf:
		tf.store_string("\n".join(lines) + "\n")
		tf.close()
	print("\n".join(lines))
