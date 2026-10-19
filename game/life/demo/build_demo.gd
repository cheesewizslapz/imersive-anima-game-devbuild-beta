extends SceneTree
## Builds life/life_demo.tscn and its two little critter scenes from code (Claude, Oct 11, 2026), so the
## demo is a normal scene you can open in the editor and see every node and setting.
##   godot --headless --path <project> --script res://life/demo/build_demo.gd
## Every station here copies how the imported hub stations look inside (node names, ReactZone with meta
## "react" in group "reactors", parts like terminal_holo), so the wiring is the same as in the real hub.

const TOON := "res://look/anima_toon/toon_default.tres"
const OUT := "res://life/life_demo.tscn"
const HOPPER := "res://life/demo/critter_hopper.tscn"
const CRAWLY := "res://life/demo/night_crawly.tscn"

const TEAL := Color(0.25, 0.94, 0.85)
const VIOLET := Color(0.71, 0.36, 1.0)

var _mats: Dictionary = {}
var _meshes: Dictionary = {}   # shared placeholder meshes, by shape and size
var _lift: Dictionary = {}     # mesh -> how far _mesh() lifts it so `pos` is its base


func _initialize() -> void:
	var hopper := _save_scene(_make_hopper(), HOPPER)
	var crawly := _save_scene(_make_crawly(), CRAWLY)
	var top := _make_demo(hopper, crawly)
	_save_scene(top, OUT)
	print("LIFE demo saved: %s" % OUT)
	quit()


# --- the demo ------------------------------------------------------------------------------------------

func _make_demo(hopper: PackedScene, crawly: PackedScene) -> Node3D:
	var top := Node3D.new()
	top.name = "LifeDemo"
	top.set_script(load("res://life/demo/life_demo.gd"))

	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	we.environment = load("res://look/anima_toon/anime_environment.tres")
	top.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-50, -35, 0)
	sun.shadow_enabled = true
	top.add_child(sun)
	var dn := DayNightController.new()
	dn.name = "DayNight"
	dn.sun_path = ^"../Sun"
	dn.environment_path = ^"../WorldEnvironment"
	top.add_child(dn)
	var globals := Node.new()
	globals.name = "ShaderGlobals"
	globals.set_script(load("res://look/anima_toon/shader_globals_driver.gd"))
	top.add_child(globals)
	var director := LifeDirector.new()
	director.name = "LifeDirector"
	director.radius_overrides = {"terminal": 4.0}
	top.add_child(director)
	var cam := Camera3D.new()
	cam.name = "DemoCamera"
	cam.fov = 60.0
	var cam_at := Vector3(16, 11, 22)
	cam.transform = Transform3D(Basis.looking_at(Vector3(0, 0.5, 3) - cam_at, Vector3.UP), cam_at)
	top.add_child(cam)

	_make_ground(top)
	_make_stations(top)
	_make_door(top)
	_make_life(top, hopper, crawly)
	_make_player(top)
	return top


func _make_ground(top: Node3D) -> void:
	var ground := StaticBody3D.new()
	ground.name = "Ground"
	top.add_child(ground)
	_shape(ground, Vector3(40, 0.2, 40), Vector3(0, -0.1, 0))
	var plane := PlaneMesh.new()
	plane.size = Vector2(40, 40)
	_mesh(ground, "floor", plane, Vector3.ZERO, _toon(Color(0.42, 0.46, 0.45), false))
	# walls and crates to bump into
	_solid(top, "left_wall", Vector3(0.4, 4.0, 30.0), Vector3(-16.2, 0, 0), Color(0.36, 0.4, 0.42))
	_solid(top, "crate_a", Vector3(0.8, 0.8, 0.8), Vector3(-2, 0, 8), Color(0.62, 0.42, 0.26))
	_solid(top, "crate_b", Vector3(0.8, 0.8, 0.8), Vector3(3, 0, -7), Color(0.62, 0.42, 0.26))
	_solid(top, "crate_c", Vector3(1.0, 0.6, 0.7), Vector3(-5, 0, -7.5), Color(0.5, 0.56, 0.6))
	for i: int in 2:
		var lamp := OmniLight3D.new()
		lamp.name = "lamp_%d" % i
		lamp.position = [Vector3(-11, 3.2, 8), Vector3(11, 3.2, -2)][i]
		lamp.light_color = Color(1.0, 0.78, 0.55)
		lamp.light_energy = 1.2
		lamp.omni_range = 9.0
		lamp.add_to_group(&"lamps", true)
		top.add_child(lamp)


