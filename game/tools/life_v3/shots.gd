extends SceneTree
## Pictures of the ambient life (life_v3, Claude, Oct 11, 2026): the river (fish and waders), the traveller's
## camp, a monster and the night valley. Loads the hub at 12 % plants (450 m reach), fills life around each viewpoint at
## once (the spawner's own calls, many times), waits for it to grow in, and saves a 640x360 PNG.
##   xvfb-run godot --rendering-driver vulkan --resolution 640x360 --path <proj> --script res://tools/life_v3/shots.gd -- --out=<folder>

const SCENE := "res://scenes/hub/hub_main.tscn"
const Hab := preload("res://scripts/ambient/habitat_map.gd")

var out_dir: String = "res://captures"
var hub: Node3D
var life: Node3D
var cam: Camera3D


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.trim_prefix("--out=")
	_run.call_deferred()


func _run() -> void:
	hub = (load(SCENE) as PackedScene).instantiate()
	hub.set_meta(&"flora_density", 0.06)   # light on memory (shared machine)
	hub.set_meta(&"flora_reach", 300.0)
	root.add_child(hub)
	current_scene = hub
	for _i in 10:
		await process_frame
	life = hub.get_node("AmbientLife")
	(life.get("budget") as Dictionary)["fade_in_s"] = 0.05
	var hab: RefCounted = life.get("hab")
	cam = Camera3D.new()
	cam.fov = 60.0
	cam.far = 3000.0
	hub.add_child(cam)
	cam.make_current()
	hub.call("set_terrain_camera", cam)
	var player: Node3D = hub.get_node("Player")
	player.process_mode = Node.PROCESS_MODE_DISABLED
	var dn := hub.get_node_or_null(^"Sky/DayNight")
	# 1) the river: fish and waders (by day)
	_day(dn, 0.0)
	var river := _find_river(hab)
	await _fill(river)
	var school := _nearest(life.get("schools"), river, "")
	if school:
		var c: Vector3 = school.global_position
		var dir := Vector3(1, 0, 0.4).normalized()
		await _shot("river_fish", c + dir * 6.5 + Vector3(0, 3.2, 0), c + Vector3(0, -0.6, 0))
	var wader := _nearest(life.get("packs"), river, "wader")
	if wader:
		var w: Vector3 = (wader.get("members")[0]["node"] as Node3D).global_position
		await _shot("river_waders", w + Vector3(7.0, 3.0, 5.0), w + Vector3(0, 1.2, 0))
	# 2) the traveller's camp
	var camp: Dictionary = hab.call("find_camp", "traveller_fire")
	var cp := Hab.v3(camp["pos"])
	await _fill(cp)
	var npc: Node3D = (life.get("npcs") as Dictionary).get("traveller")
	if npc:
		var f: Array = camp["face"]
		var fd := Vector3(float(f[0]), 0, float(f[1]))
		var eye := npc.global_position + fd * 5.5 + fd.cross(Vector3.UP) * 2.0 + Vector3(0, 1.9, 0)
		npc.call("say_line")
		await _shot("camp_traveller", eye, npc.global_position + fd * 0.8 + Vector3(0, 0.9, 0))
	# 3) a monster (roaring)
	var zone: Dictionary = hab.call("find_zone", "east_jungle")
	var zc := Hab.v3(zone["centre"])
	await _fill(zc)
	var mons: Dictionary = life.get("monsters")
	if not mons.is_empty():
		var m: Node3D = mons.values()[0]
		m.set_process(false)
		var fwd := Vector3(sin(m.rotation.y), 0, cos(m.rotation.y))
		var mp := m.global_position
		m.call("take_hit", {"amount": 70.0, "kind": "light", "source": m, "dir": Vector3.ZERO})
		m.set_process(true)
		for _i in 3:
			await process_frame
		m.set_process(false)
		await _shot("monster", mp + fwd * 9.0 + fwd.cross(Vector3.UP) * 4.0 + Vector3(0, 3.0, 0), mp + Vector3(0, 2.0, 0))
		m.set_process(true)
	# 4) the night valley (Tyler's screenshot)
	_day(dn, 1.0)
	life.set("night_override", 1.0)
	var v: Dictionary = hab.get("valley")
	var vp := Hab.v3(v["pos"])
	var lk: Array = v["look"]
	var ld := Vector3(float(lk[0]), 0, float(lk[1]))
	await _fill(vp + ld * 50.0)
	var gy: float = hab.call("ground_y", vp.x, vp.z)
	var ty: float = hab.call("ground_y", vp.x + ld.x * 40.0, vp.z + ld.z * 40.0)
	await _shot("night_valley", Vector3(vp.x, gy + 2.2, vp.z), Vector3(vp.x + ld.x * 40.0, ty + 1.0, vp.z + ld.z * 40.0))
	print("SHOTS stats %s" % str(life.call("stats")))
	quit(0)


func _day(dn: Node, v: float) -> void:
	if dn and dn.has_method("snap_to"):
		dn.call("snap_to", v)


func _fill(at: Vector3) -> void:
	life.set("use_focus", true)
	life.set("focus", at)
	life.call("clear_all")
	await process_frame
	for _i in 300:
		life.call("_try_pack", at)
		life.call("_try_school", at)
	for _i in 12:
		life.call("_fixed_spots", at)
	for _i in 4:
		await process_frame


func _nearest(list: Array, p: Vector3, kind: String) -> Node3D:
	var best: Node3D = null
	for n: Node3D in list:
		if kind != "" and str(n.get("kind")) != kind:
			continue
		if best == null or n.global_position.distance_to(p) < best.global_position.distance_to(p):
			best = n
	return best


func _shot(nm: String, eye: Vector3, at: Vector3) -> void:
	cam.global_position = eye
	cam.look_at(at, Vector3.UP)
	for _i in 24:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var path := "%s/%s.png" % [out_dir, nm]
	img.save_png(path)
	print("SHOTS saved %s" % path)


func _find_river(hab: RefCounted) -> Vector3:
	var best := Vector3.INF
	var x := -1600.0
	while x <= 1600.0:
		var z := -1600.0
		while z <= 1600.0:
			var d := Vector2(x, z - 26.0).length()
			if d > 350.0 and d < 900.0 and bool(hab.call("fishable", x, z)) and str(hab.call("water_name", x, z)) == "river":
				if best == Vector3.INF or d < Vector2(best.x, best.z - 26.0).length():
					best = Vector3(x, 0.0, z)
			z += 16.0
		x += 16.0
	return best
