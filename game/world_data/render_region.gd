# Renders check images of the imported hub region (needs a real renderer, e.g. xvfb + lavapipe):
#   xvfb-run -a godot --rendering-driver vulkan --resolution 640x360 --path <project> \
#       --script res://world_data/render_region.gd -- --out /abs/prefix
# Adds simple flat water planes so rivers and lakes read; no trees or props.
extends SceneTree

const VIEWS := [
	# name, camera position, look-at target (world coords, garage origin = 0,0,0)
	["clearing_looking_north", Vector3(0, 9, 70), Vector3(0, 30, -900)],
	["aerial_southwest", Vector3(-1700, 650, 1900), Vector3(200, -30, 200)],
	["waterfall_cliff", Vector3(640, 48, -650), Vector3(705, 50, -900)],
	["river_from_bluff", Vector3(-520, 20, 470), Vector3(-640, -40, 820)],
]

var out_prefix := "/tmp/region_render"
var only: PackedStringArray = []


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--out" and i + 1 < args.size():
			out_prefix = args[i + 1]
		if args[i] == "--only" and i + 1 < args.size():
			only = args[i + 1].split(",")
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _water(y: float, size: Vector2, at: Vector2, col: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = size
	m.mesh = pm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = 0.15
	mat.metallic_specular = 0.6
	m.material_override = mat
	m.position = Vector3(at.x, y, at.y)
	return m


func _run() -> void:
	var root := Node3D.new()
	get_root().add_child(root)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.25, 0.55, 0.95)
	psm.sky_horizon_color = Color(0.75, 0.88, 1.0)
	psm.ground_horizon_color = Color(0.6, 0.75, 0.8)
	sky.sky_material = psm
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_energy = 0.8
	e.fog_enabled = true
	e.fog_light_color = Color(0.7, 0.85, 1.0)
	e.fog_density = 0.00012
	env.environment = e
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -35, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	root.add_child(sun)
	var region: Node3D = (load("res://world_data/region.tscn") as PackedScene).instantiate()
	root.add_child(region)
	root.add_child(_water(-38.0, Vector2(4096, 4096), Vector2(0, 0), Color(0.17, 0.62, 0.72)))
	root.add_child(_water(-37.0, Vector2(4096, 1400), Vector2(0, 900), Color(0.24, 0.66, 0.57)))
	var pool := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 27.0
	cyl.bottom_radius = 27.0
	cyl.height = 0.2
	pool.mesh = cyl
	var pm := StandardMaterial3D.new()
	pm.albedo_color = Color(0.3, 0.78, 0.86)
	pool.material_override = pm
	var meta = JSON.parse_string(FileAccess.get_file_as_string("res://world_data/source/region_meta.json"))
	var wf = meta["waterfall"]
	pool.position = Vector3(wf["pool_centre"][0], wf["pool_water_level_m"] - 60.0 - 0.1, wf["pool_centre"][1] + 26.0)
	root.add_child(pool)
	var cam := Camera3D.new()
	cam.fov = 62
	cam.far = 6000
	root.add_child(cam)
	var terrain = region.get_node("Terrain3D")
	terrain.set_camera(cam)
	for v in VIEWS:
		if only.size() > 0 and not only.has(v[0]):
			continue
		cam.position = v[1]
		cam.look_at(v[2])
		for k in 12:
			await process_frame
		await RenderingServer.frame_post_draw
		var img := get_root().get_texture().get_image()
		var p: String = out_prefix + "_" + v[0] + ".png"
		img.save_png(p)
		print("RENDER ", p)
	quit(0)