func _make_stations(top: Node3D) -> void:
	var st := Node3D.new()
	st.name = "Stations"
	top.add_child(st)

	# terminal: console + glow ring + beam + spinning holo (the heart of the room)
	var term := _node(st, "station_terminal", Vector3.ZERO)
	var console := _mesh(term, "terminal_console", _cyl(1.3, 1.2), Vector3.ZERO, _toon(Color(0.33, 0.42, 0.45)))
	_zone(console, "terminal", 3.0)
	_mesh(term, "terminal_glow", _torus(1.24, 1.4), Vector3(0, 1.2, 0), _glow(TEAL, 3.0))
	_mesh(term, "terminal_beam", _cyl(0.22, 0.9), Vector3(0, 1.2, 0), _glow(VIOLET, 2.0))
	var holo := _mesh(term, "terminal_holo", _sphere(0.55), Vector3(0, 2.35, 0), _glow(TEAL, 2.2))
	var hr := _mesh(holo, "holo_ring", _torus(0.75, 0.82), Vector3.ZERO, _glow(VIOLET, 3.0))
	hr.rotation_degrees = Vector3(70, 0, 15)

	# character card: pedestal + the floating card
	var card := _node(st, "station_card", Vector3(6, 0, -4))
	var ped := _mesh(card, "card_pedestal", _cyl(0.7, 1.9), Vector3.ZERO, _toon(Color(0.55, 0.36, 0.22)))
	_zone(ped, "card", 2.5)
	var frame := _mesh(card, "card_frame", _box_c(Vector3(0.95, 1.3, 0.06)), Vector3(0, 2.8, 0), _toon(Color(0.85, 0.66, 0.3)))
	_mesh(frame, "card_art", _box_c(Vector3(0.72, 1.02, 0.03)), Vector3(0, 0, 0.04), _glow(Color(0.35, 0.9, 0.7), 2.0))

	# holotable under a little roof: map + small globe
	var gz := _node(st, "gazebo_holotable", Vector3(-8, 0, 5))
	var table := _mesh(gz, "gazebo_body", _cyl(0.9, 1.0), Vector3.ZERO, _toon(Color(0.5, 0.34, 0.2)))
	_zone(table, "holotable", 3.0)
	var roof := CylinderMesh.new()
	roof.top_radius = 0.05
	roof.bottom_radius = 3.0
	roof.height = 1.2
	roof.radial_segments = 6
	_mesh(gz, "gazebo_thatch", roof, Vector3(0, 3.8, 0), _toon(Color(0.78, 0.6, 0.3)))
	for i: int in 3:
		var a := TAU * float(i) / 3.0 + 0.5
		_mesh(gz, "post_%d" % i, _cyl(0.1, 3.3), Vector3(cos(a) * 2.4, 0, sin(a) * 2.4), _toon(Color(0.45, 0.3, 0.18)))
	_mesh(gz, "holotable_map", _box_c(Vector3(1.6, 0.12, 0.9)), Vector3(-0.1, 1.42, 0), _glow(Color(0.4, 0.95, 0.5), 1.8))
	_mesh(gz, "holotable_globe", _sphere(0.3), Vector3(0.85, 1.7, 0), _glow(Color(0.35, 0.6, 1.0), 2.2))

	# progress rail: 10 orbs, 3 lit, and the bright fill to the last lit one (parts in world coordinates)
	var rail := _node(st, "station_progress_rail", Vector3.ZERO)
	_mesh(rail, "progress_rail_body", _box_c(Vector3(12.4, 0.12, 0.16)), Vector3(0, 2.6, -9), _toon(Color(0.4, 0.44, 0.48)))
	for x: float in [-6.2, 6.2]:
		_mesh(rail, "rail_post", _box(Vector3(0.16, 2.6, 0.16)), Vector3(x, 0, -9), _toon(Color(0.4, 0.44, 0.48)))
	var fill := MeshInstance3D.new()
	fill.name = "progress_fill"
	fill.mesh = _offset(_box_c(Vector3(3.0, 0.07, 0.2)), Vector3(1.5, 0, 0))   # origin at x=-6, runs +X
	fill.position = Vector3(-6, 2.7, -9)
	fill.set_surface_override_material(0, _glow(TEAL, 3.0))
	rail.add_child(fill)
	for i: int in 10:
		var s := _sphere(0.14)
		s.material = _glow(TEAL, 4.0) if i < 3 else _toon(Color(0.25, 0.28, 0.32), false)
		var orb := MeshInstance3D.new()
		orb.name = "progress_orb_%02d" % (i + 1)
		orb.mesh = s
		orb.position = Vector3(-5.4 + 1.2 * float(i), 2.95, -9)
		orb.set_meta(&"extras", {"index": float(i + 1), "reached": 1.0 if i < 3 else 0.0})
		orb.add_to_group(&"progress_orbs", true)
		rail.add_child(orb)

	# stations that only talk (bodies are simple boxes)
	var gear := _node(st, "station_gear_rack", Vector3(-15.3, 0, -2), 90.0)
	_zone(_mesh(gear, "gear_rack_body", _box(Vector3(6, 3.2, 0.8)), Vector3.ZERO, _toon(Color(0.3, 0.5, 0.55))), "gear_rack", 2.5)
	var quest := _node(st, "station_quest_board", Vector3(-15.6, 0, -9), 90.0)
	_zone(_mesh(quest, "quest_board_body", _box(Vector3(4, 3.0, 0.3)), Vector3.ZERO, _toon(Color(0.72, 0.55, 0.35))), "quest_board", 2.5)
	var bench := _node(st, "station_workbench", Vector3(9, 0, 8.2), 180.0)
	_zone(_mesh(bench, "workbench_body", _box(Vector3(4, 1.0, 1.2)), Vector3.ZERO, _toon(Color(0.6, 0.42, 0.26))), "workbench", 3.0)
	var trophy := _node(st, "station_trophy_shelf", Vector3(10, 0, -10.6))
	_zone(_mesh(trophy, "trophy_shelf_body", _box(Vector3(5, 2.5, 0.6)), Vector3.ZERO, _toon(Color(0.5, 0.36, 0.24))), "trophy_shelf", 2.5)
	# skill tree: built "in hub coordinates" like the real one (node at the origin, panel far away);
	# the trigger moves its zone to the panel by itself
	var skill := _node(st, "station_skill_tree", Vector3.ZERO)
	var panel := MeshInstance3D.new()
	panel.name = "skill_tree_panel"
	panel.mesh = _offset(_box_c(Vector3(8, 5, 0.3)), Vector3(0, 3.0, -14))
	panel.set_surface_override_material(0, _toon(Color(0.12, 0.14, 0.2)))
	skill.add_child(panel)
	_zone(panel, "skill_tree", 3.0)
	for i: int in 7:
		_mesh(skill, "skill_node_%d" % i, _sphere(0.18), Vector3(-3 + float(i), 2.0 + 0.5 * float(i % 3) + float(i % 2), -13.8), _glow(TEAL if i % 3 != 2 else VIOLET, 3.0))
	# bot dock, named like the hub's so bots find its pads by themselves
	var dock := _node(st, "station_bot_dock", Vector3(-8, 0, -12))
	_zone(_mesh(dock, "bot_dock_body", _box(Vector3(4, 0.17, 2)), Vector3.ZERO, _toon(Color(0.35, 0.4, 0.44))), "bot_dock", 2.5)
	_mesh(dock, "bot_dock_pylon", _box(Vector3(0.5, 1.6, 0.4)), Vector3(1.6, 0, -0.7), _toon(Color(0.35, 0.4, 0.44)))
	for p: Vector3 in CleanerBot.HUB_DOCK_PADS:
		_mesh(dock, "pad", _cyl(0.3, 0.02), p, _glow(TEAL, 2.0))


