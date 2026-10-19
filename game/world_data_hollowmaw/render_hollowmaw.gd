# Renders check pictures of the Hollowmaw in the real look (sky, canyon terrain shader, toon water).
# Needs a renderer (xvfb + lavapipe works). One or two views per run is safest on the software renderer:
#   xvfb-run -a godot --rendering-driver vulkan --resolution 640x360 --path <project> \
#       --script res://world_data_hollowmaw/render_hollowmaw.gd -- --out /abs/prefix --only rim [--night 1]
# Views (world coords, river surface at the centre = 0; "ground" views put the eye above the terrain):
extends SceneTree

const VIEWS := {
	"aerial": {"pos": Vector3(1150, 1650, 1300), "look": Vector3(-250, 220, -250), "fov": 58.0},
	"rim": {"pos": Vector3(40, 0, 860.8), "ground": true, "look": Vector3(240, 140, -250), "fov": 70.0},
	"river_up": {"pos": Vector3(51, 0, 54), "ground": true, "eye": 1.7, "look": Vector3(260, 150, -300), "fov": 70.0},
	"strata": {"pos": Vector3(-250, 0, 255), "ground": true, "eye": 1.7, "look": Vector3(-250, 345, 520), "fov": 62.0},
	"diag_hi": {"pos": Vector3(40, 900, 1150), "look": Vector3(150, 200, -200), "fov": 60.0},
	"diag_up40": {"pos": Vector3(40, 0, 867), "ground": true, "eye": 40.0, "look": Vector3(200, 130, -330), "fov": 70.0},
	"diag_north": {"pos": Vector3(40, 0, -1310), "ground": true, "look": Vector3(40, 300, 0), "fov": 70.0},
	"pad_6": {"pos": Vector3(40, 0, 868), "ground": true, "eye": 6.0, "look": Vector3(240, 60, -250), "fov": 70.0},
	"pad_15": {"pos": Vector3(40, 0, 868), "ground": true, "eye": 15.0, "look": Vector3(240, 60, -250), "fov": 70.0},
	"diag_flat": {"pos": Vector3(40, 0, 867), "ground": true, "look": Vector3(40, 733, 0), "fov": 60.0},
	"waterfall": {"pos": Vector3(0, 0, 0), "ground": true, "eye": 1.7, "look": Vector3(0, 0, 0), "fov": 64.0, "creek_s": 192.0},
}

var out_prefix := "/tmp/hollowmaw_render"
var only: PackedStringArray = []
var scene_path := "res://world_data_hollowmaw/hollowmaw_world.tscn"
var night := 0.0
var plain := false
var hide_terrain := false
var near_plane := 0.3


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--out" and i + 1 < args.size():
			out_prefix = args[i + 1]
		if args[i] == "--only" and i + 1 < args.size():
			only = args[i + 1].split(",")
		if args[i] == "--scene" and i + 1 < args.size():
			scene_path = args[i + 1]
		if args[i] == "--night" and i + 1 < args.size():
			night = float(args[i + 1])
		if args[i] == "--near" and i + 1 < args.size():
			near_plane = float(args[i + 1])
		if args[i] == "--plain":
			plain = true
		if args[i] == "--hide_terrain":
			hide_terrain = true
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var world: Node3D = (load(scene_path) as PackedScene).instantiate()
	get_root().add_child(world)
	var drv = world.find_child("ShaderGlobals", true, false)
	if drv and night > 0.0:
		drv.set("night_override", night)
	var cam := Camera3D.new()
	cam.fov = 60
	cam.near = near_plane
	cam.far = 9000
	world.add_child(cam)
	cam.make_current()
	var terrain = world.find_child("Terrain3D", true, false)
	terrain.set_camera(cam)
	if plain:      # diagnostics: the shared look-kit terrain shader instead of the canyon one
		terrain.material.set("shader_override", load("res://look/anima_world/terrain3d_toon.gdshader"))
	if hide_terrain:
		terrain.visible = false
	var vps := {}
	var meta: Dictionary = {}
	var meta_path := "res://world_data_hollowmaw/source/region_meta.json"
	if FileAccess.file_exists(meta_path):
		meta = JSON.parse_string(FileAccess.get_file_as_string(meta_path))
		for v in meta["viewpoints"]:
			vps[v["name"]] = v
	for name in VIEWS:
		if only.size() > 0 and not only.has(name):
			continue
		var v: Dictionary = VIEWS[name]
		var p: Vector3 = v["pos"]
		var look: Vector3 = v["look"]
		if v.has("creek_s") and meta.has("creek"):
			# stand in the creek bed downstream of the plunge pool, looking up the slot at the waterfall
			for cpt in meta["creek"]["points_every_2m"]:
				if absf(float(cpt[4]) - float(v["creek_s"])) < 1.01:
					p = Vector3(float(cpt[0]), 0.0, float(cpt[1]))
			var wf: Dictionary = meta["waterfall"]
			look = Vector3(float(wf["lip_xz"][0]), 0.5 * (float(wf["top_m"]) + float(wf["bottom_m"])) - 1397.0, float(wf["lip_xz"][1]))
		if v.has("from_meta") and vps.has(v["from_meta"]):
			var m: Dictionary = vps[v["from_meta"]]
			p = Vector3(float(m["world"][0]), 0.0, float(m["world"][2]))
			look = Vector3(float(m["look_at"][0]), float(m["world"][1]) + 20.0, float(m["look_at"][1]))
		if v.get("ground", false):
			p.y = terrain.data.get_height(p) + float(v.get("eye", 1.7))
		cam.fov = float(v.get("fov", 60.0))
		cam.position = p
		cam.look_at(look)
		for k in 20:
			await process_frame
		await RenderingServer.frame_post_draw
		var img := get_root().get_texture().get_image()
		var path: String = out_prefix + "_" + name + ("_night" if night > 0.0 else "") + ("_plain" if plain else "") + ("_noterrain" if hide_terrain else "") + ".png"
		img.save_png(path)
		print("RENDER ", path, " eye ", p)
	quit(0)
