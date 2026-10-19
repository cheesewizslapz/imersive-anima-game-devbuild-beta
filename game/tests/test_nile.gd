extends SceneTree
## Sefarrun scene test (nile assembly, Oct 11, 2026).
##   godot --headless --debug --fixed-fps 120 --path <project> --script res://tests/test_nile.gd [-- --preview]
## Loads region 2 (scenes/regions/nile_main.tscn) the way travel does (no portal: the region's own arrival point),
## then checks: no script errors or warnings from our files; the player stands on the ground at the Traveller's
## Landing facing the tombs; the landing's real beacon is wired (the stand-in is gone) and says "E: travel home";
## the real Player walks up the processional road's ramp into the plaza and up a terrace stair (streets, ramps and
## stairs are walkable); the city's pieces, collision, the landmarks (bigger tombs), plants, creatures and townsfolk are all there at real
## positions; nothing floats (ground creatures and people on the ground, water creatures on the water); then at night:
## night lights on, townsfolk follow the night routine, bats leave their palms, everything still at real positions.
## Prints NILE lines and ends with RESULT PASS or RESULT FAIL.

const SCENE := "res://scenes/regions/nile_main.tscn"
const ARRIVAL := Vector3(-575.0, 14.0, -48.0)


class Catcher extends Logger:
	var ours: PackedStringArray = PackedStringArray()
	var engine: PackedStringArray = PackedStringArray()

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		var kind := "WARNING" if error_type == ERROR_TYPE_WARNING else ("SCRIPT ERROR" if error_type == ERROR_TYPE_SCRIPT else "ERROR")
		var text := "%s %s:%d %s %s" % [kind, file, line, code, rationale]
		if file.begins_with("res://") or code.contains("res://") or rationale.contains("res://") or error_type == ERROR_TYPE_SCRIPT:
			ours.append(text)
		else:
			engine.append(text)

	func _log_message(_message: String, _error: bool) -> void:
		pass


var catcher: Catcher = Catcher.new()
var checks: Array[Array] = []
var info: PackedStringArray = PackedStringArray()
var region: Node3D
var terrain_data: Object


func _initialize() -> void:
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(name: String, ok: bool, note: String = "") -> void:
	checks.append([name, ok, note])


