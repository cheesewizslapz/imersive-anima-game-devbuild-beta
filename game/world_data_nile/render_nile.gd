# Renders check pictures of the Nile region in the real look (sky, toon terrain, toon water).
# Needs a renderer (xvfb + lavapipe works). One view per run is safest on the software renderer:
#   xvfb-run -a godot --rendering-driver vulkan --resolution 640x360 --path <project> \
#       --script res://world_data_nile/render_nile.gd -- --out /abs/prefix --only aerial
# Views (world coords, settlement centre = 0,0,0; "ground" views put the eye 1.7 m above the terrain):
extends SceneTree

const VIEWS := {
	"aerial": {"pos": Vector3(820, 640, 900), "look": Vector3(-620, -10, -160)},
	"river_ground": {"pos": Vector3(590, 0, 160), "ground": true, "look": Vector3(140, 3, -40), "fov": 48.0},
	"arrival": {"pos": Vector3(-560, 0, -45), "ground": true, "look": Vector3(-1150, 44, -175)},
	"plateau_rim": {"pos": Vector3(-945, 0, -150), "ground": true, "eye": 6.0, "look": Vector3(250, -8, 40)},
	"escarpment": {"pos": Vector3(1745, 0, -120), "ground": true, "eye": 4.0, "look": Vector3(-500, 0, -60)},
	"city_low_aerial": {"pos": Vector3(470, 70, 330), "look": Vector3(-160, 4, -30), "fov": 55.0},
}

var out_prefix := "/tmp/nile_render"
var only: PackedStringArray = []
var scene_path := "res://world_data_nile/nile_world.tscn"


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--out" and i + 1 < args.size():
			out_prefix = args[i + 1]
		if args[i] == "--only" and i + 1 < args.size():
			only = args[i + 1].split(",")
		if args[i] == "--scene" and i + 1 < args.size():
			scene_path = args[i + 1]
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var world: Node3D = (load(scene_path) as PackedScene).instantiate()
	get_root().add_child(world)
	var cam := Camera3D.new()
	cam.fov = 60
	cam.near = 0.3
	cam.far = 9000
	world.add_child(cam)
	cam.make_current()
	var terrain = world.find_child("Terrain3D", true, false)
	terrain.set_camera(cam)
	for name in VIEWS:
		if only.size() > 0 and not only.has(name):
			continue
		var v: Dictionary = VIEWS[name]
		var p: Vector3 = v["pos"]
		if v.get("ground", false):
			p.y = terrain.data.get_height(p) + float(v.get("eye", 1.7))
		cam.fov = float(v.get("fov", 60.0))
		cam.position = p
		cam.look_at(v["look"])
		for k in 16:
			await process_frame
		await RenderingServer.frame_post_draw
		var img := get_root().get_texture().get_image()
		var path: String = out_prefix + "_" + name + ".png"
		img.save_png(path)
		print("RENDER ", path, " eye ", p)
	quit(0)
