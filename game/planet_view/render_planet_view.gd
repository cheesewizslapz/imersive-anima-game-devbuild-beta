# Renders check pictures of the planet views (needs a renderer; xvfb + lavapipe works):
#   xvfb-run -a godot --rendering-driver vulkan --resolution 640x360 --path <project> \
#       --script res://planet_view/render_planet_view.gd -- --out /abs/prefix --only globe,globe_holo,map
extends SceneTree

var out_prefix := "/tmp/planet_view"
var only: PackedStringArray = []


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--out" and i + 1 < args.size():
			out_prefix = args[i + 1]
		if args[i] == "--only" and i + 1 < args.size():
			only = args[i + 1].split(",")
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _env(bg: Color) -> WorldEnvironment:
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = bg
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.5, 0.5, 0.6)
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	e.glow_enabled = true
	e.glow_hdr_threshold = 1.0
	e.glow_intensity = 0.6
	e.glow_bloom = 0.0
	we.environment = e
	return we


func _shoot(name: String, cam: Camera3D) -> void:
	for k in 14:
		await process_frame
	await RenderingServer.frame_post_draw
	var path := out_prefix + "_" + name + ".png"
	get_root().get_texture().get_image().save_png(path)
	print("RENDER ", path)


func _run() -> void:
	var glob := Node.new()
	glob.set_script(load("res://look/anima_toon/shader_globals_driver.gd"))
	get_root().add_child(glob)
	var cam := Camera3D.new()
	get_root().add_child(cam)
	cam.make_current()
	if only.is_empty() or only.has("globe"):
		var root := Node3D.new()
		get_root().add_child(root)
		root.add_child(_env(Color(0.015, 0.02, 0.06)))
		var g: Node3D = (load("res://planet_view/globe.tscn") as PackedScene).instantiate()
		g.set("show_labels", true)
		g.set("spinning", false)
		root.add_child(g)
		cam.fov = 40
		cam.position = Vector3(0.0, 0.55, 3.35)
		cam.look_at(Vector3(0.0, 0.05, 0.0))
		await _shoot("globe", cam)
		root.queue_free()
		await process_frame
	if only.is_empty() or only.has("globe_holo"):
		var root := Node3D.new()
		get_root().add_child(root)
		root.add_child(_env(Color(0.05, 0.045, 0.07)))
		var g: Node3D = (load("res://planet_view/globe_holo.tscn") as PackedScene).instantiate()
		g.set("spinning", false)
		root.add_child(g)
		cam.fov = 40
		cam.position = Vector3(0.0, 0.45, 2.0)
		cam.look_at(Vector3(0.0, 0.0, 0.0))
		await _shoot("globe_holo", cam)
		root.queue_free()
		await process_frame
	if only.is_empty() or only.has("map"):
		var root := Node3D.new()
		get_root().add_child(root)
		root.add_child(_env(Color(0.05, 0.045, 0.07)))
		var m: Node3D = (load("res://planet_view/world_map.tscn") as PackedScene).instantiate()
		m.set("show_labels", true)
		root.add_child(m)
		cam.fov = 45
		cam.position = Vector3(0.0, 1.25, 1.55)
		cam.look_at(Vector3(0.0, 0.0, 0.05))
		await _shoot("map", cam)
	quit(0)
