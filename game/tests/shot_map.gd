extends SceneTree
## Picture of the M map UI on its own (Claude, Oct 11, 2026; v2 by the map helper): a stand-in player, map open,
## one place hovered. usage: xvfb-run godot --rendering-driver vulkan --resolution 1920x1061 --path <proj>
##   --script res://tests/shot_map.gd -- --out /abs/file.png [--region hub|nile|skyspine|hollowmaw]
##   [--zoom <times the zoomed-out view>] [--at <x> <z>] [--player <x> <z>] [--hover <place index>]

func _initialize() -> void:
	_run.call_deferred()


func _arg(args: PackedStringArray, key: String, n: int = 1) -> PackedStringArray:
	var i := args.find(key)
	if i < 0 or i + n >= args.size():
		return PackedStringArray()
	return args.slice(i + 1, i + 1 + n)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var out := "/tmp/map_shot.png"
	if not _arg(args, "--out").is_empty():
		out = _arg(args, "--out")[0]
	var region := "hub" if _arg(args, "--region").is_empty() else _arg(args, "--region")[0]
	var world := Node3D.new()
	root.add_child(world)
	var s := GDScript.new()
	s.source_code = "extends Node3D\nvar controls_enabled: bool = true\n"
	s.reload()
	var pl := Node3D.new()
	pl.set_script(s)
	pl.add_to_group(&"player")
	world.add_child(pl)
	var pp := _arg(args, "--player", 2)
	pl.global_position = Vector3(float(pp[0]), 0, float(pp[1])) if pp.size() == 2 else Vector3(2, 0, 40)
	var cam := Camera3D.new()
	world.add_child(cam)
	cam.current = true
	cam.global_position = pl.global_position + Vector3(0, 2, 4)
	cam.rotation.y = deg_to_rad(35.0)
	var map: CanvasLayer = load("res://scripts/world_map_ui.gd").new()
	map.set("region_id", region)
	world.add_child(map)
	var w := 0
	while not bool(map.call("is_loaded")) and w < 600:
		await process_frame
		w += 1
	map.call("set_open", true)
	await process_frame
	var zf := _arg(args, "--zoom")
	if not zf.is_empty():
		map.set("_zoom", float(map.call("_min_zoom")) * float(zf[0]))
	var at := _arg(args, "--at", 2)
	if at.size() == 2:
		map.set("_center", map.call("_xz_to_img", float(at[0]), float(at[1])))
	var hv := _arg(args, "--hover")
	map.set("_hover", int(hv[0]) if not hv.is_empty() else -1)
	for _f in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out)
	print("SHOT ", out)
	quit()
