extends SceneTree
## Renders range-of-motion frames of a mannequin variant IN GODOT (not Blender), for judging deformation in our engine.
## Run through tests/run_suite.py (job "rom_capture_<variant>", NOT headless: it needs a real renderer).
## User args: -- <res:// glb> <res:// frames.json> <res:// output dir> <tag>
## Pose timing: keys are CONSTANT (verified at bake time), one pose every 10 frames; we sample at (frame + 4) / fps.
## Every captured pose is CHECKED against Blender: bone-to-child directions exported with the bake must match within 5 deg,
## otherwise the job FAILS (council 2026-10-28: an unchecked capture showed the wrong poses). Prints CAPTURE RESULT PASS|FAIL.
const POSES := ["arm_behind_head_l", "arm_overhead_l", "arm_across_l", "shrug_l", "deep_squat", "twist", "thigh_lift_l"]
func _initialize() -> void:_run.call_deferred()
func _find(n: Node, cls: String) -> Array:
	var out := []
	if n.is_class(cls):out.append(n)
	for c in n.get_children():out.append_array(_find(c, cls))
	return out
func _run() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() < 4:
		print("CAPTURE RESULT FAIL (args: glb frames.json outdir tag)");quit(1);return
	var glb: String = a[0]
	var meta = JSON.parse_string(FileAccess.get_file_as_string(a[1]))
	if meta == null:
		print("CAPTURE RESULT FAIL (frames json)");quit(1);return
	var outdir: String = ProjectSettings.globalize_path(a[2])
	var tag: String = a[3]
	root.size = Vector2i(640, 640)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.05, 0.055, 0.06)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.55, 0.57, 0.6)
	e.ambient_light_energy = 0.6
	env.environment = e
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 35, 0)
	sun.light_energy = 1.3
	sun.shadow_enabled = true
	root.add_child(sun)
	var packed: PackedScene = load(glb)
	if packed == null:
		print("CAPTURE RESULT FAIL (no ", glb, ")");quit(1);return
	var inst := packed.instantiate()
	root.add_child(inst)
	var ap: AnimationPlayer = _find(inst, "AnimationPlayer")[0]
	var skel: Skeleton3D = _find(inst, "Skeleton3D")[0]
	var cam := Camera3D.new()
	cam.fov = 40
	root.add_child(cam)
	cam.current = true
	ap.play("ROM_Test")
	ap.pause()
	var fps: float = meta["fps"]
	var saved := 0
	var bad := PackedStringArray()
	for p in POSES:
		var f: float = meta["frames"][p]
		ap.seek((f + 4.0) / fps, true)
		await process_frame
		for key in meta["probe_dirs_godot_axes"][p]:
			var parts: PackedStringArray = String(key).split(">")
			var g0 := (skel.global_transform * skel.get_bone_global_pose(skel.find_bone(parts[0]))).origin
			var g1 := (skel.global_transform * skel.get_bone_global_pose(skel.find_bone(parts[1]))).origin
			var want_a: Array = meta["probe_dirs_godot_axes"][p][key]
			var want := Vector3(want_a[0], want_a[1], want_a[2])
			var deg := rad_to_deg((g1 - g0).normalized().angle_to(want))
			if deg > 5.0:bad.append("%s %s off by %.1f deg" % [p, key, deg])
		var bn := "upperarm_l"
		if p == "deep_squat":bn = "thigh_l"
		elif p == "thigh_lift_l":bn = "calf_l"
		elif p == "twist":bn = "spine_02"
		var bi := skel.find_bone(bn)
		var target: Vector3 = (skel.global_transform * skel.get_bone_global_pose(bi)).origin
		# character faces +Z in Godot; view from front-left, slightly above
		cam.global_position = target + Vector3(0.55, 0.25, 0.75) * (1.6 if p in ["deep_squat", "twist"] else 1.0)
		cam.look_at(target, Vector3.UP)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		if img and img.save_png(outdir.path_join("godot_%s_%s.png" % [tag, p])) == OK:saved += 1
	print("CAPTURE saved=", saved, " of ", POSES.size(), " pose mismatches=", bad.size(), " ", bad)
	var ok := saved == POSES.size() and bad.is_empty()
	print("CAPTURE RESULT ", "PASS" if ok else "FAIL")
	quit(0 if ok else 1)
