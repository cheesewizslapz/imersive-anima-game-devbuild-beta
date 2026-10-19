extends Node
## Capture views of the new regions (regions_assembly, Oct 11, 2026), in the capture tour's report format plus
## video memory: loads a region scene (on its region shell), flies a camera through fixed viewpoints, saves a
## picture of each plus frame times, draw calls, objects, triangles and video memory, then quits.
##
## Run (from the project folder; a window opens for a minute or so):
##   godot --path . res://scenes/tools/capture_regions.tscn -- --region=skyspine
## Options after `--`:  --region=skyspine|hollowmaw   --views=arrival,aerial (subset)   --out=<folder>
##                      --preview (25 % plants, quick timing)   --frames=90 (frames timed per view)
## Output: <out>/<region>_<view>.png, <out>/report_<region>.json and report_<region>.txt (default out: res://captures).

const VIEWS := {
	# the hub's far horizon (backdrop hooked into the hub scene): from high up, and over the west seam
	"hub": [
		["hub_high", Vector3(0.0, 3200.0, 5200.0), Vector3(0.0, 0.0, -6000.0), 60.0, 0.0],
		["hub_seam_west", Vector3(-1750.0, 80.0, 300.0), Vector3(-2600.0, -10.0, 300.0), 50.0, 0.0],
	],
	"skyspine": [
		["arrival", Vector3(-526.0, 201.7, 890.0), Vector3(260.0, 765.0, -1640.0), 62.0, 0.0],
		["aerial", Vector3(-1150.0, 1150.0, 2350.0), Vector3(40.0, 420.0, -520.0), 55.0, 0.0],
		["lake_shore", Vector3(-28.0, 0.0, 352.0), Vector3(-66.0, 4.0, 300.0), 62.0, 0.0, 2.6],
		["forest", Vector3(-470.0, 0.0, 1190.0), Vector3(-560.0, 10.0, 1290.0), 62.0, 0.0, 2.2],
		["village_stairs", Vector3(-512.0, 209.0, 918.0), Vector3(-600.0, 206.0, 897.0), 60.0, 0.0],
		["ridge_edge", Vector3(-1130.0, 716.0, -605.0), Vector3(-2600.0, 600.0, -1100.0), 60.0, 0.0],
		["east_range", Vector3(1150.0, 1050.0, -350.0), Vector3(7000.0, 650.0, -2600.0), 60.0, 0.0],
		["north_range", Vector3(300.0, 1720.0, -1500.0), Vector3(-1500.0, 700.0, -9500.0), 60.0, 0.0],
		["arrival_night", Vector3(-526.0, 201.7, 890.0), Vector3(260.0, 765.0, -1640.0), 62.0, 1.0],
	],
	"hollowmaw": [
		["arrival", Vector3(40.0, 732.8, 861.2), Vector3(230.0, 520.0, -320.0), 62.0, 0.0],
		["aerial", Vector3(1150.0, 1500.0, 1900.0), Vector3(0.0, 300.0, 0.0), 55.0, 0.0],
		["river_beach", Vector3(70.0, 4.5, 80.0), Vector3(288.0, 50.0, -178.0), 62.0, 0.0],
		["rim_steppe", Vector3(205.0, 734.0, 1085.0), Vector3(40.0, 736.0, 880.0), 60.0, 0.0],
		["shards_arch", Vector3(30.0, 736.0, 858.0), Vector3(-160.0, 640.0, 470.0), 60.0, 0.0],
		["edge_west", Vector3(-1500.0, 900.0, 300.0), Vector3(-3200.0, 700.0, 100.0), 60.0, 0.0],
		["shard_close", Vector3(-95.0, 712.0, 500.0), Vector3(-160.0, 688.0, 420.0), 60.0, 0.0],
		["arch_close", Vector3(-120.0, 548.0, 760.0), Vector3(-165.0, 543.0, 700.0), 60.0, 0.0],
		["arrival_night", Vector3(40.0, 732.8, 861.2), Vector3(230.0, 520.0, -320.0), 62.0, 1.0],
	],
}

var region: String = "skyspine"
var scene: Node3D
var cam: Camera3D
var out_dir: String = "res://captures"
var frames_per_view: int = 90
var settle_frames: int = 45
var report: Array = []


func _ready() -> void:
	var wanted := PackedStringArray()
	var preview := false
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--region="):
			region = a.trim_prefix("--region=")
		elif a.begins_with("--views="):
			wanted = a.trim_prefix("--views=").split(",", false)
		elif a.begins_with("--out="):
			out_dir = a.trim_prefix("--out=")
		elif a.begins_with("--frames="):
			frames_per_view = maxi(1, a.trim_prefix("--frames=").to_int())
		elif a == "--preview":
			preview = true
	if preview:
		settle_frames = 4
		frames_per_view = mini(frames_per_view, 3)
		RegionContent.density_override = 0.25
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir) if out_dir.begins_with("res://") else out_dir)
	var path := "res://scenes/regions/%s_main.tscn" % region
	if region == "hub":
		path = "res://scenes/hub/hub_main.tscn"
	scene = (load(path) as PackedScene).instantiate() as Node3D
	if region == "hub" and preview:
		scene.set_meta(&"flora_density", 0.25)
		scene.set_meta(&"flora_reach", 900.0)
	add_child(scene)
	_run.call_deferred(wanted)