func _make_door(top: Node3D) -> void:
	var door := _node(top, "Door", Vector3(0, 0, 15))
	for x: float in [-2.6, 2.6]:
		_solid(door, "door_post", Vector3(0.6, 4.2, 0.6), Vector3(x, 0, 0), Color(0.3, 0.36, 0.4))
	_mesh(door, "door_lintel", _box(Vector3(5.8, 0.6, 0.6)), Vector3(0, 4.2, 0), _toon(Color(0.3, 0.36, 0.4)))
	_mesh(door, "door_glow", _box_c(Vector3(4.6, 0.12, 0.62)), Vector3(0, 4.1, 0), _glow(VIOLET, 3.0))
	var t := ProximityTrigger.new()
	t.name = "DoorTrigger"
	t.kind = "door"
	t.radius = 2.6
	t.cooldown = 20.0
	t.outside_direction = Vector3(0, 0, 1)
	door.add_child(t)


func _make_life(top: Node3D, hopper: PackedScene, crawly: PackedScene) -> void:
	var life := Node3D.new()
	life.name = "Life"
	top.add_child(life)

	# the pet, its bed and a bench spot
	var pet := Pet.new()
	pet.name = "pet"
	pet.position = Vector3(-3, 0, 4)
	pet.home_radius = 16.0
	pet.add_child(_pet_visual())
	life.add_child(pet)
	var bed := _node(life, "prop_pet_bed", Vector3(-5, 0, -4))
	bed.add_to_group(&"pet_bed", true)
	_mesh(bed, "bed", _cyl(0.45, 0.16), Vector3.ZERO, _toon(Color(0.55, 0.3, 0.5)))
	_mesh(bed, "cushion", _cyl(0.34, 0.06), Vector3(0, 0.1, 0), _toon(Color(0.95, 0.88, 0.75), false))
	_solid(life, "bench", Vector3(2.4, 0.42, 0.8), Vector3(4, 0, 4), Color(0.45, 0.3, 0.5))
	var perch := Marker3D.new()
	perch.name = "pet_perch"
	perch.position = Vector3(4, 0.42, 4)
	perch.add_to_group(&"pet_perch", true)
	life.add_child(perch)

	# little creatures
	var spots: Array[Vector3] = [Vector3(9, 0, 1), Vector3(-11, 0, -5)]
	for i: int in spots.size():
		var w := Wanderer.new()
		w.name = "creature_%d" % i
		w.position = spots[i]
		w.home_radius = 3.5
		w.flee_radius = 2.2
		w.look_radius = 4.0
		w.walk_speed = 0.8
		w.add_child(_creature_visual(Color(0.55, 0.95, 0.3) if i == 0 else Color(1.0, 0.45, 0.55)))
		life.add_child(w)
	var npc := Wanderer.new()
	npc.name = "visitor"
	npc.kind = "npc"
	npc.position = Vector3(10, 0, -6)
	npc.home_radius = 3.0
	npc.look_radius = 3.5
	npc.walk_speed = 0.8
	npc.sleeps_at_night = false
	npc.nap_chance = 0.0
	npc.add_child(_npc_visual())
	life.add_child(npc)

	# herds: glowing mites (one MultiMesh) and hoppers (scene instances)
	var mites := HerdManager.new()
	mites.name = "glow_mites"
	mites.position = Vector3(7, 0, 11)
	mites.count = 30
	mites.use_multimesh = true
	var mm := _sphere(0.05)
	mites.critter_mesh = mm
	mites.critter_material = _glow(Color(0.85, 1.0, 0.4), 3.0)
	mites.area_radius = 3.0
	mites.hop_height = 0.06
	life.add_child(mites)
	var hops := HerdManager.new()
	hops.name = "hoppers"
	hops.position = Vector3(11.5, 0, 2.5)
	hops.count = 7
	hops.critter_scene = hopper
	hops.area_radius = 2.5
	hops.hop_height = 0.12
	hops.hop_rate = 9.0
	life.add_child(hops)

	# cleaning bots (they find the dock's pads by its name)
	for i: int in 2:
		var bot := CleanerBot.new()
		bot.name = "cleaner_bot" if i == 0 else "mop_bot"
		bot.kind = bot.name
		bot.position = Vector3(-9.4 + float(i), 0.17, -11.6)
		bot.dock_pad = i
		bot.work_center_is_spawn = false
		bot.work_center = Vector3(0, 0, 2)
		bot.work_radius = 9.0
		bot.avoid_center = Vector3.ZERO
		bot.avoid_radius = 2.0
		bot.drive_speed = 0.9 if i == 0 else 0.7
		bot.add_child(_bot_body(Color(0.95, 0.9, 0.78) if i == 0 else Color(0.4, 0.8, 0.85)))
		bot.add_child(_bot_brush(i == 1))
		life.add_child(bot)

	# floaters: jellies low, gliders high
	var jelly_spots: Array[Vector3] = [Vector3(4, 3.5, -2), Vector3(-4, 4.0, 1), Vector3(1, 4.5, 7)]
	for i: int in jelly_spots.size():
		var f := Flyer.new()
		f.name = "jelly_%d" % i
		f.position = jelly_spots[i]
		f.volume_size = Vector3(7, 1.6, 7)
		f.add_child(_jelly_visual([VIOLET, TEAL, Color(1.0, 0.5, 0.75)][i]))
		life.add_child(f)
	for i: int in 2:
		var g := Flyer.new()
		g.name = "glider_%d" % i
		g.style = Flyer.Style.GLIDER
		g.position = Vector3(-3.0 + 6.0 * float(i), 7.0, 0)
		g.volume_size = Vector3(24, 2, 24)
		g.speed = 1.8
		g.steer = 0.5
		g.shy_radius = 0.0
		g.add_child(_glider_visual())
		life.add_child(g)

	# night life: crawlies on the ground and up the left wall
	var nl := NightLife.new()
	nl.name = "NightLife"
	nl.scenes = [crawly]
	nl.count = 14
	life.add_child(nl)
	for i: int in 16:
		var m := Marker3D.new()
		m.name = "night_spawn_%d" % i
		if i < 6:
			# on the wall: the marker's up axis points out of the wall (+X)
			m.position = Vector3(-15.95, 0.8 + float(i % 3) * 0.9, -12.0 + float(i) * 4.5)
			m.rotation_degrees = Vector3(0, 0, -90)
		else:
			var a := float(i) * 2.4
			m.position = Vector3(cos(a) * (8.0 + float(i % 3) * 3.0), 0.0, sin(a) * (8.0 + float(i % 3) * 3.0) + 1.0)
		m.add_to_group(&"night_spawn", true)
		nl.add_child(m)


