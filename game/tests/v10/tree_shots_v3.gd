extends Node
## World Tree v3 in the live layout (world-build, Oct 14 2026): shots with a camera set up like the player's
## (12 km draw distance, 60 deg, about head height), from places across the map. Saves captures/tree/v3_<name>.png.
const SPOT := Vector2(-1859.0, -1220.0)
const VIEWS := [
	# [name, where (x, z), camera height above ground, look at this height on the tree]
	["from_garage", Vector2(0.0, 40.0), 2.0, 2500.0],
	["from_hub", Vector2(648.0, -632.0), 2.0, 2500.0],
	["from_tower_hills", Vector2(2920.0, 2088.0), 2.0, 2000.0],
	["from_fish_town", Vector2(-3000.0, 1950.0), 2.0, 2500.0],
	["from_asgard_foot", Vector2(-1992.0, -2904.0), 2.0, 2500.0],
	["entrance_400m", Vector2(-1859.0 + 0.974 * 1090.0, -1220.0 + 0.228 * 1090.0), 2.0, 300.0],
	["elf_camp_roots", Vector2(-1864.0, -376.0), 2.0, 800.0],
	["inside_chamber", Vector2(-1859.0, -1220.0), 2.0, 300.0],
	# Oct 14 evening: the clearing (terrace in front of the doorway, ground lowered inside the trunk)
	["door_terrace", Vector2(-1859.0 + 0.974 * 800.0, -1220.0 + 0.228 * 800.0), 2.0, 120.0],
	["in_tunnel", Vector2(-1859.0 + 0.974 * 520.0, -1220.0 + 0.228 * 520.0), 2.0, 40.0],
]
## ONLY_VIEWS: when not empty, shoot just these
const ONLY_VIEWS := ["door_terrace", "in_tunnel", "inside_chamber"]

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
	var lw := hub.get_node_or_null(^"Terrain/LayoutWorld")
	for _i in 300:
		await get_tree().process_frame
	print("TREE3 layout props ", lw.get("placed_props") if lw else -1)
	var player: Node3D = hub.get_node("Player")
	var cam := Camera3D.new()
	cam.far = 12000.0
	cam.fov = 70.0
	hub.add_child(cam)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://captures/tree"))
	var base: float = g.call(SPOT.x, SPOT.y)
	for v: Array in VIEWS:
		if not ONLY_VIEWS.is_empty() and not (str(v[0]) in ONLY_VIEWS):
			continue
		var p2: Vector2 = v[1]
		var y: float = g.call(p2.x, p2.y) + float(v[2])
		if v[0] == "inside_chamber" or v[0] == "in_tunnel":
			y = 316.72 + 2.0   # the tunnel and chamber floor (prop y + local -6), not the terrain
		if v[0] == "door_terrace":
			y = 316.4 + 2.0
		cam.global_position = Vector3(p2.x, y, p2.y)
		var look := Vector3(SPOT.x, base + float(v[3]), SPOT.y)
		if v[0] == "inside_chamber":
			look = Vector3(SPOT.x + 0.974 * 200.0, base + 300.0, SPOT.y + 0.228 * 200.0)
		if v[0] == "in_tunnel":
			look = Vector3(SPOT.x, 316.72 + 30.0, SPOT.y)
		cam.look_at(look, Vector3.UP)
		cam.current = true
		var stand := p2.lerp(SPOT, 0.002) if v[0] != "inside_chamber" else p2 + Vector2(40, 0)
		for _f in 150:
			player.global_position = Vector3(stand.x, float(g.call(stand.x, stand.y)) + 1.0, stand.y) if not (v[0] in ["inside_chamber", "in_tunnel"]) else Vector3(stand.x, y, stand.y)
			await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://captures/tree/v3_%s.png" % v[0]))
		print("TREE3 shot ", v[0], " ", int(p2.distance_to(SPOT)), " m, fps ", Engine.get_frames_per_second())
	print("TREE3 DONE")
	get_tree().quit()