func _run(wanted: PackedStringArray) -> void:
	var t0 := Time.get_ticks_msec()
	# let the arrival settle (it waits for the terrain's collision), then take the player out of the pictures
	var waited := 0.0
	while waited < 8.0:
		var arr: Node = scene.get("arrival")
		if arr != null and bool(arr.get("done")):
			break
		await get_tree().process_frame
		waited += get_process_delta_time()
	var player := scene.get_node_or_null(^"Player") as Node3D
	if player:
		player.set("controls_enabled", false)
		player.set_physics_process(false)
		player.visible = false
	var hud := scene.get_node_or_null(^"Hud") as CanvasLayer
	if hud:
		hud.visible = false
	cam = Camera3D.new()
	cam.name = "CaptureCamera"
	cam.near = 0.1
	cam.far = 9000.0
	scene.add_child(cam)
	cam.make_current()
	for t: Node in scene.find_children("*", "Terrain3D", true, false):
		t.call("set_camera", cam)
	var vpos: Array = (VIEWS.get(region, []) as Array).duplicate(true)
	for k: int in vpos.size():
		var vv: Array = vpos[k]
		var p0: Vector3 = vv[1]
		var eye := -1.0
		if vv.size() > 5:
			eye = float(vv[5])          # ground view: this many metres above the terrain under the camera
		elif region == "hub" and p0.y < 200.0:
			eye = p0.y
		if eye >= 0.0:
			var td: Object = (scene.find_child("Terrain3D", true, false) as Node).get("data")
			var hg := float(td.call("get_height", Vector3(p0.x, 0.0, p0.z))) if td else 0.0
			vv[1] = Vector3(p0.x, (0.0 if is_nan(hg) else hg) + eye, p0.z)
	var dn := scene.get_node_or_null(^"Sky/DayNight")
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	for v: Array in vpos:
		var vname: String = v[0]
		if not wanted.is_empty() and not wanted.has(vname):
			continue
		cam.fov = v[3]
		cam.look_at_from_position(v[1], v[2], Vector3.UP)
		if dn and dn.has_method("snap_to"):
			dn.call("snap_to", float(v[4]))
		for _i: int in settle_frames:
			await get_tree().process_frame
		var gpu := 0.0
		var cpu := 0.0
		var frame := 0.0
		var draws := 0
		var objects := 0
		var prims := 0
		for _i: int in frames_per_view:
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
		var file := out_dir.path_join("%s_%s.png" % [region, vname])
		img.save_png(file)
		var vram := float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)) / 1048576.0
		var tex := float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)) / 1048576.0
		var buf := float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED)) / 1048576.0
		var row := {"view": vname, "gpu_ms": snappedf(gpu / n, 0.01), "cpu_ms": snappedf(cpu / n, 0.01),
			"frame_ms": snappedf(frame / n, 0.01), "fps": snappedf(1000.0 / maxf(frame / n, 0.01), 0.1),
			"draw_calls": int(float(draws) / n), "objects": int(float(objects) / n),
			"triangles_m": snappedf(float(prims) / n / 1000000.0, 0.01), "vram_mb": snappedf(vram, 0.1),
			"texture_mb": snappedf(tex, 0.1), "buffer_mb": snappedf(buf, 0.1), "night": v[4], "image": file,
			"size": "%dx%d" % [img.get_width(), img.get_height()]}
		report.append(row)
		print("CAPTURE %s" % JSON.stringify(row))
	_write_report(t0)
	get_tree().quit(0)


func _write_report(t0: int) -> void:
	var info := {"region": region, "godot": Engine.get_version_info()["string"], "renderer": RenderingServer.get_video_adapter_name(),
		"driver": RenderingServer.get_current_rendering_driver_name(), "window": "%dx%d" % [get_viewport().size.x, get_viewport().size.y],
		"flora_density": FloraChunk.density, "plants_built": FloraChunk.built_count,
		"seconds": snappedf(float(Time.get_ticks_msec() - t0) / 1000.0, 0.1), "views": report}
	var f := FileAccess.open(out_dir.path_join("report_%s.json" % region), FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(info, "  "))
		f.close()
	var lines := PackedStringArray()
	lines.append("Immersive Anima region captures (%s) - %s - %s (%s) - window %s" % [region, Time.get_datetime_string_from_system(), info["renderer"], info["driver"], info["window"]])
	lines.append("plants built: %d   density: %.2f" % [FloraChunk.built_count, FloraChunk.density])
	lines.append("%-16s %8s %8s %8s %7s %9s %8s %10s %9s" % ["view", "GPU ms", "CPU ms", "frame", "FPS", "draws", "objects", "tris (M)", "VRAM MB"])
	for r: Dictionary in report:
		lines.append("%-16s %8.2f %8.2f %8.2f %7.1f %9d %8d %10.2f %9.1f" % [r["view"], r["gpu_ms"], r["cpu_ms"], r["frame_ms"], r["fps"], r["draw_calls"], r["objects"], r["triangles_m"], r["vram_mb"]])
	var tf := FileAccess.open(out_dir.path_join("report_%s.txt" % region), FileAccess.WRITE)
	if tf:
		tf.store_string("\n".join(lines) + "\n")
		tf.close()
	print("\n".join(lines))