func _make_player(top: Node3D) -> void:
	var p := DemoWalker.new()
	p.name = "Player"
	p.position = Vector3(0, 0.05, 19)
	p.waypoints = [Vector3(0, 0, 19), Vector3(0, 0, 12.5), Vector3(2.6, 0, 3.2), Vector3(5.2, 0, -2.0), Vector3(8.5, 0, 6.4),
		Vector3(-6.4, 0, 4.0), Vector3(-12.8, 0, -2), Vector3(-12.8, 0, -8.5), Vector3(0, 0, -11.5), Vector3(9.5, 0, -8.8), Vector3(0, 0, 19)]
	p.use_at = PackedInt32Array([5])
	p.pause_time = 2.5
	var col := CollisionShape3D.new()
	col.name = "shape"
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.8
	col.shape = cap
	col.position = Vector3(0, 0.9, 0)
	p.add_child(col)
	_mesh(p, "body", _capsule(0.3, 1.7), Vector3.ZERO, _toon(Color(0.95, 0.75, 0.55)))
	_mesh(p, "visor", _box_c(Vector3(0.36, 0.1, 0.12)), Vector3(0, 1.5, -0.27), _glow(TEAL, 2.5))
	top.add_child(p)


# --- placeholder creatures --------------------------------------------------------------------------------

