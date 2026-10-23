extends SceneTree
## Gazebo test (gazebo v2, Oct 12, 2026): the big tiki gazebo in the hub. Round 2 (Oct 12): no table, a floor projector.
##   godot --headless --debug --fixed-fps 60 --path <project> --script res://tests/test_gazebo.gd
## Checks: it stands on the terrain (every stone footing within 0.3 m of the ground), the front stair faces the
## clearing centre and the footprint keeps off the stone path's old branch, the west trail, the garage and the
## Sparring Grounds; the hologram nodes (holotable_map, holotable_globe, holo_anchor) are where the scripts look for
## them, with travel and the globe's animator on their parent; no table: the deck centre is a low walk-over projector
## and holo_anchor floats 1.0 m over its lens; at least 4 m of clear headroom over the deck within 3.5 m of the
## centre; triangles within budget; at most 3 lights for the gazebo; no plant or grass inside the footprint; the real
## Player walks from the clearing up the front stair onto the deck and straight across the projector, and E opens
## travel from 3 m away; no script errors or warnings.

const HUB := "res://scenes/hub/hub_main.tscn"
const CLEARING := Vector3(0.0, 0.0, 26.0)
const DECK_TOP := 0.54          ## deck top over the gazebo's base (metres)
const PROJ_TOP := 0.66          ## floor projector top (its lens, flush) over the base: deck + 0.12
const PROJ_R := 1.4             ## floor projector radius (2.8 m across)
const ANCHOR_UP := 1.0          ## holo_anchor over the lens
const USE_REACH := 3.0          ## E works from this far (flat distance from the centre)
const FOOTPRINT_R := 6.5        ## deck corner radius
const STAIR_REACH := 7.25       ## the front stair's foot from the centre
const TRI_BUDGET := 72000       ## "about 70k at most"
const HEADROOM := 4.0
const HEADROOM_R := 3.5
const PROBE_LAYER := 1 << 19    ## a spare physics layer for the headroom probe


class Catcher extends Logger:
	var ours: PackedStringArray = PackedStringArray()

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if file.begins_with("res://") or code.contains("res://") or rationale.contains("res://") or error_type == ERROR_TYPE_SCRIPT:
			var kind := "WARNING" if error_type == ERROR_TYPE_WARNING else "ERROR"
			ours.append("%s %s:%d %s %s" % [kind, file, line, code, rationale])

	func _log_message(_message: String, _error: bool) -> void:
		pass


var catcher: Catcher = Catcher.new()
var results: Array[Array] = []
var hub: Node3D
var gz: Node3D
var player: CharacterBody3D
var terrain_data: Object


func _initialize() -> void:
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(what: String, ok: bool, detail: String = "") -> void:
	results.append([what, ok, detail])


func _run() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	hub = (load(HUB) as PackedScene).instantiate() as Node3D
	hub.set_meta(&"flora_density", 1.0)
	root.add_child(hub)
	current_scene = hub
	for _i: int in 120:
		await physics_frame
	gz = hub.find_child("gazebo_holotable", true, false) as Node3D
	player = hub.get_node("Player") as CharacterBody3D
	terrain_data = hub.get_node("Terrain/Terrain3D").get("data")
	_check("the gazebo is in the hub", gz != null, str(gz.get_path()).replace("/root/HubMain/", "") if gz else "missing")
	if gz == null:
		_finish(t0)
		return
	_check_placement()
	_check_holo_nodes()
	_check_budget()
	_check_plants()
	await _check_headroom()
	_check_no_table()
	await _check_walk_and_travel()
	_finish(t0)


func _centre() -> Vector3:
	return gz.global_position


