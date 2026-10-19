# Check pictures of a region with and without its backdrop (Claude, Oct 11, 2026). Needs a renderer
# (xvfb + lavapipe works); one view per run is safest on the software renderer:
#   xvfb-run -a godot --rendering-driver vulkan --resolution 640x360 --path <project> \
#       --script res://world_backdrop/tools/render_views.gd -- --region hub --view aerial --backdrop 1 --out /abs/x.png
# Regions: "nile" loads res://world_data_nile/nile_world.tscn; "hub" builds a light hub world (sky, sun, the
# Terrain3D region with the game's material, the river and lake water) without the garage, plants or creatures.
# --night 1 renders at night (sets the night_amount global and the world mood). --far 1500 --raise 0 checks the
# backdrop inside a short camera far plane (the backdrop squeezes itself in; the region's own ground is cut).
extends SceneTree

const VIEWS := {
	"hub": {
		"aerial": {"pos": Vector3(900, 1400, 2900), "look": Vector3(-1500, 0, -3800), "fov": 60.0},
		"edge": {"pos": Vector3(690.0, 0, -880.0), "ground": true, "eye": 1.7, "look": Vector3(300, 30, 4000), "fov": 60.0},
		"plateau_north": {"pos": Vector3(250.0, 0, -1720.0), "ground": true, "eye": 1.7, "look": Vector3(400, 84, -6000), "fov": 60.0},
		"bluff": {"pos": Vector3(-1518.3, 0, 545.0), "ground": true, "eye": 8.0, "look": Vector3(-3600, -30, 1300), "fov": 60.0},
		"high": {"pos": Vector3(0, 3200, 5200), "look": Vector3(0, 0, -6000), "fov": 60.0},
		"seam_w": {"pos": Vector3(-1750, 0, 300), "ground": true, "eye": 60.0, "look": Vector3(-2600, -10, 300), "fov": 50.0},
		"close_river": {"pos": Vector3(-1960, 0, 1060), "ground": true, "eye": 3.0, "look": Vector3(-2700, -40, 1250), "fov": 60.0},
		"close_land": {"pos": Vector3(-1985, 0, -300), "ground": true, "eye": 1.7, "look": Vector3(-2800, 0, -300), "fov": 60.0},
	},
	"skyspine": {
		"east": {"pos": Vector3(0, 3200, 0), "look": Vector3(30000, 2600, 0), "fov": 50.0},
		"north": {"pos": Vector3(0, 3200, 0), "look": Vector3(0, 2600, -30000), "fov": 50.0},
		"west": {"pos": Vector3(0, 3200, 0), "look": Vector3(-30000, 2600, 0), "fov": 50.0},
		"valley_north": {"pos": Vector3(0, 250, 0), "look": Vector3(0, 1800, -30000), "fov": 60.0},
		"valley_west": {"pos": Vector3(0, 250, 0), "look": Vector3(-30000, 1600, 0), "fov": 60.0},
	},
	"hollowmaw": {
		"west": {"pos": Vector3(0, 900, 0), "look": Vector3(-30000, 500, 0), "fov": 60.0},
	},
	"nile": {
		"aerial": {"pos": Vector3(1400, 1200, 1900), "look": Vector3(-900, 0, -900), "fov": 60.0},
		"edge": {"pos": Vector3(712.0, 0, -1470.0), "ground": true, "eye": 1.7, "look": Vector3(900, -6, -2400), "fov": 60.0},
		"high": {"pos": Vector3(0, 3200, 5200), "look": Vector3(0, 0, -6000), "fov": 60.0},
		"seam_w": {"pos": Vector3(-1750, 0, -600), "ground": true, "eye": 60.0, "look": Vector3(-2600, -10, -600), "fov": 50.0},
	},
}