func _pet_visual() -> Node3D:
	var v := Node3D.new()
	v.name = "visual"
	var fur := _toon(Color(0.72, 0.6, 0.95))
	var body := _mesh(v, "body", _capsule_c(0.18, 0.62), Vector3(0, 0.26, 0), fur)
	body.rotation_degrees = Vector3(90, 0, 0)
	var head := _mesh(v, "head", _sphere_c(0.17), Vector3(0, 0.46, 0.27), fur)
	for i: int in 3:
		_mesh(head, "eye_%d" % i, _sphere_c(0.035), Vector3(-0.07 + 0.07 * float(i), 0.03 + (0.03 if i == 1 else 0.0), 0.15), _glow(TEAL, 3.0))
	for x: float in [-0.1, 0.1]:
		var ear := _mesh(head, "ear", _box_c(Vector3(0.05, 0.16, 0.08)), Vector3(x, 0.17, -0.02), fur)
		ear.rotation_degrees = Vector3(0, 0, x * 200.0)
	var tail := _mesh(v, "tail", _capsule_c(0.05, 0.4), Vector3(0, 0.38, -0.36), _toon(Color(0.95, 0.6, 0.85)))
	tail.rotation_degrees = Vector3(-40, 0, 0)
	for i: int in 3:
		for x: float in [-0.12, 0.12]:
			_mesh(v, "leg", _cyl_c(0.04, 0.16), Vector3(x, 0.08, -0.18 + 0.18 * float(i)), fur)
	return v


