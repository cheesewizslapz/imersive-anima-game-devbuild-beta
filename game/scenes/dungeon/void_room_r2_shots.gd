extends SceneTree
## Void room round 2 pictures (voidroom, Oct 12, 2026): the entrance view, the two corner views for the seam test (a wall-floor
## corner and a wall-ceiling corner, each looked at straight on), the 8-frame turn from the fight floor centre, pull at 1,
## and a frame timing. Writes <out>/seams.json with where each seam falls on the screen (the analysis script reads it).
##   DISPLAY=:N godot --rendering-driver opengl3 --resolution 1280x720 --path <proj> --script res://scenes/dungeon/void_room_r2_shots.gd
##     -- --out=<dir> [--only=entrance|corners|turn|pull|time|hub] [--mode=0|1] [--tag=name]
## --mode=0 puts the hall's shared material back in object space (the negative control for the seam test).
## (this machine has no GPU: these come from the software OpenGL renderer)

var out_dir := "/tmp/void_room_r2"
var only := "all"
var mode := 1
var tag := ""
var cam: Camera3D
var room: Node3D
var seams := {}


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
		elif a.begins_with("--only="):
			only = a.substr(7)
		elif a.begins_with("--mode="):
			mode = int(a.substr(7))
		elif a.begins_with("--tag="):
			tag = a.substr(6)
	DirAccess.make_dir_recursive_absolute(out_dir)
	create_timer(900.0).timeout.connect(func() -> void:
		print("R2SHOTS TIMEOUT")
		quit(1))
	_run.call_deferred()


func _run() -> void:
	if only == "hub":
		await _hub()
	else:
		await _hall()
	quit()


func _clean(scene: Node) -> void:
	var hud := scene.get_node_or_null(^"Hud") as CanvasLayer
	if hud:
		hud.visible = false
	cam = Camera3D.new()
	cam.fov = 70.0
	cam.near = 0.1
	cam.far = 400.0
	scene.add_child(cam)
	cam.make_current()


func _look(from: Vector3, at: Vector3) -> void:
	cam.global_position = from
	cam.look_at(at, Vector3.UP)