var opt := {"region": "hub", "view": "aerial", "backdrop": "1", "out": "/tmp/backdrop_view.png", "night": "0"}


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	for i in range(0, args.size() - 1):
		if args[i].begins_with("--"):
			opt[args[i].substr(2)] = args[i + 1]
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var region: String = opt["region"]
	var root := Node3D.new()
	root.name = "PreviewRoot"
	get_root().add_child(root)
	var terrain: Node = null
	if region in ["skyspine", "hollowmaw"]:
		terrain = _hub_world(root, false)      # draft check: the backdrop alone under the same sky
		var we := root.find_children("*", "WorldEnvironment", true, false)
		if we.size() > 0:                      # mountain air: thinner haze than the jungle hub's
			var env: Environment = (we[0] as WorldEnvironment).environment.duplicate()
			env.fog_density = 0.25
			env.fog_depth_begin = 600.0
			env.fog_depth_end = 6000.0
			(we[0] as WorldEnvironment).environment = env
	elif region == "nile":
		var w: Node3D = (load("res://world_data_nile/nile_world.tscn") as PackedScene).instantiate()
		root.add_child(w)
		terrain = w.find_child("Terrain3D", true, false)
	else:
		terrain = _hub_world(root)
	if opt["backdrop"] == "1":
		var bd: Node = (load("res://world_backdrop/backdrop_%s.tscn" % region) as PackedScene).instantiate()
		if opt.has("raise"):
			bd.set("camera_far_m", float(opt["raise"]))     # 0 = leave the camera's far plane alone
		root.add_child(bd)
	var night := float(opt["night"])
	var mood: Node = root.find_child("WorldMood", true, false)
	for n: Node in root.find_children("*", "Node", true, false):
		if n.get("night_override") != null:
			n.set("night_override", night if night > 0.0 else -1.0)
	var sun_node := root.find_child("Sun", true, false) as DirectionalLight3D
	if sun_node and night > 0.0:      # moonlight, like the life systems' day/night controller does
		sun_node.light_color = Color(0.58, 0.62, 0.98)
		sun_node.light_energy = lerpf(1.25, 0.35, night)
	var cam := Camera3D.new()
	cam.near = 0.3
	cam.far = float(opt.get("far", "9000"))
	root.add_child(cam)
	cam.make_current()
	if terrain:
		terrain.call("set_camera", cam)
	var v: Dictionary = VIEWS[region][opt["view"]]
	var p: Vector3 = v["pos"]
	cam.fov = float(v.get("fov", 60.0))
	for k in 6:
		await process_frame
	if v.get("ground", false) and terrain:
		p.y = terrain.get("data").call("get_height", p) + float(v.get("eye", 1.7))
	cam.position = p
	cam.look_at(v["look"])
	for k in 18:
		RenderingServer.global_shader_parameter_set("night_amount", night)
		if mood and mood.has_method("apply"):
			mood.call("apply", night)
		await process_frame
	await RenderingServer.frame_post_draw
	var img := get_root().get_texture().get_image()
	img.save_png(opt["out"])
	print("RENDER ", opt["out"], " eye ", p, " far ", cam.far)
	quit(0)


func _hub_world(root: Node3D, with_terrain := true) -> Node:
	var env := WorldEnvironment.new()
	env.environment = load("res://look/anima_world/anime_world_environment.tres")
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.transform = Transform3D(Basis(Vector3(0.81915206, 0, 0.57357645), Vector3(0.4967318, 0.49999997, -0.70940655),
			Vector3(-0.2867882, 0.86602545, 0.409576)), Vector3.ZERO)
	sun.light_color = Color(1, 0.95, 0.86)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	root.add_child(sun)
	var glob := Node.new()
	glob.set_script(load("res://look/anima_toon/shader_globals_driver.gd"))
	glob.name = "ShaderGlobals"
	root.add_child(glob)
	var mood := Node.new()
	mood.set_script(load("res://look/anima_world/world_mood.gd"))
	mood.name = "WorldMood"
	root.add_child(mood)
	if not with_terrain:
		return null
	var t: Node3D = ClassDB.instantiate("Terrain3D")
	t.name = "Terrain3D"
	t.set("data_directory", "res://world_data/region_data")
	t.set("material", load("res://world_data/hub_terrain_material.tres"))
	t.set("assets", load("res://world_data/hub_terrain_assets.tres"))
	root.add_child(t)
	for w in [["river", "water_river"], ["oxbow", "water_oxbow"], ["stream", "water_stream"], ["pool", "water_pool"]]:
		var mi := MeshInstance3D.new()
		mi.mesh = load("res://assets/generated/water/%s.res" % w[0])
		mi.material_override = load("res://assets/generated/water/%s.tres" % w[1])
		root.add_child(mi)
	return t