## Footings (the lowest corners of gazebo_body), footprint and neighbours.
func _check_placement() -> void:
	var c := _centre()
	var body := gz.find_child("gazebo_body", true, false) as MeshInstance3D
	var feet: Array[Vector3] = []
	if body:
		var mdt := MeshDataTool.new()
		var am := body.mesh as ArrayMesh
		for s: int in am.get_surface_count():
			if mdt.create_from_surface(am, s) != OK:
				continue
			for i: int in mdt.get_vertex_count():
				var v := mdt.get_vertex(i)
				if v.y < -0.3:
					var w := body.global_transform * v
					var near := false
					for f: Vector3 in feet:
						if Vector2(f.x - w.x, f.z - w.z).length() < 0.8:
							near = true
					if not near:
						feet.append(w)
	var worst := 0.0
	for f: Vector3 in feet:
		var h: float = terrain_data.call("get_height", Vector3(f.x, 0.0, f.z))
		worst = maxf(worst, absf(h - c.y))
	_check("stands on the terrain: every stone footing within 0.3 m of the ground", feet.size() >= 16 and worst <= 0.3,
		"%d footings, worst %.2f m" % [feet.size(), worst])
	var front := gz.global_basis.z.normalized()
	var to_c := (CLEARING - c)
	to_c.y = 0.0
	_check("the front stair faces the clearing centre", front.dot(to_c.normalized()) > 0.99, "dot %.3f" % front.dot(to_c.normalized()))
	# keep-offs: the west trail strip (grass keep path, half width 2.6), the garage (x -14..14, z -13..13 + 2 m),
	# the Sparring Grounds (clear radius 15.6), the stone path's old branch to the old spot
	var p := Vector2(c.x, c.z)
	var d_trail := _seg_dist(p, Vector2(-18.0, 26.0), Vector2(-48.7, 32.2))
	var d_garage := Vector2(maxf(absf(p.x) - 16.0, 0.0), maxf(absf(p.y) - 15.0, 0.0)).length()
	var sg := Vector2(-10.0, 67.0)
	_check("the footprint keeps off the west trail, the garage and the Sparring Grounds",
		d_trail > FOOTPRINT_R + 2.6 and d_garage > FOOTPRINT_R and p.distance_to(sg) > FOOTPRINT_R + 15.6,
		"trail %.1f m, garage %.1f m, grounds %.1f m from the centre" % [d_trail, d_garage, p.distance_to(sg)])
	var lights := 0
	for l: Node in hub.find_children("*", "Light3D", true, false):
		var l3 := l as Light3D
		if l3 is OmniLight3D or l3 is SpotLight3D:
			if Vector2(l3.global_position.x - c.x, l3.global_position.z - c.z).length() < STAIR_REACH + 1.5:
				lights += 1
	_check("at most 3 real lights for the gazebo", lights >= 1 and lights <= 3, "%d" % lights)


func _seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
	return p.distance_to(a + ab * t)


func _check_holo_nodes() -> void:
	var mp := gz.find_child("holotable_map", true, false) as Node3D
	var gb := gz.find_child("holotable_globe", true, false) as Node3D
	var an := gz.find_child("holo_anchor", true, false) as Node3D
	var station := mp.get_parent() if mp else null
	var ht := station.find_child("HolotableTravel", false, false) if station else null
	var anim := station.find_child("StationAnimator", false, false) if station else null
	_check("holotable_map and holotable_globe are siblings, with travel and the globe's animator on their parent",
		mp != null and gb != null and gb.get_parent() == station and ht != null and anim != null,
		"parent %s: travel %s, animator %s" % [str(station.name) if station else "-", str(ht != null), str(anim != null)])
	var c := _centre()
	var ok := false
	var detail := "missing"
	if an:
		var off := an.global_position - c
		var to_map := an.global_position.distance_to(mp.global_position) if mp else 99.0
		ok = mp != null and absf(off.y - PROJ_TOP - ANCHOR_UP) < 0.03 and Vector2(off.x, off.z).length() < 0.05 and an.get_parent() == station and to_map < 0.05
		detail = "%.2f m over the base (lens %.2f + %.2f), %.2f m off centre, map origin %.2f m from it" % [off.y, PROJ_TOP, ANCHOR_UP, Vector2(off.x, off.z).length(), to_map]
	_check("holo_anchor 1.0 m over the projector's lens at the centre (empty node, beside the map and globe; the map hangs on it)", ok, detail)


## No table: rays straight down onto the walk collision over the projector find nothing higher than its 0.12 m rim,
## and the floor at the very centre is the lens, 1.0 m under holo_anchor.
func _check_no_table() -> void:
	var c := _centre()
	var space := gz.get_world_3d().direct_space_state
	var highest := -99.0
	var centre_y := -99.0
	var rays := 0
	var x := -PROJ_R - 0.5
	while x <= PROJ_R + 0.51:
		var z := -PROJ_R - 0.5
		while z <= PROJ_R + 0.51:
			if Vector2(x, z).length() <= PROJ_R + 0.5:
				var q := PhysicsRayQueryParameters3D.create(c + Vector3(x, 3.5, z), c + Vector3(x, -0.5, z))
				q.exclude = [player.get_rid()]
				q.collision_mask = ~PROBE_LAYER & 0xFFFFFFFF   # not the headroom probe's throw-away copy (it may still be in the space)
				var hit := space.intersect_ray(q)
				rays += 1
				if not hit.is_empty():
					highest = maxf(highest, (hit["position"] as Vector3).y - c.y)
			z += 0.25
		x += 0.25
	var cq := PhysicsRayQueryParameters3D.create(c + Vector3(0.0, 3.5, 0.0), c + Vector3(0.0, -0.5, 0.0))
	cq.exclude = [player.get_rid()]
	cq.collision_mask = ~PROBE_LAYER & 0xFFFFFFFF
	var ch := space.intersect_ray(cq)
	if not ch.is_empty():
		centre_y = (ch["position"] as Vector3).y - c.y
	_check("no table: the deck centre is a low floor projector (nothing over its rim; the lens is the floor)",
		highest <= PROJ_TOP + 0.02 and absf(centre_y - PROJ_TOP) < 0.03,
		"highest floor %.2f m, centre floor %.2f m over the base (%d rays)" % [highest, centre_y, rays])


