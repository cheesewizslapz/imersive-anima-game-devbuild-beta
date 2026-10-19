extends Node3D
## Guard stance shots (build lead, Oct 15 overnight): Warrior Orange's combat_idle (from wo_anims_extra.glb) in the
## game engine, front and three-quarter, at two points of the breath; checks the clip exists, loops and moves the
## hands. captures/guard/guard_log.txt (GD lines).
const REC := "res://data/characters/warrior_orange.json"
const OUT := "res://captures/guard"
var lines: PackedStringArray = []

func _ready() -> void:
	_run.call_deferred()

func _say(t: String) -> void:
	print(t)
	lines.append(t)

func _frames(n: int) -> void:
	for i: int in n:
		await get_tree().process_frame

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.16, 0.14, 0.24)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.7, 0.7, 0.78)
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 30, 0)
	add_child(sun)
	var cam := Camera3D.new()
	cam.fov = 40
	add_child(cam)
	cam.current = true
	var rec: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(REC))
	var av := Node3D.new()
	av.set_script(load("res://scripts/avatar/avatar.gd"))
	add_child(av)
	av.call("build", rec)
	await _frames(3)
	var has := bool(av.call("has_clip", "combat_idle"))
	_say("GD has combat_idle %s" % str(has))
	if not has:
		_end()
		return
	var ap: AnimationPlayer = av.get("anim")
	var full := str((av.get("_clip_of") as Dictionary)["combat_idle"])
	_say("GD clip %s length %.2f loop %d" % [full, ap.get_animation(full).length, ap.get_animation(full).loop_mode])
	for cn: String in ["combat_idle", "twin_fang"]:
		var an: Animation = ap.get_animation(str((av.get("_clip_of") as Dictionary)[cn]))
		var ps: Array = []
		for t: int in mini(an.get_track_count(), 4):
			ps.append(str(an.track_get_path(t)) + " type %d" % an.track_get_type(t))
		_say("GD tracks %s (%d): %s" % [cn, an.get_track_count(), str(ps)])
	_say("GD skeleton path from model: %s" % str((av.get("model") as Node).get_path_to(av.get("skeleton"))))
	av.call("_play_loop", "combat_idle", 0.0, 1.0)
	var sk: Skeleton3D = av.get("skeleton")
	await _frames(5)
	var h0 := (sk.global_transform * sk.get_bone_global_pose(sk.find_bone("RightHand"))).origin
	_say("GD right hand at %s, left hand at %s" % [str(h0), str((sk.global_transform * sk.get_bone_global_pose(sk.find_bone("LeftHand"))).origin)])
	var i := 0
	for d: Vector3 in [Vector3(0, 1.1, -3.2), Vector3(2.3, 1.2, -2.3), Vector3(-2.3, 1.2, -2.3)]:
		cam.global_position = d
		cam.look_at(Vector3(0, 0.95, 0), Vector3.UP)
		await _frames(4)
		get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("%s/guard_%d.png" % [OUT, i]))
		i += 1
	for ps2: Node in av.find_children("pommel_sway", "", true, false):
		(ps2 as Node3D).visible = false
	cam.global_position = Vector3(0, 1.1, -3.2)
	cam.look_at(Vector3(0, 0.95, 0), Vector3.UP)
	await _frames(4)
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("%s/guard_nosway.png" % OUT))
	var unsk: Array = []
	for mi2: Node in av.find_children("*", "MeshInstance3D", true, false):
		var m4 := mi2 as MeshInstance3D
		if m4.is_visible_in_tree() and m4.mesh:
			var gb := m4.global_transform * m4.get_aabb()
			if gb.get_center().distance_to(Vector3(0, 1.0, 0)) > 0.0 and (gb.get_center().x < -0.45 or gb.get_center().x > 0.6):
				unsk.append("%s c%s s%s" % [m4.name, str(gb.get_center().snapped(Vector3.ONE * 0.01)), str(gb.size.snapped(Vector3.ONE * 0.01))])
	_say("GD far meshes %s" % str(unsk))
	# which mesh draws the light sticks beside him? (count light-grey pixels in their box with each mesh hidden)
	var box := Rect2i(1100, 360, 150, 170)
	var base_n := _light_px(box)
	_say("GD stick pixels with everything shown: %d" % base_n)
	for mi3: Node in (av.get("model") as Node).find_children("*", "MeshInstance3D", true, false):
		var m5 := mi3 as MeshInstance3D
		if not m5.is_visible_in_tree():
			continue
		m5.visible = false
		await _frames(2)
		var n5 := _light_px(box)
		m5.visible = true
		if n5 < base_n * 0.5:
			_say("GD hiding %s drops them to %d" % [m5.name, n5])
	await get_tree().create_timer(1.0).timeout
	var h1 := (sk.global_transform * sk.get_bone_global_pose(sk.find_bone("RightHand"))).origin
	for mi: Node in av.find_children("*", "MeshInstance3D", true, false):
		var m3 := mi as MeshInstance3D
		if m3.skin == null and m3.is_visible_in_tree():
			_say("GD mesh %s at %s parent %s" % [str(av.get_path_to(m3)), str(m3.global_position.snapped(Vector3.ONE * 0.01)), m3.get_parent().name])
	_say("GD breath moved the right hand %.4f m in 1 s; still playing %s" % [h0.distance_to(h1), str(ap.is_playing())])
	if bool(av.call("has_clip", "smoke_step")):
		var sm := str((av.get("_clip_of") as Dictionary)["smoke_step"])
		cam.global_position = Vector3(-3.4, 1.2, -0.6)
		cam.look_at(Vector3(0, 0.8, 0), Vector3.UP)
		ap.play(StringName(sm))
		ap.seek(0.18, true)
		ap.pause()
		await _frames(3)
		get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("%s/smoke_step.png" % OUT))
	if bool(av.call("has_clip", "phoenix_rise")):
		var ph := str((av.get("_clip_of") as Dictionary)["phoenix_rise"])
		var pa: Animation = ap.get_animation(ph)
		_say("GD phoenix %s length %.2f tracks %d first %s" % [ph, pa.length, pa.get_track_count(), str(pa.track_get_path(0))])
		cam.global_position = Vector3(-1.4, 1.4, -3.4)
		cam.look_at(Vector3(0, 1.1, 0), Vector3.UP)
		for t: float in [0.0, 0.2, 0.4, 0.8]:
			ap.play(StringName(ph))
			ap.seek(t, true)
			ap.pause()
			await _frames(3)
			get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("%s/phoenix_%02d.png" % [OUT, int(t * 10.0)]))
	if bool(av.call("has_clip", "chiburi")):
		var fl := str((av.get("_clip_of") as Dictionary)["chiburi"])
		_say("GD chiburi %s length %.2f" % [fl, ap.get_animation(fl).length])
		cam.global_position = Vector3(-1.2, 1.2, -3.0)
		cam.look_at(Vector3(0, 0.95, 0), Vector3.UP)
		for t: float in [0.0, 0.36, 0.56, 1.0, 1.45]:
			ap.play(StringName(fl))
			ap.seek(t, true)
			ap.pause()
			await _frames(3)
			get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("%s/chiburi_%02d.png" % [OUT, int(t * 10.0)]))
	_end()

func _light_px(r: Rect2i) -> int:
	var img := get_viewport().get_texture().get_image()
	var n := 0
	for y: int in range(r.position.y, r.end.y, 2):
		for x: int in range(r.position.x, r.end.x, 2):
			var c := img.get_pixel(x, y)
			if c.r > 0.55 and c.g > 0.55 and c.b > 0.5:
				n += 1
	return n


func _end() -> void:
	var f := FileAccess.open(OUT + "/guard_log.txt", FileAccess.WRITE)
	f.store_string("\n".join(lines) + "\nGD DONE\n")
	f.close()
	get_tree().quit()