func _creature_visual(c: Color) -> Node3D:
	var v := Node3D.new()
	v.name = "visual"
	var body := _mesh(v, "body", _sphere_c(0.22), Vector3(0, 0.22, 0), _toon(c))
	body.scale = Vector3(1.0, 0.85, 1.1)
	for x: float in [-0.08, 0.08]:
		_mesh(v, "eye", _sphere_c(0.045), Vector3(x, 0.3, 0.19), _glow(Color(1, 1, 0.8), 2.5))
		var ant := _mesh(v, "antenna", _cyl_c(0.012, 0.22), Vector3(x * 1.4, 0.48, 0.05), _toon(c.darkened(0.3)))
		ant.rotation_degrees = Vector3(15, 0, -x * 250.0)
		_mesh(ant, "tip", _sphere_c(0.03), Vector3(0, 0.12, 0), _glow(VIOLET, 3.0))
	return v


func _npc_visual() -> Node3D:
	var v := Node3D.new()
	v.name = "visual"
	_mesh(v, "body", _capsule(0.28, 1.6), Vector3.ZERO, _toon(Color(0.95, 0.5, 0.35)))
	_mesh(v, "head", _sphere_c(0.2), Vector3(0, 1.72, 0), _toon(Color(0.55, 0.85, 0.75)))
	_mesh(v, "visor", _box_c(Vector3(0.3, 0.07, 0.1)), Vector3(0, 1.75, 0.17), _glow(Color(1.0, 0.8, 0.3), 2.5))
	return v


func _bot_body(c: Color) -> Node3D:
	var b := Node3D.new()
	b.name = "body"
	_mesh(b, "shell", _cyl(0.3, 0.2), Vector3(0, 0.05, 0), _toon(c))
	_mesh(b, "bumper", _torus(0.28, 0.33), Vector3(0, 0.1, 0), _toon(Color(0.25, 0.27, 0.3)))
	_mesh(b, "eye", _box_c(Vector3(0.22, 0.05, 0.05)), Vector3(0, 0.2, 0.25), _glow(TEAL, 3.0))
	_mesh(b, "antenna", _cyl(0.012, 0.18), Vector3(0.12, 0.25, -0.1), _toon(Color(0.25, 0.27, 0.3)))
	return b


func _bot_brush(mop: bool) -> Node3D:
	var brush := _mesh(null, "brush", _cyl(0.2, 0.04), Vector3(0, 0.01, 0.12), _toon(Color(0.2, 0.55, 0.9) if mop else Color(0.95, 0.75, 0.25), false))
	for i: int in 2:
		var bristle := _mesh(brush, "bristle", _box_c(Vector3(0.4, 0.03, 0.05)), Vector3(0, 0.02, 0), _toon(Color(0.2, 0.2, 0.22), false))
		bristle.rotation_degrees = Vector3(0, 90.0 * float(i), 0)
	return brush


func _jelly_visual(c: Color) -> Node3D:
	var v := Node3D.new()
	v.name = "bell"
	var bell := _mesh(v, "dome", _sphere_c(0.35), Vector3.ZERO, _glow(c, 1.6))
	bell.scale = Vector3(1.0, 0.7, 1.0)
	_mesh(v, "core", _sphere_c(0.1), Vector3(0, 0.02, 0), _glow(Color(1, 1, 1), 4.0))
	for i: int in 6:
		var a := TAU * float(i) / 6.0
		var parent: Node3D = v
		for k: int in 4:
			var seg := Node3D.new()
			seg.name = "tentacle_%d_%d" % [i, k]
			seg.position = Vector3(cos(a) * 0.22, -0.12, sin(a) * 0.22) if k == 0 else Vector3(0, -0.16, 0)
			parent.add_child(seg)
			_mesh(seg, "piece", _capsule_c(0.025 - 0.004 * float(k), 0.18), Vector3(0, -0.08, 0), _glow(c.lightened(0.3), 1.2))
			parent = seg
	return v


func _glider_visual() -> Node3D:
	var v := Node3D.new()
	v.name = "body"
	var b := _mesh(v, "torso", _sphere_c(0.25), Vector3.ZERO, _toon(Color(1.0, 0.6, 0.25)))
	b.scale = Vector3(0.6, 0.45, 1.4)
	_mesh(v, "eye", _sphere_c(0.05), Vector3(0, 0.06, 0.3), _glow(TEAL, 3.0))
	for side: float in [-1.0, 1.0]:
		var wing := Node3D.new()
		wing.name = "wing_l" if side < 0.0 else "wing_r"
		wing.position = Vector3(0.12 * side, 0.02, 0)
		v.add_child(wing)
		_mesh(wing, "membrane", _box_c(Vector3(0.9, 0.03, 0.45)), Vector3(0.45 * side, 0, 0), _toon(Color(0.95, 0.45, 0.6)))
	var tail := Node3D.new()
	tail.name = "tail"
	tail.position = Vector3(0, 0, -0.3)
	v.add_child(tail)
	_mesh(tail, "fin", _box_c(Vector3(0.3, 0.02, 0.3)), Vector3(0, 0, -0.15), _toon(Color(0.95, 0.45, 0.6)))
	return v