func _check_budget() -> void:
	var tris := 0
	var draws := 0
	for m: Node in gz.find_children("*", "MeshInstance3D", true, false):
		var mesh := (m as MeshInstance3D).mesh
		# v3.2 merge: count the gazebo model only (the holo map's runtime meshes have no owner and no index array)
		if mesh == null or m.owner == null:
			continue
		for s: int in mesh.get_surface_count():
			var arr := mesh.surface_get_arrays(s)
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var corners := idx.size() if idx.size() > 0 else (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
			tris += floori(corners / 3.0)
			draws += 1
	_check("triangles within budget (about 70k)", tris > 30000 and tris <= TRI_BUDGET, "%d triangles in %d surfaces" % [tris, draws])


## No plant (near, jungle and polish flora rows, as drawn) and no grass clump inside the footprint.
func _check_plants() -> void:
	var c := _centre()
	var inside := 0
	var examples := PackedStringArray()
	var chunks := 0
	for n: Node in hub.find_children("*", "", true, false):
		if n.get_script() and n.has_method("_rows") and n is Node3D:
			chunks += 1
			var gt := (n as Node3D).global_transform
			for r: Array in n.call("_rows"):
				if r.size() < 3:
					continue
				var w := gt * Vector3(float(r[0]), float(r[1]), float(r[2]))
				if Vector2(w.x - c.x, w.z - c.z).length() < FOOTPRINT_R + 0.3:
					inside += 1
					if examples.size() < 4:
						examples.append("%s %s" % [n.name, str(w.snapped(Vector3.ONE * 0.1))])
	var grass := hub.find_child("ClearingGrass", true, false) as MultiMeshInstance3D
	var g_in := 0
	var g_all := 0
	if grass and grass.multimesh:
		g_all = grass.multimesh.instance_count
		for i: int in g_all:
			var w := grass.global_transform * grass.multimesh.get_instance_transform(i).origin
			if Vector2(w.x - c.x, w.z - c.z).length() < FOOTPRINT_R + 0.3:
				g_in += 1
	_check("no plant or grass inside the footprint", chunks > 0 and g_all > 0 and inside == 0 and g_in == 0,
		"%d plants in %d patches, %d of %d grass clumps inside %s" % [inside, chunks, g_in, g_all, ", ".join(examples)])


## A throw-away trimesh of every gazebo mesh (not the map or globe holograms) on a spare layer; rays straight up from
## a grid over the deck within 3.5 m of the centre, from 1.2 m (over the projector's light cone and the benches) to 4 m.
func _check_headroom() -> void:
	var c := _centre()
	var body := StaticBody3D.new()
	body.collision_layer = PROBE_LAYER
	body.collision_mask = 0
	hub.add_child(body)
	for m: Node in gz.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		# v3.2 merge: the holo map's runtime meshes (no owner) float over the projector on purpose; skip them
		if mi.mesh == null or String(mi.name).begins_with("holotable_") or mi.owner == null:
			continue
		var cs := CollisionShape3D.new()
		cs.shape = mi.mesh.create_trimesh_shape()
		body.add_child(cs)
		cs.global_transform = mi.global_transform
	for _i: int in 4:
		await physics_frame
	var space := body.get_world_3d().direct_space_state
	var lowest := 99.0
	var rays := 0
	var x := -HEADROOM_R
	while x <= HEADROOM_R + 0.01:
		var z := -HEADROOM_R
		while z <= HEADROOM_R + 0.01:
			if Vector2(x, z).length() <= HEADROOM_R:
				var from := c + Vector3(x, DECK_TOP + 1.2, z)
				var q := PhysicsRayQueryParameters3D.create(from, c + Vector3(x, DECK_TOP + 12.0, z), PROBE_LAYER)
				q.hit_back_faces = true
				var hit := space.intersect_ray(q)
				rays += 1
				if not hit.is_empty():
					lowest = minf(lowest, (hit["position"] as Vector3).y - c.y - DECK_TOP)
			z += 0.5
		x += 0.5
	body.queue_free()
	_check("at least 4 m clear headroom over the deck within 3.5 m of the centre", lowest >= HEADROOM,
		"lowest thing overhead %.2f m above the deck (%d rays)" % [lowest, rays])


func _check_walk_and_travel() -> void:
	var c := _centre()
	var fwd := gz.global_basis.z.normalized()
	var side := gz.global_basis.x.normalized()
	var start := c + fwd * 12.0
	start.y = 0.2
	player.global_position = start
	for _i: int in 20:
		await physics_frame
	# up the front stair onto the deck, then straight across the projector (over the lens) to the far side
	var res := await _walk([c + fwd * 7.6, c + fwd * 5.2, c + fwd * 2.2])
	var y := player.global_position.y - c.y
	_check("the Player walks up the front stair onto the deck", res[0] and absf(y - DECK_TOP) < 0.15,
		res[1] if not res[0] else "on the deck at %.2f m, %.2f m from the centre" % [y, Vector2(player.global_position.x - c.x, player.global_position.z - c.z).length()])
	res = await _walk([c + fwd * 0.4, c - fwd * 2.2])
	y = player.global_position.y - c.y
	_check("the Player walks straight across the floor projector", res[0] and absf(y - DECK_TOP) < 0.15 and float(res[2]) < PROJ_TOP + 0.08,
		res[1] if not res[0] else "highest %.2f m over the base on the way, back on the deck at %.2f m" % [float(res[2]), y])
	# E from 3 m: stand on the deck 3 m to the side of the centre, facing it
	var ht := gz.find_child("HolotableTravel", true, false)
	player.global_position = c + side * USE_REACH + Vector3.UP * (DECK_TOP + 0.05)
	player.velocity = Vector3.ZERO
	for _i: int in 30:
		await physics_frame
	player.look_at(Vector3(c.x, player.global_position.y, c.z), Vector3.UP)
	for _i: int in 10:
		await physics_frame
	var flat := Vector2(player.global_position.x - c.x, player.global_position.z - c.z).length()
	var near: Object = player.call("_find_usable")
	_key(KEY_E)
	for _i: int in 6:
		await process_frame
	# v3.2 merge: with the holo map mounted, E opens holo mode (the map you travel from) instead of the plain list
	var hm: Node = ht.get("holo_mode") if ht != null else null
	var holo_on := hm != null and bool(hm.get("active"))
	var opened := ht != null and (bool(ht.get("is_open")) or holo_on)
	_check("E opens the holo map / travel from about 3 m away", near == ht and opened and flat > USE_REACH - 0.15,
		"%.2f m from the centre: use target %s, open %s" % [flat, str((near as Node).name) if near else "none", str(opened)])
	if holo_on:
		_key(KEY_E)
		for _i: int in 30:
			await process_frame
	elif opened:
		ht.call("close")
		for _i: int in 30:
			await process_frame


## Walks the real Player through the points; returns [ok, where it got stuck, highest Y over the base on the way].
func _walk(route: Array[Vector3]) -> Array:
	var c := _centre()
	player.set("auto_speed", 3.0)
	var ok := true
	var at := ""
	var top := -99.0
	for wp: Vector3 in route:
		var n := 0
		while true:
			var p := player.global_position
			top = maxf(top, p.y - c.y)
			var to := Vector3(wp.x - p.x, 0.0, wp.z - p.z)
			if to.length() < 0.3:
				break
			player.set("auto_dir", to)
			await physics_frame
			n += 1
			if n > 900:
				ok = false
				at = "stuck before %s at %s" % [str(wp.snapped(Vector3.ONE * 0.01)), str(player.global_position.snapped(Vector3.ONE * 0.01))]
				break
		if not ok:
			break
	player.set("auto_dir", Vector3.ZERO)
	for _i: int in 40:
		await physics_frame
	return [ok, at, top]


func _key(k: Key) -> void:
	for down: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = k
		ev.physical_keycode = k
		ev.pressed = down
		get_root().push_input(ev)


func _finish(t0: int) -> void:
	var ours := PackedStringArray()
	for line: String in catcher.ours:
		if line.contains("test_gazebo") or line.contains("gazebo_holotable") or line.contains("holotable"):
			ours.append(line)
	_check("no script errors or warnings from the gazebo or this test", ours.is_empty(), "%d (all logged: %d)" % [ours.size(), catcher.ours.size()])
	var passed := 0
	for r: Array in results:
		if r[1]:
			passed += 1
		print("GAZEBO %s  %s  %s" % ["PASS" if r[1] else "FAIL", r[0], r[2]])
	for line: String in catcher.ours:
		print("GAZEBO   ", line)
	var all_ok := passed == results.size()
	print("GAZEBO %d/%d checks passed in %.1f s (real time); RESULT %s" % [passed, results.size(), float(Time.get_ticks_msec() - t0) / 1000.0, "PASS" if all_ok else "FAIL"])
	quit(0 if all_ok else 1)