func _run() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	var fails := PackedStringArray()
	var scripts := _scripts_under("res://scripts/nile")
	scripts.append("res://tools/build_nile.gd")
	for path: String in scripts:
		if load(path) == null:
			fails.append(path)
	_check("the region's %d scripts compile" % scripts.size(), fails.is_empty(), str(fails))
	var t_load := Time.get_ticks_msec()
	var ps: PackedScene = load(SCENE)
	_check("scene loads (on the region shell)", ps != null and ps.get_state().get_base_scene_state() != null,
		"%d ms" % (Time.get_ticks_msec() - t_load))
	if ps == null:
		_finish(t0)
		return
	region = ps.instantiate() as Node3D
	if "--preview" in OS.get_cmdline_user_args():
		region.set_meta(&"flora_density", 0.25)
	var t_inst := Time.get_ticks_msec()
	root.add_child(region)
	current_scene = region
	var t_ready := Time.get_ticks_msec() - t_inst
	var day_night := region.get_node_or_null(^"Sky/DayNight")
	if day_night:
		day_night.call("snap_to", 0.0)
	var t3d := region.find_child("Terrain3D", true, false)
	terrain_data = t3d.get("data") if t3d else null
	for _i: int in 240:
		await physics_frame
	await process_frame
	# --- arrival and beacon -------------------------------------------------------------------------------------
	var player := region.get_node_or_null(^"Player") as CharacterBody3D
	var p := player.global_position if player else Vector3.INF
	_check("player stands on the ground at the Traveller's Landing", player != null and player.is_on_floor()
		and Vector2(p.x - ARRIVAL.x, p.z - ARRIVAL.z).length() < 1.6 and absf(p.y - ARRIVAL.y) < 0.35,
		"at %s, on floor %s" % [str(p.snapped(Vector3.ONE * 0.01)), str(player.is_on_floor()) if player else "-"])
	var fwd := -player.global_basis.z if player else Vector3.ZERO
	var to_tomb := Vector3(-1253.6 - p.x, 0.0, -182.5 - p.z).normalized()
	_check("faces the great tomb", fwd.dot(to_tomb) > 0.93, "forward %s" % str(fwd.snapped(Vector3.ONE * 0.01)))
	var beacons: Array = region.get("beacons")
	var real := false
	for b: Variant in beacons:
		var bn := b as Node
		if bn and str(bn.get_path()).contains("/Landmarks/Monuments/landing/"):
			real = true
	_check("the landing's own beacon is wired (react=travel), the stand-in is gone", beacons.size() == 1 and real
		and get_nodes_in_group(&"travel_beacon_stand_in").is_empty(), "%d beacon(s), real %s" % [beacons.size(), real])
	if not beacons.is_empty() and player:
		var beacon := beacons[0] as Node3D
		var away := Vector3(ARRIVAL.x - beacon.global_position.x, 0.0, ARRIVAL.z - beacon.global_position.z).normalized()
		player.global_position = beacon.global_position + away * 2.0 + Vector3.UP * 0.2
		player.look_at(Vector3(beacon.global_position.x, player.global_position.y, beacon.global_position.z), Vector3.UP)
		for _i: int in 40:
			await physics_frame
		var near: Variant = player.call("_find_usable")
		var hint := str(region.get_node("Hud").get("hint").text)
		_check("at the beacon the hint says 'E: travel home'", near == beacon and hint == "E: travel home",
			"target %s, hint '%s'" % [str((near as Node).name) if near else "none", hint])
		player.global_position = ARRIVAL + Vector3.UP * 0.3
	# --- city -----------------------------------------------------------------------------------------------------
	var kits := region.find_children("*", "KitChunk", true, false)
	var kit_rows := 0
	var kit_mesh := 0
	for k: Node in kits:
		var kc := k as KitChunk
		if kc.plant_mesh:
			kit_mesh += 1
		if kc.collision_shape:
			kit_rows += kc.instance_total
	_check("city and landmark pieces drawn as chunks, all with meshes", kits.size() > 200 and kit_mesh == kits.size(), "%d chunks" % kits.size())
	var want_rows := 0
	var lm: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/nile/landmarks.json"))
	for pl: Dictionary in (lm as Dictionary)["placements"]:
		var f := str(pl["file"])
		if f.begins_with("mastaba") or f.begins_with("causeway_pillar") or f.begins_with("causeway_lamp"):
			want_rows += 1
	var cp0: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/nile/city_placements.json"))
	for pl: Dictionary in (cp0 as Dictionary)["placements"]:
		var f := str(pl["file"]).get_file()
		if not (f.begins_with("palace") or f.begins_with("temple_great") or f.begins_with("plaza_crystal") or f.begins_with("lighthouse")
				or f.begins_with("gate_pylon") or f.begins_with("bazaar_") or f.begins_with("pier_") or f.begins_with("boat_")):
			want_rows += 1
	_check("collision for every repeated piece (houses, walls, stairs, lamps, stalls, mastabas, causeway posts)", kit_rows == want_rows,
		"%d of %d pieces with collision" % [kit_rows, want_rows])
	var hp := Vector3.ZERO
	var cp: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/nile/city_placements.json"))
	for pl: Dictionary in (cp as Dictionary)["placements"]:
		if str(pl["file"]).ends_with("house_h01_cube_pearl.glb"):
			var at: Array = pl["at"]
			hp = Vector3(float(at[0]), float(at[1]), float(at[2]))
			break
	var house_hit := _ray(hp + Vector3.UP * 40.0, 60.0)
	var roof_ok := not is_nan(house_hit) and house_hit > _ground(hp.x, hp.z) + 2.5
	_check("a house is solid (its roof stops a ray)", roof_ok, "at %s: hit %.2f over ground %.2f" % [str(hp), house_hit, _ground(hp.x, hp.z)])
	var heroes := region.get_node_or_null(^"World/Sefarrun/City/Heroes")
	_check("hero buildings placed (palace, temple, fountain, lighthouse, pylons, bazaar, piers, boats)", heroes != null and heroes.get_child_count() == 58,
		"%d" % (heroes.get_child_count() if heroes else 0))
	# --- walking: streets, ramps and a terrace stair (the real Player, driven like the hub's walk test) -----------
	if player:
		# the road's first ramp (the city helper's ramp data: foot (93.3, -11.57) at the quay level, top (49.65, -6.06))
		var road: Array = [Vector3(123.1, -5.0, -15.3), Vector3(93.3, -5.0, -11.57), Vector3(49.65, 0.0, -6.06),
			Vector3(18.0, 0.0, -2.0), Vector3(12.0, 0.0, 14.0)]
		await _teleport(player, road[0])
		await _walk(player, "walk: quay landing, up the processional road's ramp, into the plaza", road, 6.5, 0.0)
		await _logic_time("at the plaza (townsfolk and city around)")
		# a terrace-wall stair (piece at (44.8, -5, -68.0), turned 90): it climbs along the wall face, 40 degrees,
		# from its south end to a landing at the top, then onto the wall top and terrace 1
		var stair: Array = [Vector3(52.0, -5.0, -63.5), Vector3(45.95, -5.0, -63.5), Vector3(45.95, 0.0, -71.4), Vector3(40.8, 0.0, -71.4)]
		await _teleport(player, stair[0])
		await _walk(player, "walk: up a terrace stair from the quay street to terrace 1", stair, 4.2, 0.0)
		await _teleport(player, ARRIVAL)
	# --- landmarks ------------------------------------------------------------------------------------------------
	var great := region.get_node_or_null(^"World/Sefarrun/Landmarks/Monuments/great") as Node3D
	var big_a := region.get_node_or_null(^"World/Sefarrun/Landmarks/Monuments/big_a") as Node3D
	var big_b := region.get_node_or_null(^"World/Sefarrun/Landmarks/Monuments/big_b") as Node3D
	_check("great tomb 1.3x, big tombs 1.25x", great != null and big_a != null and big_b != null and absf(great.scale.x - 1.3) < 0.001
		and absf(big_a.scale.x - 1.25) < 0.001 and absf(big_b.scale.x - 1.25) < 0.001)
	var motion := region.get_node_or_null(^"World/Sefarrun/Landmarks/Motion")
	_check("pylon crystals bob and the halos turn", motion != null and int(motion.call("mover_count")) >= 20,
		"%d moving parts" % (int(motion.call("mover_count")) if motion else 0))
	var tomb_top := _ray(Vector3(-1253.56, 200.0, -182.54), 200.0)
	_check("the great tomb is solid and stands on the plateau (y 38)", not is_nan(tomb_top) and tomb_top > 60.0, "top hit %.1f" % tomb_top)
	# --- plants ---------------------------------------------------------------------------------------------------
	var chunks := region.find_children("*", "FloraChunk", true, false)
	var fl := 0
	var fl_mesh := 0
	var planted := 0
	var crop_rows := 0
	for c: Node in chunks:
		var fc := c as FloraChunk
		if not fc.data_file.contains("/nile/flora/"):
			continue   # city and landmark pieces
		fl += 1
		if fc.plant_mesh:
			fl_mesh += 1
		var nm := str(c.name)
		if not (nm.ends_with("_mid") or nm.ends_with("_far") or nm.ends_with("_plain")):
			planted += fc.instance_total
			if c is KitChunk:
				crop_rows += fc.instance_total
	_check("plants: chunks with meshes", fl > 1000 and fl_mesh == fl, "%d chunks" % fl)
	# field rows are never thinned; everything else follows the density knob
	var want := float(crop_rows) + (52000.0 - float(crop_rows)) * FloraChunk.density
	_check("plants built (all 52,000 placements at this density; 8,056 field rows always)", crop_rows == 8056 and absf(float(planted) - want) < want * 0.03 + 50.0,
		"%d planted at density %.2f (%d field rows)" % [planted, FloraChunk.density, crop_rows])
	# --- creatures and townsfolk by day ---------------------------------------------------------------------------
	var creatures := region.get_node_or_null(^"World/Sefarrun/Life/Creatures")
	var n_cre := _count_actors(creatures)
	_check("creatures spawned (wanderers, herds, flyers, river giants, lurkers, bats, caravans, leviathans)", n_cre >= 300, "%d" % n_cre)
	var towns := region.get_node_or_null(^"World/Sefarrun/Life/Townsfolk")
	var out_day := int(towns.get("out_count")) if towns else 0
	_check("townsfolk out by day follow the routine (66)", towns != null and str(towns.get("phase")) == "day" and out_day == 66,
		"phase %s, %d out" % [str(towns.get("phase")) if towns else "-", out_day])
	var talkers := 0
	for w: Node in get_nodes_in_group(&"nile_townsfolk"):
		if w.find_child("Talk", false, false) != null:
			talkers += 1
	_check("every townsperson has a talk bubble (sayings_nile kinds)", talkers == 66, "%d" % talkers)
	var bad := _bad_transforms(region)
	_check("every node has a real position (day)", bad.is_empty(), str(bad.slice(0, 4)))
	var floating := _floating(creatures, towns)
	_check("nothing floats or sinks (ground creatures and people on the ground, river creatures on the water)", floating.is_empty(),
		str(floating.slice(0, 6)))
	# --- night ----------------------------------------------------------------------------------------------------
	# stand by a palm grove first, so its bats are awake (creatures far from the camera rest)
	var bats := region.find_children("palmbat*", "Node3D", true, false)
	var bat0: Node3D = null
	for b: Node in bats:
		if b is NileRoostBat:
			bat0 = b as Node3D
			break
	if bat0 and player:
		player.global_position = bat0.global_position + Vector3(6.0, 0.0, 6.0)
		var gy := _ground(player.global_position.x, player.global_position.z)
		player.global_position.y = (gy if not is_nan(gy) else player.global_position.y) + 0.5
		for _i: int in 180:
			await physics_frame
	if day_night:
		day_night.call("snap_to", 1.0)
	for _i: int in 420:
		await physics_frame
	var lights := 0
	for o: Node in get_nodes_in_group(&"night_lights"):
		if region.is_ancestor_of(o) and (o as Light3D).visible and (o as Light3D).light_energy > 0.5:
			lights += 1
	_check("night: the plaza, bazaar, harbour, citadel and landing lights are on", lights >= 12, "%d lights on" % lights)
	var out_night := int(towns.get("out_count")) if towns else 0
	_check("night: townsfolk follow the night routine (19 out)", towns != null and str(towns.get("phase")) == "night" and out_night == 19,
		"phase %s, %d out" % [str(towns.get("phase")) if towns else "-", out_night])
	var flying := 0
	for b: Node in region.find_children("palmbat*", "Node3D", true, false):
		if b is NileRoostBat and (b as NileRoostBat).flying:
			flying += 1
	_check("night: the palm bats leave their roosts", flying > 0, "%d flying" % flying)
	bad = _bad_transforms(region)
	_check("every node has a real position (night)", bad.is_empty(), str(bad.slice(0, 4)))
	floating = _floating(creatures, towns)
	_check("night: nothing floats or sinks", floating.is_empty(), str(floating.slice(0, 6)))
	await _logic_time("by a palm grove at night (bats out)")
	print("NILE scene ready in %d ms (instancing), %d nodes" % [t_ready, _count(region)])
	for line: String in info:
		print("NILE info: ", line)
	region.queue_free()
	await process_frame
	_finish(t0)


