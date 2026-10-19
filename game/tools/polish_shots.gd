extends SceneTree
## Close-up pictures for the hub polish (hub_polish, Oct 11, 2026): the clearing floor, a river bank with reeds
## and lily pads, and the foot of the waterfall. 25 % plants like the capture tour's --preview, but the game's
## full plant reach (1,200 m), because the river bank and the waterfall pool are 1.07 to 1.15 km out.
## Needs a renderer (not --headless):
##   godot --path . --script res://tools/polish_shots.gd -- --out=<folder> [--views=a,b]
## Prints SHOT lines with the draw calls and triangles of each view.

const HUB := "res://scenes/hub/hub_main.tscn"
## name, camera, look-at, fov; y = NAN puts the camera `lift` metres above the ground under it
const VIEWS := [
	["clearing_ground", Vector3(7.0, 3.4, 35.0), Vector3(-1.0, 0.0, 24.0), 60.0, 0.0],
	["clearing_ref", Vector3(0.0, 1.6, 46.0), Vector3(0.0, 3.2, 10.0), 58.0, 0.0],
	["river_bank", Vector3(-668.0, NAN, 880.0), Vector3(-695.0, -37.6, 846.0), 62.0, 4.0],
	["waterfall_foot", Vector3(712.0, NAN, -828.0), Vector3(705.0, 27.0, -880.0), 62.0, 9.0],
]


func _initialize() -> void:
	_main.call_deferred()


func _main() -> void:
	var out := "res://captures/shots"
	var wanted := PackedStringArray()
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
		elif a.begins_with("--views="):
			wanted = a.trim_prefix("--views=").split(",", false)
	DirAccess.make_dir_recursive_absolute(out)
	var hub := (load(HUB) as PackedScene).instantiate() as Node3D
	hub.set_meta(&"flora_density", 0.25)
	hub.set_meta(&"flora_reach", 1200.0)   # the game's own reach (the tour's --preview stops at 900 m)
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
	var cam := Camera3D.new()
	cam.near = 0.05
	cam.far = 2200.0
	hub.add_child(cam)
	cam.make_current()
	if hub.has_method("set_terrain_camera"):
		hub.call("set_terrain_camera", cam)
	var terr := hub.get_node_or_null(^"Terrain/Terrain3D")
	var dn := hub.get_node_or_null(^"Sky/DayNight")
	for v: Array in VIEWS:
		var vname: String = v[0]
		if not wanted.is_empty() and not wanted.has(vname):
			continue
		var pos: Vector3 = v[1]
		if is_nan(pos.y):
			var data: Object = terr.get("data") if terr else null
			var h: float = data.call("get_height", Vector3(pos.x, 0.0, pos.z)) if data else 0.0
			pos.y = (0.0 if is_nan(h) else h) + float(v[4])
		cam.fov = v[3]
		cam.look_at_from_position(pos, v[2], Vector3.UP)
		if dn:
			dn.call("snap_to", 0.0)
		for _i in 6:
			cam.make_current()
			await process_frame
		var draws := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		var prims := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		img.save_png(out.path_join(vname + ".png"))
		print("SHOT %s draws %d tris %.2f M camera %s" % [vname, draws, float(prims) / 1000000.0, pos])
	quit(0)
