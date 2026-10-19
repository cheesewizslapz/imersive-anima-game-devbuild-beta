# Renders check pictures of the Skyspine region in the real look (altitude sky, toon terrain, ice, water).
# Needs a renderer (xvfb + lavapipe works). One view per run is safest on the software renderer:
#   xvfb-run -a godot --rendering-driver vulkan --resolution 640x360 --path <project> \
#       --script res://world_data_skyspine/render_skyspine.gd -- --out /abs/prefix --only arrival [--night 1]
# Views (world coords, lake centre = 0,0,0; "ground" views put the eye above the terrain):
extends SceneTree

const VIEWS := {
	"aerial": {"pos": Vector3(1500, 1650, 2700), "look": Vector3(-60, 380, -620), "fov": 55.0},
	"arrival": {"marker": "Markers/ArrivalPoint", "fwd": 17.0, "eye": 1.7, "look_marker": "Markers/Summit", "look_dy": -420.0, "fov": 62.0},
	"ridge": {"marker": "Markers/Viewpoints/WestRidgeKnife", "eye": 7.0, "look_marker": "Markers/Summit", "look_dy": -140.0},
	"lake": {"marker": "Markers/Viewpoints/LakeSouthShore", "eye": 1.7, "look": Vector3(60, 330, -900), "fov": 62.0},
	"falls": {"marker": "Markers/Viewpoints/FallsAlcove", "eye": 1.7, "look_marker": "Markers/FrozenWaterfallTop", "look_dy": -40.0, "fov": 70.0},
}

var out_prefix := "/tmp/skyspine_render"
var only: PackedStringArray = []
var night := 0.0
var scene_path := "res://world_data_skyspine/skyspine_world.tscn"


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--out" and i + 1 < args.size():
			out_prefix = args[i + 1]
		if args[i] == "--only" and i + 1 < args.size():
			only = args[i + 1].split(",")
		if args[i] == "--night" and i + 1 < args.size():
			night = float(args[i + 1])
		if args[i] == "--scene" and i + 1 < args.size():
			scene_path = args[i + 1]
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var world: Node3D = (load(scene_path) as PackedScene).instantiate()
	get_root().add_child(world)
	var drv := world.find_child("ShaderGlobals", true, false)
	if drv and night > 0.0:
		drv.set("night_override", night)
	var cam := Camera3D.new()
	cam.fov = 60
	cam.near = 0.3
	cam.far = 14000
	world.add_child(cam)
	cam.make_current()
	var terrain = world.find_child("Terrain3D", true, false)
	terrain.set_camera(cam)
	var region := world.find_child("SkyspineRegion", true, false)
	for name in VIEWS:
		if only.size() > 0 and not only.has(name):
			continue
		var v: Dictionary = VIEWS[name]
		var p: Vector3 = v.get("pos", Vector3.ZERO)
		if v.has("marker"):
			var mk: Node3D = region.get_node(v["marker"])
			p = mk.global_position
			if v.has("fwd"):
				p += -mk.global_transform.basis.z * float(v["fwd"])
			p.y = terrain.data.get_height(p) + float(v.get("eye", 1.7))
		var look: Vector3 = v.get("look", Vector3.ZERO)
		if v.has("look_marker"):
			look = (region.get_node(v["look_marker"]) as Node3D).global_position + Vector3(0, float(v.get("look_dy", 0.0)), 0)
		cam.fov = float(v.get("fov", 60.0))
		cam.position = p
		cam.look_at(look)
		for k in 24:
			await process_frame
		await RenderingServer.frame_post_draw
		var img := get_root().get_texture().get_image()
		var path: String = out_prefix + "_" + name + (("_night") if night > 0.0 else "") + ".png"
		img.save_png(path)
		print("RENDER ", path, " eye ", p)
	quit(0)