## Information only (no pass or fail): wall-clock time per frame here, which headless (no drawing) is the game's
## scripts plus physics. Meaningful with --fixed-fps (the frames then run back to back).
func _logic_time(where: String) -> void:
	await process_frame
	var t0 := Time.get_ticks_usec()
	for _i: int in 240:
		await process_frame
	var ms := float(Time.get_ticks_usec() - t0) / 240.0 / 1000.0
	info.append("scripts + physics %s: %.2f ms per frame (headless, this 2-core machine)" % [where, ms])


func _teleport(player: CharacterBody3D, p: Vector3) -> void:
	var g := _ground(p.x, p.z)
	player.global_position = Vector3(p.x, (g if not is_nan(g) else p.y) + 0.3, p.z)
	player.velocity = Vector3.ZERO
	for _i: int in 60:
		await physics_frame


## Drives the Player through the points (auto_dir); passes when every point is reached in time and it ends
## standing within 0.3 m of the expected height.
func _walk(player: CharacterBody3D, leg: String, points: Array, speed: float, expect_y: float) -> void:
	player.set("auto_speed", speed)
	var frames := 0
	for wp: Vector3 in points:
		var limit := 600 + int(Vector2(wp.x - player.global_position.x, wp.z - player.global_position.z).length() / speed * 120.0 * 2.5)
		var n := 0
		while true:
			var p := player.global_position
			var to := Vector3(wp.x - p.x, 0.0, wp.z - p.z)
			if to.length() < 0.5:
				break
			player.set("auto_dir", to)
			await physics_frame
			frames += 1
			n += 1
			if n > limit:
				player.set("auto_dir", Vector3.ZERO)
				_check(leg, false, "stuck before %s at %s" % [str(wp), str(player.global_position.snapped(Vector3.ONE * 0.01))])
				return
	player.set("auto_dir", Vector3.ZERO)
	for _i: int in 60:
		await physics_frame
	var y := player.global_position.y
	_check(leg, absf(y - expect_y) < 0.3 and player.is_on_floor(), "ended at %s (expected y %.1f), %.1f s game time" % [
		str(player.global_position.snapped(Vector3.ONE * 0.01)), expect_y, float(frames) / 120.0])