func _hall() -> void:
	room = (load("res://scenes/dungeon/void_room_test.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(room)
	current_scene = room
	_clean(room)
	for _i in 30:
		await process_frame
	(room.get_node("Player") as Node3D).global_position = Vector3(40.0, 0.0, 40.0) if only != "floor" else Vector3(-8.0, 0.02, 0.0)   # out of the way (the floor pictures want the player standing there)
	for _i in 15:
		await process_frame
	var mat := room.call("room_material") as ShaderMaterial
	if tag.contains("noshadow"):
		(room.find_child("FightLight", true, false) as SpotLight3D).shadow_enabled = false
	if mode == 0:
		_emulate_round1()
	if only == "floor":
		var pl := room.get_node("Player") as Node3D
		pl.rotation.y = -PI * 0.5
		for _i in 20:
			await process_frame
		_look(Vector3(-17.2, 2.2, 0.0), Vector3(2.0, 1.0, 0.0))
		await _shot("r2_floor_standing")
		_look(Vector3(-13.5, 2.4, 3.0), Vector3(-8.0, 0.4, 0.0))
		await _shot("r2_floor_standing_side")
		_look(Vector3(-8.0, 3.6, 0.05), Vector3(-8.0, 0.0, 0.0))
		await _shot("r2_floor_feet_down")
		_look(Vector3(-4.0, 1.7, 0.0), Vector3(8.0, 0.0, 4.0))
		await _shot("r2_floor_lattice_view")
		_look(Vector3(2.0, 3.0, -9.5), Vector3(-1.0, 0.0, 6.0))
		await _shot("r2_floor_ring_edge")
		_look(Vector3(6.0, 2.6, -5.0), Vector3(18.0, 0.0, 0.0))
		await _shot("r2_floor_boss_step")
		for lat: float in [0.0, 1.0]:
			room.call("set_floor_lattice", lat)
			_look(Vector3(-17.2, 2.2, 0.0), Vector3(2.0, 1.0, 0.0))
			await _shot("r2_floor_lattice_%d" % int(lat * 10))
		room.call("set_floor_lattice", 0.35)
	if only in ["all", "entrance"]:
		_look(Vector3(-17.2, 1.9, 0.0), Vector3(10.0, 3.0, 0.0))
		await _shot("r2_entrance")
	if only in ["all", "corners"]:
		# wall-floor corner at eye height, looking straight at the south wall's foot
		await _corner("corner_floor", Vector3(9.0, 1.7, 9.5), Vector3(9.0, 0.0, 14.0))
		# the same corner from a higher vantage (both faces at 45 degrees to the view)
		await _corner("corner_floor45", Vector3(9.0, 7.0, 7.5), Vector3(9.0, 0.0, 14.0))
		# wall-ceiling corner at eye height, looking up at the seam where the south wall meets the ceiling
		await _corner("corner_ceiling", Vector3(6.0, 1.7, 3.0), Vector3(6.0, 15.0, 14.0))
	if only == "sphere":
		# the reference: the same views with the hall hidden and ONE seamless sphere around the camera wearing the same room material
		# (parallax, lattice, dust, scuffs, rim and mirror off, so only the sky itself is left)
		var sph := _sphere_reference()
		_set_hall_visible(false, sph)
		for x: float in [-8.0, -6.0, 6.0, 8.0, 10.0]:
			var edge_z := sqrt(maxf(144.0 - x * x, 0.0)) + 0.8
			await _corner("set_floor_%d" % int(x), Vector3(x, 1.7, edge_z), Vector3(x, 0.0, 14.0))
			await _corner("set_ceiling_%d" % int(x), Vector3(x, 1.7, 3.0), Vector3(x, 15.0, 14.0))
	if only == "refpair":
		# the exact seam test: the hall (surface effects, lattice and parallax off, so only the sky is left) against ONE seamless
		# sphere around it wearing the same material, same views; where they agree there is no seam
		var mm := room.call("room_material") as ShaderMaterial
		for k: String in PURE_SKY:
			mm.set_shader_parameter(StringName(k), 0.0)
		var sph2 := _sphere_reference()
		sph2.visible = false
		var views := [["floor_6", Vector3(6.0, 1.7, sqrt(144.0 - 36.0) + 0.8), Vector3(6.0, 0.0, 14.0)], ["floor_m8", Vector3(-8.0, 1.7, sqrt(144.0 - 64.0) + 0.8), Vector3(-8.0, 0.0, 14.0)],
				["ceiling_6", Vector3(6.0, 1.7, 3.0), Vector3(6.0, 15.0, 14.0)], ["ceiling_m8", Vector3(-8.0, 1.7, 3.0), Vector3(-8.0, 15.0, 14.0)],
				["floor45_9", Vector3(9.0, 7.0, 7.5), Vector3(9.0, 0.0, 14.0)], ["entrance", Vector3(-17.2, 1.9, 0.0), Vector3(10.0, 3.0, 0.0)],
				["east", Vector3(0.0, 1.7, 0.0), Vector3(30.0, 4.0, 0.0)], ["up", Vector3(0.0, 1.7, 0.0), Vector3(2.0, 15.0, 4.0)]]
		for v: Array in views:
			sph2.visible = false
			_set_hall_visible(true, sph2)
			_look(v[1], v[2])
			await _shot("pair_hall_" + str(v[0]))
			_set_hall_visible(false, sph2)
			sph2.visible = true
			await _shot("pair_sphere_" + str(v[0]))
	if only == "seamset":
		# the same two corners looked at straight on from several spots along the wall (more pixels for the statistics)
		for x: float in [-8.0, -6.0, 6.0, 8.0, 10.0]:
			var edge_z := sqrt(maxf(144.0 - x * x, 0.0)) + 0.8
			await _corner("set_floor_%d" % int(x), Vector3(x, 1.7, edge_z), Vector3(x, 0.0, 14.0))
			await _corner("set_ceiling_%d" % int(x), Vector3(x, 1.7, 3.0), Vector3(x, 15.0, 14.0))
	if only in ["all", "turn"]:
		for i in 8:
			var yaw := TAU * float(i) / 8.0
			_look(Vector3(0.0, 1.7, 0.0), Vector3(sin(yaw), 0.0, -cos(yaw)) * 10.0 + Vector3(0.0, 3.2, 0.0))
			await _shot("r2_turn_%d" % i)
	if only in ["all", "pull"]:
		room.call("set_pull", 1.0, true)
		for _i in 40:
			await process_frame
		_look(Vector3(-17.2, 1.9, 0.0), Vector3(10.0, 3.0, 0.0))
		await _shot("r2_pull_1_entrance")
		_look(Vector3(0.0, 1.7, 0.0), Vector3(2.0, 15.0, 4.0))
		await _shot("r2_pull_1_ceiling")
		_look(Vector3(-4.0, 1.7, 0.0), Vector3(19.0, 2.0, 0.0))
		await _shot("r2_pull_1_boss")
		room.call("set_pull", 0.0, true)
	if only == "timeab":
		# frame time of three set-ups inside ONE process, switched back and forth (a shared machine is noisy):
		# A round 1's shader file + round 1 materials, B the new shader in object mode (same materials), C the room material
		var names := {"GlassWallEast": "wall", "GlassWallWest": "wall", "GlassFloor": "floor", "GlassCeiling": "ceiling", "GlassStep": "step"}
		var seed_of := {"GlassWallEast": 23.0, "GlassWallWest": 71.0, "GlassFloor": 137.0, "GlassCeiling": 311.0, "GlassStep": 457.0}
		var setA := {}
		var setB := {}
		for nm: String in names:
			var base := load("/home/claude/w/wk_vroom/backup_r1/materials/void_room_%s.tres" % names[nm]) as ShaderMaterial
			setB[nm] = base.duplicate()
			var ma := base.duplicate() as ShaderMaterial
			ma.shader = load("/home/claude/w/wk_vroom/backup_r1/void_glass.gdshader") as Shader
			setA[nm] = ma
			var mi := room.find_child(nm, true, false) as MeshInstance3D
			mi.set_instance_shader_parameter(&"seed", seed_of[nm])
			mi.set_instance_shader_parameter(&"vortex_centre", mi.get_aabb().get_center())
		var roomm := room.call("room_material") as Material
		_look(Vector3(-17.2, 1.9, 0.0), Vector3(10.0, 3.0, 0.0))
		var acc := {"A_round1_shader": [], "B_new_shader_object_mode": [], "C_room_mode": []}
		for round in 4:
			for key: String in acc:
				for nm: String in names:
					var mi2 := room.find_child(nm, true, false) as MeshInstance3D
					mi2.material_override = setA[nm] if key.begins_with("A") else (setB[nm] if key.begins_with("B") else roomm)
				for _i in 3:
					await process_frame
					await RenderingServer.frame_post_draw
				var t0 := Time.get_ticks_usec()
				for _i in 5:
					await process_frame
					await RenderingServer.frame_post_draw
				(acc[key] as Array).append(float(Time.get_ticks_usec() - t0) / 5000.0)
		for key: String in acc:
			var arr: Array = acc[key]
			arr.sort()
			seams["ms_" + key] = {"all": arr, "median": arr[arr.size() / 2], "min": arr[0]}
			print("R2SHOTS TIMEAB ", key, " ", arr)
	if only in ["all", "time"]:
		_look(Vector3(-17.2, 1.9, 0.0), Vector3(10.0, 3.0, 0.0))
		for _i in 5:
			await process_frame
		await RenderingServer.frame_post_draw
		var t0 := Time.get_ticks_usec()
		var n := 12
		for _i in n:
			await process_frame
			await RenderingServer.frame_post_draw
		var ms := float(Time.get_ticks_usec() - t0) / 1000.0 / float(n)
		print("R2SHOTS TIME mode=", mode, " ms_per_frame=", ms)
		seams["frame_ms_mode%d" % mode] = ms
	var f := FileAccess.open(out_dir.path_join("seams%s.json" % tag), FileAccess.WRITE)
	f.store_string(JSON.stringify(seams, "  "))
	f.close()


## Mode 0, the negative control for the seam test: put round 1's look back (a material per surface with its own pattern scale,
## object space, one seed per surface), using the saved round-1 materials in wk_vroom/backup_r1.
func _emulate_round1() -> void:
	var seeds := {"GlassWallEast": 23.0, "GlassWallWest": 71.0, "GlassFloor": 137.0, "GlassCeiling": 311.0, "GlassStep": 457.0}
	var mats := {"GlassWallEast": "wall", "GlassWallWest": "wall", "GlassFloor": "floor", "GlassCeiling": "ceiling", "GlassStep": "step"}
	for nm: String in seeds:
		var mi := room.find_child(nm, true, false) as MeshInstance3D
		var rm := (load("/home/claude/w/wk_vroom/backup_r1/materials/void_room_%s.tres" % mats[nm]) as ShaderMaterial).duplicate() as ShaderMaterial
		if tag.contains("old"):   # the timing control: round 1's shader file itself (before any room mode)
			rm.shader = load("/home/claude/w/wk_vroom/backup_r1/void_glass.gdshader") as Shader
		mi.material_override = rm
		mi.set_instance_shader_parameter(&"seed", seeds[nm])
		mi.set_instance_shader_parameter(&"vortex_centre", mi.get_aabb().get_center())


const PURE_SKY := ["floor_lattice", "room_parallax", "core_amount", "dust_amount", "scuff_amount", "rim_glow", "reflection"]   ## set to 0: only the sky itself is left


func _sphere_reference() -> MeshInstance3D:
	var m := (room.call("room_material") as ShaderMaterial).duplicate() as ShaderMaterial
	for k: String in PURE_SKY:
		m.set_shader_parameter(StringName(k), 0.0)
	# an inside-out sphere (triangles wound to face the centre, normals pointing at it)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := 32
	var segs := 64
	var rad := 30.0
	for i in rings:
		for j in segs:
			var pts: Array[Vector3] = []
			for k: Vector2i in [Vector2i(i, j), Vector2i(i + 1, j), Vector2i(i + 1, j + 1), Vector2i(i, j + 1)]:
				var th := PI * float(k.x) / float(rings)
				var ph := TAU * float(k.y) / float(segs)
				pts.append(Vector3(sin(th) * cos(ph), cos(th), sin(th) * sin(ph)) * rad)
			for tri: Array in [[0, 2, 1], [0, 3, 2]]:
				for idx: int in tri:
					st.set_normal(-pts[idx].normalized())
					st.add_vertex(pts[idx])
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	mi.name = "ReferenceSphere"
	room.add_child(mi)
	mi.global_position = Vector3(5.0, 1.7, 5.0)
	return mi


func _set_hall_visible(v: bool, keep: Node) -> void:
	for n: Node in room.find_children("*", "MeshInstance3D", true, false):
		if n != keep:
			(n as MeshInstance3D).visible = v


func _corner(shot_name: String, from: Vector3, at: Vector3) -> void:
	_look(from, at)
	await _shot(shot_name)
	var p := cam.unproject_position(at)
	var vp := root.get_visible_rect().size
	seams[shot_name] = {"x": p.x, "y": p.y, "nx": p.x / vp.x, "ny": p.y / vp.y, "from": [from.x, from.y, from.z], "at": [at.x, at.y, at.z]}


func _hub() -> void:
	var hub := (load("res://scenes/hub/hub_main.tscn") as PackedScene).instantiate() as Node3D
	hub.set_meta(&"flora_density", 0.2)   # software rendering: every frame of the whole hub is slow
	root.add_child(hub)
	current_scene = hub
	_clean(hub)
	for _i in 20:
		await process_frame
	var door := get_first_node_in_group(&"void_door") as Node3D
	var p := door.global_position
	var front := door.global_transform.basis.z
	var pl := hub.get_node("Player") as Node3D
	pl.global_position = p + front * 9.0 + door.global_transform.basis.x * 4.0
	_look(p + front * 7.5 + Vector3(2.0, 1.8, 0.0), p + Vector3(0, 2.4, 0))
	await _shot("r2_hub_door")
	var dn := hub.get_node_or_null(^"Sky/DayNight")
	if dn:
		dn.call("snap_to", 1.0)
	for _i in 5:
		await process_frame
	_look(p + front * 6.0 + Vector3(1.5, 1.7, 0.0), p + Vector3(0, 2.4, 0))
	await _shot("r2_hub_door_night")
	pl.global_position = p + front * 1.4
	for _i in 8:
		await process_frame
	_look(p + front * 3.6 + Vector3(0.8, 1.6, 0.0), p + Vector3(0, 2.4, 0))
	await _shot("r2_hub_door_close")


func _shot(shot_name: String) -> void:
	for _i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png(out_dir.path_join(shot_name + tag + ".png"))
	print("R2SHOTS saved ", shot_name)
