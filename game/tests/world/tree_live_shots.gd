extends Node
## Oct 15: shoots the LIVE World Tree base (nothing added) from several roots-level spots so cut-off roots can be seen.
## Saves captures/tree_live/<name>.png and prints TREELIVE lines. Test only.
const SPOT := Vector2(-1859.0, -1220.0)
const VIEWS := [
	["south_300", Vector2(0.0, 300.0), 6.0, 20.0],
	["south_550", Vector2(0.0, 550.0), 8.0, 20.0],
	["east_450", Vector2(450.0, 0.0), 8.0, 20.0],
	["west_450", Vector2(-450.0, 0.0), 8.0, 20.0],
	["north_450", Vector2(0.0, -450.0), 8.0, 20.0],
	["south_100_low", Vector2(40.0, 100.0), 3.0, 10.0],
	["air_south_600", Vector2(0.0, 600.0), 120.0, 60.0],
]
func _ready() -> void:
	_run()
func _run() -> void:
	await get_tree().process_frame
	var hub: Node3D = (load("res://scenes/hub/hub_main.tscn") as PackedScene).instantiate()
	add_child(hub)
	for _i in 180:
		await get_tree().physics_frame
	var td: Object = null
	for t: Node in hub.find_children("*", "Terrain3D", true, false):
		td = t.get("data")
	var player: Node3D = hub.get_node("Player")
	var cam := Camera3D.new()
	cam.far = 9000.0
	cam.fov = 70.0
	hub.add_child(cam)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://captures/tree_live"))
	for v: Array in VIEWS:
		var o: Vector2 = v[1]
		var p := SPOT + o
		var h := float(td.call("get_height", Vector3(p.x, 0, p.y))) if td else 0.0
		if is_nan(h):
			h = 0.0
		cam.global_position = Vector3(p.x, h + float(v[2]), p.y)
		var hs := float(td.call("get_height", Vector3(SPOT.x, 0, SPOT.y))) if td else 0.0
		if is_nan(hs):
			hs = 0.0
		cam.look_at(Vector3(SPOT.x, hs + float(v[3]), SPOT.y), Vector3.UP)
		cam.current = true
		for _f in 150:
			player.global_position = Vector3(p.x, h + 1.0, p.y)
			await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://captures/tree_live/%s.png" % v[0]))
		print("TREELIVE shot ", v[0], " ground ", h)
	print("TREELIVE DONE")
	get_tree().quit()