func _make_hopper() -> Node3D:
	var top := Node3D.new()
	top.name = "Hopper"
	var c := Color(1.0, 0.55, 0.4)
	var body := _mesh(top, "body", _sphere_c(0.13), Vector3(0, 0.12, 0), _toon(c))
	body.scale = Vector3(1.0, 0.85, 1.15)
	for x: float in [-0.05, 0.05]:
		var ear := _mesh(top, "ear", _box_c(Vector3(0.035, 0.16, 0.05)), Vector3(x, 0.27, -0.02), _toon(c.lightened(0.2)))
		ear.rotation_degrees = Vector3(-15, 0, x * 300.0)
	_mesh(top, "eye", _sphere_c(0.03), Vector3(0, 0.16, 0.12), _glow(TEAL, 3.0))
	return top


func _make_crawly() -> Node3D:
	var top := Node3D.new()
	top.name = "Crawly"
	var body := _mesh(top, "shell", _sphere_c(0.1), Vector3(0, 0.05, 0), _toon(Color(0.2, 0.12, 0.3)))
	body.scale = Vector3(1.0, 0.45, 1.6)
	for i: int in 3:
		for x: float in [-1.0, 1.0]:
			var leg := _mesh(top, "leg", _box_c(Vector3(0.12, 0.012, 0.012)), Vector3(x * 0.1, 0.03, -0.07 + 0.07 * float(i)), _toon(Color(0.15, 0.1, 0.2), false))
			leg.rotation_degrees = Vector3(0, x * (20.0 - 20.0 * float(i)), x * -25.0)
	for x: float in [-0.03, 0.03]:
		_mesh(top, "eye", _sphere_c(0.018), Vector3(x, 0.07, 0.14), _glow(Color(0.4, 1.0, 0.9), 4.0))
	return top


# --- small builders ------------------------------------------------------------------------------------

func _save_scene(top: Node, path: String) -> PackedScene:
	_own(top, top)
	var ps := PackedScene.new()
	var err := ps.pack(top)
	if err != OK:
		push_error("pack failed for %s: %d" % [path, err])
	err = ResourceSaver.save(ps, path)
	if err != OK:
		push_error("save failed for %s: %d" % [path, err])
	top.free()
	return load(path) as PackedScene


func _own(n: Node, top: Node) -> void:
	for c: Node in n.get_children():
		c.owner = top
		# an instanced scene keeps its own insides
		if c.scene_file_path == "":
			_own(c, top)


func _node(parent: Node, node_name: String, pos: Vector3, yaw_deg: float = 0.0) -> Node3D:
	var n := Node3D.new()
	n.name = node_name
	n.position = pos
	n.rotation_degrees = Vector3(0, yaw_deg, 0)
	parent.add_child(n)
	return n