func _ground(x: float, z: float) -> float:
	if terrain_data == null:
		return NAN
	return float(terrain_data.call("get_height", Vector3(x, 0.0, z)))


func _ray(from: Vector3, length: float) -> float:
	var q := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * length, 1)
	var hit := region.get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return NAN
	var hp: Vector3 = hit["position"]
	return hp.y


func _count_actors(n: Node) -> int:
	if n == null:
		return 0
	var c := 0
	for g: Node in n.get_children():
		for a: Node in g.get_children():
			if a.get_script() != null and str((a.get_script() as Script).resource_path).ends_with("herd_manager.gd"):
				c += int(a.get("count"))
			else:
				c += 1
	return c


## Ground creatures and townspeople more than 0.6 m above or below what is under them; water creatures not on -8.
func _floating(creatures: Node, towns: Node) -> PackedStringArray:
	var out := PackedStringArray()
	var actors: Array[Node3D] = []
	if creatures:
		for g: Node in creatures.get_children():
			for a: Node in g.get_children():
				actors.append(a as Node3D)
	if towns:
		for w: Node in towns.get_children():
			if (w as Node3D).visible:
				actors.append(w as Node3D)
	for a: Node3D in actors:
		var p := a.global_position
		var path := str(a.name)
		var script_path := str((a.get_script() as Script).resource_path) if a.get_script() else ""
		if script_path.ends_with("flyer.gd") or script_path.ends_with("route_mover.gd") or script_path.ends_with("roost_bat.gd"):
			continue   # flyers fly, caravans follow the terrain by script, bats hang (checked by their own roost)
		if script_path.ends_with("herd_manager.gd"):
			for c: Node3D in a.get("nodes"):
				var cg := _ground(c.global_position.x, c.global_position.z)
				if not is_nan(cg) and absf(c.global_position.y - cg) > 0.6:
					out.append("%s critter at %s (ground %.2f)" % [path, str(c.global_position.snapped(Vector3.ONE * 0.1)), cg])
			continue
		if script_path.ends_with("river_creature.gd"):
			var st := str(a.get("state"))
			if st in ["wallow", "yawn", "swim"] and absf(p.y + 8.0) > 0.05:
				out.append("%s %s at y %.2f" % [path, st, p.y])
			elif st == "bask":
				var gb := _ground(p.x, p.z)
				if absf(p.y - gb) > 0.6:
					out.append("%s basking at y %.2f (ground %.2f)" % [path, p.y, gb])
			continue
		var g := _ground(p.x, p.z)
		var top := _ray(p + Vector3.UP * 3.0, 8.0)
		var under := top if not is_nan(top) else g
		if is_nan(under):
			continue
		if absf(p.y - under) > 0.6 and absf(p.y - g) > 0.6:
			out.append("%s at %s (under it %.2f, terrain %.2f)" % [path, str(p.snapped(Vector3.ONE * 0.1)), under, g])
	return out


