extends SceneTree
## Void glass preview pictures (voidglass, Oct 12, 2026), from scenes/tests/void_glass_test.tscn:
## the three layers built up step by step on the pillar, each object at 3 distances (pull 0, 0.5, 1; the real
## VoidPull drives the value from the stand-in player), a day/night pair and close-ups of the inside.
##   xvfb-run -a godot --rendering-driver vulkan --resolution 640x360 --path <proj>
##     --script res://scenes/tests/void_glass_shots.gd -- --out=<dir> [--only=<prefix>]

const SCENE := "res://scenes/tests/void_glass_test.tscn"
const FAR_AWAY := Vector3(0, 1, 400)

var out_dir := "/tmp/void_shots"
var only := ""
var scene: Node3D
var cam: Camera3D
var probe: Node3D


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
		elif a.begins_with("--only="):
			only = a.substr(7)
	DirAccess.make_dir_recursive_absolute(out_dir)
	create_timer(540.0).timeout.connect(func() -> void:   # watchdog: never hang a shared render slot
		print("VOIDSHOTS TIMEOUT")
		quit(1))
	_run.call_deferred()


func _run() -> void:
	scene = (load(SCENE) as PackedScene).instantiate() as Node3D
	scene.set("auto_tour", false)
	root.add_child(scene)
	current_scene = scene
	cam = scene.get_node("Camera3D")
	probe = scene.get_node("PlayerProbe")
	var dn := scene.get_node("Sky/DayNight")
	dn.call("snap_to", 0.0)
	for _i in 10:
		await process_frame
	var pillar := scene.get_node("Pillar") as MeshInstance3D
	var mat := pillar.get_surface_override_material(0) as ShaderMaterial

	# 1) the layers built up on the pillar (pull 0: the player stays far away)
	if _want("a"):
		var keep_core: Variant = mat.get_shader_parameter("core_amount")   # null = the shader's default
		var keep_gal: Variant = mat.get_shader_parameter("galaxy_amount")
		_view(Vector3(0, 2.3, 0), Vector3(0.25, 0.1, 1.0), 3.0, false)
		mat.set_shader_parameter("core_amount", 0.0)
		mat.set_shader_parameter("galaxy_amount", 0.0)
		await _shot("a1_layer_surface_only")
		mat.set_shader_parameter("galaxy_amount", 1.0)
		mat.set_shader_parameter("core_amount", 0.0)
		await _shot("a2_layer_galaxy_deep")
		mat.set_shader_parameter("core_amount", 1.0)
		await _shot("a3_layer_core_added")
		mat.set_shader_parameter("core_amount", keep_core)
		mat.set_shader_parameter("galaxy_amount", keep_gal)
		_view(Vector3(0, 2.3, 0), Vector3(0.25, 0.1, 1.0), 3.0, true)
		await _settle_pull(pillar, 1.0)
		await _shot("a4_final_with_pull")

	# 2) each object at 3 distances; the player stands at the camera, so VoidPull sets the pull
	var objs := [
		["pillar", pillar, Vector3(0, 2.2, 0), Vector3(0.15, 0.12, 1.0)],
		["rock", scene.get_node("Rock/rock_medium_outcrop_stone"), Vector3(4.2, 0.6, 1.6), Vector3(0.45, 0.45, 1.0)],
		["tree", scene.get_node("Tree/lantern_twist_wood"), Vector3(-8.2, 3.0, -2.6), Vector3(0.35, 0.05, 1.0)],
	]
	if _want("b"):
		var n := 0
		for o: Array in objs:
			for want: float in [0.0, 0.5, 1.0]:
				n += 1
				var geo := o[1] as GeometryInstance3D
				var d := _distance_for(geo, o[2], o[3], want)
				_view(o[2], o[3], d, true)
				var got := await _settle_pull(geo, want)
				await _shot("b%d_%s_pull_%s" % [n, o[0], str(snappedf(got, 0.01))])

	# 3) day and night, all three together, pull 0
	if _want("c"):
		for mood: String in ["day", "night"]:
			dn.call("snap_to", 0.0 if mood == "day" else 1.0)
			cam.global_position = Vector3(-1.8, 3.6, 16.5)
			cam.look_at(Vector3(-1.8, 3.0, 0.0), Vector3.UP)
			probe.global_position = FAR_AWAY
			await _settle_pull(pillar, 0.0)
			await _shot("c_%s_wide" % mood)
		dn.call("snap_to", 0.0)

	# 4) close-ups of the inside: pillar face by night (full pull) and the tree trunk by day
	if _want("d"):
		dn.call("snap_to", 1.0)
		_view(Vector3(0, 2.0, 0), Vector3(0.05, 0.0, 1.0), 1.15, true)
		await _settle_pull(pillar, 1.0)
		await _shot("d1_inside_pillar_night")
		dn.call("snap_to", 0.0)
		_view(Vector3(-8.2, 2.2, -2.6), Vector3(0.3, 0.05, 1.0), 2.4, true)
		await _settle_pull(scene.get_node("Tree/lantern_twist_wood"), 1.0)
		await _shot("d2_inside_trunk_day")
		_view(Vector3(0, 2.0, 0), Vector3(0.05, 0.0, 1.0), 1.15, false)
		await _settle_pull(pillar, 0.0)
		await _shot("d3_inside_pillar_day_rest")
	print("VOIDSHOTS DONE ", out_dir)
	quit()


func _want(prefix: String) -> bool:
	return only == "" or only.contains(prefix)


func _view(target: Vector3, dir: Vector3, d: float, player_at_camera: bool) -> void:
	cam.global_position = target + dir.normalized() * d
	cam.look_at(target, Vector3.UP)
	probe.global_position = cam.global_position if player_at_camera else FAR_AWAY


## Camera distance (from the look-at point) where the piece's VoidPull asks for `want` pull.
func _distance_for(geo: Node, target: Vector3, dir: Vector3, want: float) -> float:
	var vp := geo.get_node("VoidPull")
	var lo := 0.6
	var hi := 40.0
	for _i in 30:
		var mid := (lo + hi) * 0.5
		probe.global_position = target + dir.normalized() * mid
		var p: float = vp.call("target_for", vp.call("player_distance"))
		if p > want + 0.001 or (want >= 1.0 and p >= 1.0):
			lo = mid
		else:
			hi = mid
	var d := (lo + hi) * 0.5
	if want <= 0.0:
		d += 1.5
	return d


func _settle_pull(geo: Node, want: float) -> float:
	var vp := geo.get_node("VoidPull")
	for _i in 240:
		await process_frame
		if absf(float(vp.get("pull")) - want) < 0.03:
			break
	return float(vp.get("pull"))


func _shot(name: String) -> void:
	for _i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png(out_dir.path_join(name + ".png"))
	print("VOIDSHOTS saved ", name)