func _mesh(parent: Node, node_name: String, mesh: Mesh, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.position = pos
	if _lift.has(mesh):
		mi.position.y += float(_lift[mesh])
	if mat:
		mi.set_surface_override_material(0, mat)
	if parent:
		parent.add_child(mi)
	return mi


func _solid(parent: Node, node_name: String, size: Vector3, pos: Vector3, c: Color) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.name = node_name
	b.position = pos
	parent.add_child(b)
	_shape(b, size, Vector3(0, size.y * 0.5, 0))
	_mesh(b, "mesh", _box(size), Vector3.ZERO, _toon(c))
	return b


func _shape(parent: Node, size: Vector3, pos: Vector3) -> void:
	var cs := CollisionShape3D.new()
	cs.name = "shape"
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.position = pos
	parent.add_child(cs)


## The ReactZone exactly as the import rules build it.
func _zone(parent: Node3D, kind: String, radius: float) -> Area3D:
	var zone := Area3D.new()
	zone.name = "ReactZone"
	zone.collision_layer = 1 << (LifeUtil.LAYER_REACTORS - 1)
	zone.collision_mask = 1 << (LifeUtil.LAYER_PLAYER - 1)
	zone.monitorable = false
	zone.set_meta(&"react", kind)
	zone.add_to_group(&"reactors", true)
	var cs := CollisionShape3D.new()
	cs.name = "Bubble"
	var sp := SphereShape3D.new()
	sp.radius = radius
	cs.shape = sp
	zone.add_child(cs)
	parent.add_child(zone)
	return zone


## Toon materials, shared per colour so the saved scene stays small.
func _toon(c: Color, outline: bool = true) -> ShaderMaterial:
	var key := "toon %s %s" % [c, outline]
	if _mats.has(key):
		return _mats[key]
	var m := (load(TOON) as ShaderMaterial).duplicate() as ShaderMaterial
	m.set_shader_parameter(&"albedo", c)
	if not outline:
		m.next_pass = null
	_mats[key] = m
	return m


func _glow(c: Color, energy: float) -> ShaderMaterial:
	var key := "glow %s %s" % [c, energy]
	if _mats.has(key):
		return _mats[key]
	var m := (load(TOON) as ShaderMaterial).duplicate() as ShaderMaterial
	m.next_pass = null
	m.set_shader_parameter(&"albedo", c)
	m.set_shader_parameter(&"emission", c)
	m.set_shader_parameter(&"emission_energy", energy)
	_mats[key] = m
	return m


## "Standing" meshes: _mesh() places them so the given position is their base (like the hub's pieces).
## The _c versions are centred. Meshes are shared by shape and size so the saved scene stays small.
func _box(size: Vector3) -> Mesh:
	return _standing("box %s" % size, func() -> Mesh:
		var b := BoxMesh.new()
		b.size = size
		return b, size.y * 0.5)


func _cyl(r: float, h: float) -> Mesh:
	return _standing("cyl %s %s" % [r, h], func() -> Mesh:
		var c := CylinderMesh.new()
		c.top_radius = r
		c.bottom_radius = r
		c.height = h
		c.radial_segments = 20
		return c, h * 0.5)


func _capsule(r: float, h: float) -> Mesh:
	return _standing("cap %s %s" % [r, h], func() -> Mesh:
		var c := CapsuleMesh.new()
		c.radius = r
		c.height = maxf(h, r * 2.0)
		c.radial_segments = 16
		c.rings = 6
		return c, maxf(h, r * 2.0) * 0.5)


## A standing mesh (its own copy, never shared with a centred one) and how far it is lifted.
func _standing(key: String, make: Callable, lift: float) -> Mesh:
	var k := "standing " + key
	if not _meshes.has(k):
		var m: Mesh = make.call()
		_meshes[k] = m
		_lift[m] = lift
	return _meshes[k]


func _box_c(size: Vector3) -> BoxMesh:
	var key := "box %s" % size
	if not _meshes.has(key):
		var b := BoxMesh.new()
		b.size = size
		_meshes[key] = b
	return _meshes[key]


func _cyl_c(r: float, h: float) -> CylinderMesh:
	var key := "cyl %s %s" % [r, h]
	if not _meshes.has(key):
		var c := CylinderMesh.new()
		c.top_radius = r
		c.bottom_radius = r
		c.height = h
		c.radial_segments = 20
		_meshes[key] = c
	return _meshes[key]


func _capsule_c(r: float, h: float) -> CapsuleMesh:
	var key := "cap %s %s" % [r, h]
	if not _meshes.has(key):
		var c := CapsuleMesh.new()
		c.radius = r
		c.height = maxf(h, r * 2.0)
		c.radial_segments = 16
		c.rings = 6
		_meshes[key] = c
	return _meshes[key]


## Spheres are not shared: the progress orbs carry their own material on the mesh.
func _sphere(r: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 18
	s.rings = 9
	return s


func _sphere_c(r: float) -> SphereMesh:
	var key := "sph %s" % r
	if not _meshes.has(key):
		_meshes[key] = _sphere(r)
	return _meshes[key]


func _torus(inner: float, outer: float) -> TorusMesh:
	var t := TorusMesh.new()
	t.inner_radius = inner
	t.outer_radius = outer
	t.rings = 40
	t.ring_segments = 8
	return t


func _offset(mesh: Mesh, by: Vector3) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.append_from(mesh, 0, Transform3D(Basis.IDENTITY, by))
	return st.commit()
