extends Node
## World Tree v2 look test (world-build, Oct 14 2026): loads the real hub, drops the World Tree v2 draft on its pinned
## spot (-1859, -1220) on TODAY's ground (the 290 m plateau is not built yet), and shoots it from far away, from the hub
## town, from the garage clearing and near the base. Test only: the live layout is not changed.
## Saves captures/tree/<name>.png and prints TREE lines.
const TREE := "res://assets/props_night/world_tree/world_tree_v2.glb"
const SPOT := Vector2(-1859.0, -1220.0)
const VIEWS := [
	# [name, camera position (y = metres above the ground there), look-at height on the tree]
	["far_3500m_east", Vector2(1500.0, -400.0), 120.0, 500.0],
	["from_hub_town", Vector2(648.0, -632.0), 30.0, 500.0],
	["from_garage_clearing", Vector2(0.0, 40.0), 4.0, 500.0],
	["from_elf_camp", Vector2(-1864.0, -376.0), 3.0, 500.0],
	["base_800m", Vector2(-1859.0, -420.0), 6.0, 150.0],
]

func _ready() -> void:
	_run()

func _run() -> void:
	await get_tree().process_frame
	var hub: Node3D = (load("res://scenes/hub/hub_main.tscn") as PackedScene).instantiate()
	add_child(hub)
	for _i in 120:
		await get_tree().physics_frame
	var td: Object = null
	for t: Node in hub.find_children("*", "Terrain3D", true, false):
		td = t.get("data")
	var g := func(x: float, z: float) -> float:
		var h: Variant = td.call("get_height", Vector3(x, 0, z)) if td else 0.0
		return float(h) if h != null and not is_nan(float(h)) else 0.0
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var err := doc.append_from_file(ProjectSettings.globalize_path(TREE), st)
	if err != OK:
		print("TREE load failed ", error_string(err)); get_tree().quit(); return
	var tree: Node3D = doc.generate_scene(st)
	hub.add_child(tree)
	var base: float = g.call(SPOT.x, SPOT.y)
	tree.global_position = Vector3(SPOT.x, base - 10.0, SPOT.y)
	tree.rotation.y = deg_to_rad(180.0)   # door (+Z in the file) turned to face south, toward the elf camp and the plains
	for gi: Node in tree.find_children("*", "GeometryInstance3D", true, false):
		(gi as GeometryInstance3D).visibility_range_end = 0.0
		(gi as GeometryInstance3D).extra_cull_margin = 200.0
	print("TREE placed at ground ", base)
	var player: Node3D = hub.get_node("Player")
	var cam := Camera3D.new()
	cam.far = 9000.0
	cam.fov = 60.0
	hub.add_child(cam)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://captures/tree"))
	for v: Array in VIEWS:
		var p2: Vector2 = v[1]
		var cy: float = g.call(p2.x, p2.y) + float(v[2])
		cam.global_position = Vector3(p2.x, cy, p2.y)
		cam.look_at(Vector3(SPOT.x, base + float(v[3]), SPOT.y), Vector3.UP)
		cam.current = true
		var stand := Vector2(p2.x, p2.y).lerp(SPOT, 0.004)
		for _f in 150:
			player.global_position = Vector3(stand.x, float(g.call(stand.x, stand.y)) + 1.0, stand.y)
			await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://captures/tree/%s.png" % v[0]))
		print("TREE shot ", v[0], " distance ", int(Vector2(p2.x, p2.y).distance_to(SPOT)))
	print("TREE DONE")
	get_tree().quit()
