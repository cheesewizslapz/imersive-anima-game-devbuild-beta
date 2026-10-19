extends SceneTree
## terrain8k (Oct 12, 2026): software renders of the 8 km ground from the hub clearing, looking N, NE and E
## (the tepuis, the high range, the gorge country), 70 m up (over the canopy), by day, 25 % plants. Needs a renderer
## (not --headless). This build machine has no Vulkan driver: Godot falls back to its OpenGL (Compatibility) renderer.
##   xvfb-run -a -s "-screen 0 640x360x24" godot --rendering-driver vulkan --resolution 640x360 --path <proj> \
##       --script res://tools/terrain8k/shots_8k.gd -- --out=<folder>
## Also prints the video memory monitors once the terrain is drawn (TERRAIN8K MEM lines).

const HUB := "res://scenes/hub/hub_main.tscn"
## name, camera, look-at, fov
const VIEWS := [
	["clearing_north", Vector3(0.0, 70.0, 26.0), Vector3(-150.0, 300.0, -3300.0), 62.0],
	["clearing_northeast", Vector3(0.0, 70.0, 26.0), Vector3(3200.0, 500.0, -2800.0), 62.0],
	["clearing_east", Vector3(0.0, 70.0, 26.0), Vector3(3600.0, 60.0, 900.0), 62.0],
	["clearing_skyline_ne", Vector3(0.0, 40.0, 26.0), Vector3(3250.0, 560.0, -2500.0), 78.0],   # round 2: the close NE skyline from the clearing
]


func _initialize() -> void:
	_main.call_deferred()


func _main() -> void:
	var out := "res://captures/terrain8k"
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
	DirAccess.make_dir_recursive_absolute(out)
	var t0 := Time.get_ticks_msec()
	var hub := (load(HUB) as PackedScene).instantiate() as Node3D
	hub.set_meta(&"flora_density", 0.25)
	root.add_child(hub)
	var player := hub.get_node_or_null(^"Player") as Node3D
	if player:
		player.visible = false
		player.set_physics_process(false)
		player.set_process(false)
	var hud := hub.get_node_or_null(^"Hud") as CanvasLayer
	if hud:
		hud.visible = false
	var waited := 0
	while hub.get("bake_finished") != true and waited < 400:
		await process_frame
		waited += 1
	print("TERRAIN8K load to first frames %d ms" % (Time.get_ticks_msec() - t0))
	var cam := Camera3D.new()
	cam.near = 0.1
	cam.far = 12000.0
	hub.add_child(cam)
	cam.make_current()
	if hub.has_method("set_terrain_camera"):
		hub.call("set_terrain_camera", cam)
	var dn := hub.get_node_or_null(^"Sky/DayNight")
	for v: Array in VIEWS:
		cam.fov = v[3]
		cam.look_at_from_position(v[1], v[2], Vector3.UP)
		if dn:
			dn.call("snap_to", 0.0)
		for _i in 12:
			cam.make_current()
			await process_frame
		var draws := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		var prims := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		img.save_png(out.path_join(str(v[0]) + ".png"))
		print("SHOT %s draws %d tris %.2f M" % [v[0], draws, float(prims) / 1000000.0])
	print("TERRAIN8K MEM video %.1f MB, textures %.1f MB, buffers %.1f MB, static %.1f MB" % [
		Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1e6, Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1e6,
		Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1e6, Performance.get_monitor(Performance.MEMORY_STATIC) / 1e6])
	quit(0)