func _finish(t0: int) -> void:
	var passed := 0
	for c: Array in checks:
		if c[1]:
			passed += 1
		print("NILE %s  %s  %s" % ["PASS" if c[1] else "FAIL", c[0], c[2]])
	print("NILE script/engine problems from res:// (errors and warnings): %d" % catcher.ours.size())
	for e: String in catcher.ours.slice(0, 20):
		print("NILE   ", e)
	print("NILE other engine messages (not from our files): %d" % catcher.engine.size())
	for e: String in catcher.engine.slice(0, 8):
		print("NILE   (engine) ", e)
	var ok := passed == checks.size() and catcher.ours.is_empty()
	print("NILE %d/%d checks passed in %.1f s; RESULT %s" % [passed, checks.size(), float(Time.get_ticks_msec() - t0) / 1000.0, "PASS" if ok else "FAIL"])
	quit(0 if ok else 1)


func _scripts_under(dir_path: String) -> PackedStringArray:
	var out := PackedStringArray()
	var d := DirAccess.open(dir_path)
	if d == null:
		return out
	for f: String in d.get_files():
		if f.ends_with(".gd"):
			out.append(dir_path.path_join(f))
	return out


func _bad_transforms(n: Node) -> PackedStringArray:
	var out := PackedStringArray()
	if n is Node3D and not (n as Node3D).global_transform.is_finite():
		out.append(str(n.get_path()))
	for k: Node in n.get_children():
		out.append_array(_bad_transforms(k))
	return out


func _count(n: Node) -> int:
	var c := 1
	for k: Node in n.get_children():
		c += _count(k)
	return c
