extends Node
## v10 world shots (world-build, Oct 14 2026): loads the real hub, flies a free camera to each view (the player stands
## on the ground near the camera so plants and life stream in), waits, and saves captures/v10/<name>.png.
const ONLY_VIEWS := ["orc_ramp", "orc_valley", "hub"]   # empty = every view
const VIEWS := [
	["village_glade_top", Vector3(-290.0, 60.0, 150.0), Vector3(-290.0, -8.0, 112.0)],
	["village_flood_top", Vector3(-346.0, 40.0, 818.0), Vector3(-346.0, -24.0, 780.0)],
	["lair_far", Vector3(2930.0, 190.0, 2080.0), Vector3(3082.0, 95.0, 2208.0)],
	["lair_top", Vector3(3060.0, 260.0, 2190.0), Vector3(3082.0, 90.0, 2208.0)],
	["lair_entrance", Vector3(3005.0, 128.0, 2150.0), Vector3(3077.0, 92.0, 2204.0)],
	["dwarf_stair_close", Vector3(1860.0, 290.0, -1150.0), Vector3(1960, 250.0, -1240)],
	["dwarf_stair", Vector3(1700.0, 330.0, -1000.0), Vector3(1950, 250.0, -1250)],
	["orc_ramp", Vector3(-480.0, 420.0, -3900.0), Vector3(-600, 380.0, -3700)],
	["orc_water", Vector3(-700.0, 540.0, -3300.0), Vector3(-560, 470.0, -3520)],
	["asgard_arch", Vector3(-1930.0, 300.0, -2860.0), Vector3(-2000, 290.0, -2910)],
	["elven_road_tree", Vector3(-1400.0, 320.0, -900.0), Vector3(-1500, 300.0, -1000)],
	["dwarf_gate", Vector3(1965.0, 446.4, -1256.7), Vector3(2200, 376.4, -1368)],
	["volcano_seal", Vector3(486.8, 1496.9, -2290.7), Vector3(2930, 1196.9, -3180)],
	["seal_crater", Vector3(2572.9, 1316.9, -3310.0), Vector3(2930, 1156.9, -3180)],
	["asgard_terraces", Vector3(-1893.7, 532.2, -2413.7), Vector3(-2050, 412.2, -3300)],
	["asgard_bifrost", Vector3(-1700.0, 420.0, -2820.0), Vector3(-2000, 360.0, -3020)],
	["asgard_citadel_top", Vector3(-1900.0, 560.0, -3250.0), Vector3(-2120, 430.0, -3460)],
	["asgard_far", Vector3(-1500.0, 700.0, -2200.0), Vector3(-2080, 400.0, -3300)],
	["ruins_citadel", Vector3(37.9, 75.3, 1441.9), Vector3(250.0, 15.3, 1654.0)],
	["ruin_tell", Vector3(-181.0, 42.1, 525.0), Vector3(-82.0, 12.1, 426.0)],
	["deep_vault_tell", Vector3(-677.1, 41.7, 502.9), Vector3(-762.0, 11.7, 418.0)],
	["sentinel_lair", Vector3(3001.6, 149.2, 2148.5), Vector3(3098.0, 124.2, 2220.0)],
	["hub", Vector3(460.1, 71.3, -700.4), Vector3(648, 11.3, -632)],
	["orc_hold", Vector3(-790.0, 600.0, -3260.0), Vector3(-608, 478.0, -3448)],
	["orc_land_overview", Vector3(-600.0, 980.0, -2500.0), Vector3(-600, 330.0, -3650)],
	["orc_valley", Vector3(-760.0, 380.0, -3990.0), Vector3(-560, 300.0, -3740)],
	["orc_war_wall", Vector3(-1290.0, 320.0, -3600.0), Vector3(-1436, 245.0, -3700)],
	["orc_seal_watch", Vector3(1900.0, 600.0, -2500.0), Vector3(1976, 515.0, -2600)],
	["dragonite_hold", Vector3(-2922.8, 34.0, 796.0), Vector3(-3096, -26.0, 696)],
	["tower_outpost", Vector3(2851.6, 127.9, 1900.1), Vector3(2920, 67.9, 2088)],
	["elf_door", Vector3(-1602.0, 381.5, -1144.0), Vector3(-1752, 341.5, -1144)],
	["fish_town", Vector3(-2998.0, -5.7, 1910.8), Vector3(-3128, -75.7, 2136)],
	["demon_table", Vector3(600.0, 793.3, -2843.8), Vector3(950, 593.3, -3450)],
	["creek_ribbon", Vector3(-482.1, 39.9, -215.0), Vector3(-560, 14.9, -260)],
	["road_elven", Vector3(-1100.0, 323.7, -640.0), Vector3(-1100, 293.7, -760)],
]

func _ready() -> void:
	_run()

func _run() -> void:
	await get_tree().process_frame
	var hub: Node3D = (load("res://scenes/hub/hub_main.tscn") as PackedScene).instantiate()
	add_child(hub)
	for _i in 120:
		await get_tree().physics_frame
	var player: Node3D = hub.get_node("Player")
	var cam := Camera3D.new()
	cam.far = 7000.0
	cam.fov = 60.0
	hub.add_child(cam)
	var life := hub.get_node_or_null(^"AmbientLife")
	var td: Object = null
	for t: Node in hub.find_children("*", "Terrain3D", true, false):
		td = t.get("data")
	for v: Array in VIEWS:
		if not ONLY_VIEWS.is_empty() and not (str(v[0]) in ONLY_VIEWS):
			continue
		var p: Vector3 = v[1]
		var target: Vector3 = v[2]
		cam.global_position = p
		cam.look_at(target, Vector3.UP)
		cam.current = true
		if life:
			life.set("use_focus", true)
			life.set("focus", target)
		var stand := p.lerp(target, 0.15)
		var g: float = td.call("get_height", Vector3(stand.x, 0, stand.z)) if td else stand.y
		for _f in 160:
			player.global_position = Vector3(stand.x, g + 1.0, stand.z)
			await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://captures/v10/%s.png" % v[0]))
		print("SHOT ", v[0])
	print("SHOT DONE")
	get_tree().quit()
