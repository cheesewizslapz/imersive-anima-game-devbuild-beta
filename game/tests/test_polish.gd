extends SceneTree
## Hub polish checks (hub_polish, Oct 11, 2026). Headless:
##   godot --headless --debug --fixed-fps 60 --path . --script res://tests/test_polish.gd
## Prints POLISH lines and ends with RESULT PASS or RESULT FAIL.
##  1. the polish plants exist and found their rows (pebbles, stones, reeds, sandbars, lily pads...)
##  2. the clearing's cracked stone is on in the terrain material
##  3. the waterfall has its mist and foam ring
##  4. the bot dock is solid (a player-sized capsule cannot stand in its shelf, pylon or end panel)
##     while its three pad lanes stay open, and both cleaner bots really drive home and charge on their pads
##  5. the interior culler hides the outdoors when the camera inside faces away from the door, and shows it
##     again as soon as the door is in view (and keeps everything when the camera is outside)

const SCENE := "res://scenes/hub/hub_main.tscn"
var checks: Array = []


func _initialize() -> void:
	_run.call_deferred()


func _check(name: String, ok: bool, note: String = "") -> void:
	checks.append([name, ok, note])


func _run() -> void:
	var t0 := Time.get_ticks_msec()
	var hub := (load(SCENE) as PackedScene).instantiate() as Node3D
	hub.set_meta(&"flora_density", 0.25)
	root.add_child(hub)
	for _i in 10:
		await physics_frame

	# 1. plants
	var pol := hub.get_node_or_null(^"Flora/Polish")
	var kinds := {}
	var with_rows := 0
	var chunks := 0
	if pol:
		for sg: Node in pol.get_children():
			for c: Node in sg.get_children():
				chunks += 1
				if int(c.get("instance_total")) > 0:
					with_rows += 1
					kinds[String(sg.name)] = true
	var want := ["polish_pebbles", "polish_stones", "polish_reeds", "polish_sandbar", "polish_lily_pads", "moss_tuft"]
	var missing := want.filter(func(k: String) -> bool: return not kinds.has(k))
	_check("polish plants built (pebbles, stones, reeds, sandbars, lily pads, rim moss)", pol != null and missing.is_empty() and with_rows > chunks * 0.9,
		"%d chunks, %d with plants; missing %s" % [chunks, with_rows, missing])

	# 2. clearing stone (set on the live terrain material by Terrain/TerrainParams when the game starts)
	var tp := hub.get_node_or_null(^"Terrain/TerrainParams")
	var terr := hub.get_node_or_null(^"Terrain/Terrain3D")
	var mat: Object = terr.get("material") if terr else null
	var live: Variant = mat.call("get_shader_param", "clearing_strength") if mat else null
	var want_on := tp != null and float((tp.get("params") as Dictionary).get("clearing_strength", 0.0)) > 0.99 and int(tp.get("applied")) >= 1
	_check("clearing stone switched on for the terrain", want_on and (live == null or float(live) > 0.99),
		"applied %s, live value %s (headless runs have no live terrain material)" % [tp.get("applied") if tp else "-", str(live)])

	# 3. waterfall
	var splash := hub.get_node_or_null(^"Terrain/Water/WaterfallSplash")
	var ok_splash := splash != null and splash.get_node_or_null(^"Mist") != null and splash.get_node_or_null(^"FoamRing") != null
	_check("waterfall mist and foam ring", ok_splash, str(splash.global_position) if splash else "none")

	# 4. bot dock
	var dock := hub.get_node_or_null(^"Garage/Stations/station_bot_dock") as Node3D
	var space := hub.get_world_3d().direct_space_state
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.6
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = cap
	q.collision_mask = 1
	var blocked := PackedStringArray()
	# dock-local spots (Godot, metres) where a standing player must collide: shelf, pylon, left end
	for spot: Vector3 in [Vector3(1.6, 0.9, 0.0), Vector3(1.6, 0.9, 0.5), Vector3(0.0, 0.9, -0.9), Vector3(-1.0, 0.9, -0.9), Vector3(-1.95, 0.9, -0.3)]:
		q.transform = Transform3D(Basis(), dock.global_transform * spot)
		if not space.intersect_shape(q, 4).is_empty():
			blocked.append(str(spot))
	_check("bot dock is solid (shelf, pylon, end panel)", blocked.size() == 5, "%d of 5 spots blocked" % blocked.size())
	var bot_shape := CylinderShape3D.new()
	bot_shape.radius = 0.24
	bot_shape.height = 0.3
	var q2 := PhysicsShapeQueryParameters3D.new()
	q2.shape = bot_shape
	q2.collision_mask = 1
	var lanes_open := 0
	var solid := dock.get_node_or_null(^"solid_body") as CollisionObject3D
	for pad: Vector3 in CleanerBot.HUB_DOCK_PADS:
		var clear := true
		for dz: float in [0.0, 0.4, 0.8, 1.2]:   # the pad and the lane in front of it
			q2.transform = Transform3D(Basis(), dock.global_transform * (pad + Vector3(0.0, 0.2, dz)))
			for hit: Dictionary in space.intersect_shape(q2, 8):
				if hit["collider"] == solid:
					clear = false
		if clear:
			lanes_open += 1
	_check("bot dock pad lanes stay open", lanes_open == 3, "%d of 3 lanes clear of the solid body" % lanes_open)
	var bots: Array[CleanerBot] = []
	var starts := [Vector3(-8.0, 0.0, -6.5), Vector3(-5.5, 0.0, -8.5)]
	for b: Node in hub.get_node(^"Life/Bots").get_children():
		if b is CleanerBot:
			var cb := b as CleanerBot
			cb.global_position = starts[bots.size() % 2]   # a few metres out in the room
			cb.battery = 0.1                              # low: it must drive home now
			cb._enter(CleanerBot.State.PICK, 0.1)
			bots.append(cb)
	var charged := {}
	var sim := 0.0
	while sim < 120.0 and charged.size() < bots.size():
		await physics_frame
		sim += 1.0 / 60.0
		for b: CleanerBot in bots:
			if b.state == CleanerBot.State.CHARGE and not charged.has(b):
				charged[b] = Vector2(b.global_position.x - b.dock_point.x, b.global_position.z - b.dock_point.z).length()
	var near_pads := true
	for b: CleanerBot in bots:
		if not charged.has(b) or float(charged[b]) > 0.6:
			near_pads = false
	_check("both bots drive home and charge on their pads", bots.size() == 2 and near_pads,
		"%d bots, charging %d after %.0f s, metres from pad %s" % [bots.size(), charged.size(), sim, str(charged.values())])

	# 5. interior culling
	var ic := hub.get_node_or_null(^"Garage/InteriorCull") as InteriorCull
	var flora := hub.get_node(^"Flora") as Node3D
	var player := hub.get_node_or_null(^"Player")
	if player:
		player.set_process(false)
		player.set_physics_process(false)
	var cam := Camera3D.new()
	hub.add_child(cam)
	cam.make_current()
	cam.fov = 70.0
	cam.look_at_from_position(Vector3(0.6, 1.75, 11.6), Vector3(-0.5, 2.2, -4.0))   # inside, back to the door
	for _i in 4:
		cam.make_current()
		await process_frame
	var hid := ic != null and ic.culled and not flora.visible
	var dbg := "cam current %s, vp %s, sees door %s, toggles %d" % [root.get_viewport().get_camera_3d() == cam, root.get_viewport().size,
		ic.sees_door(cam) if ic else false, ic.toggles if ic else -1]
	cam.look_at_from_position(Vector3(0.0, 1.75, 0.0), Vector3(0.0, 1.6, 20.0))      # inside, facing the door
	cam.make_current()
	await process_frame
	await process_frame
	var shown := ic != null and not ic.culled and flora.visible
	cam.look_at_from_position(Vector3(2.0, 1.8, 41.0), Vector3(-1.0, 4.4, 8.0))      # outside in the clearing
	for _i in 4:
		cam.make_current()
		await process_frame
	var outside := ic != null and not ic.culled and flora.visible
	_check("interior culling: hides the outdoors facing away from the door, shows it facing the door and outside", hid and shown and outside,
		"away %s, door %s, outside %s (%s)" % [hid, shown, outside, dbg])
	_finish(t0)


func _finish(t0: int) -> void:
	var passed := 0
	for c: Array in checks:
		if c[1]:
			passed += 1
		print("POLISH %s  %s  %s" % ["PASS" if c[1] else "FAIL", c[0], c[2]])
	var ok := passed == checks.size()
	print("POLISH %d/%d checks passed in %.1f s; RESULT %s" % [passed, checks.size(), float(Time.get_ticks_msec() - t0) / 1000.0, "PASS" if ok else "FAIL"])
	quit(0 if ok else 1)
