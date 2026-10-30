extends SceneTree
## Capture (2026-10-29, CMU mocap jump for Tyler: "not natural enough, maybe just download an animation").
## Loads a retargeted CMU clip (assets/character/mocap/cmu_<trial>.glb, imported with cmu_bone_map.tres to Godot's
## humanoid profile), copies its animation onto the game body (standin_body.glb, same profile) and renders a side-view
## strip at the given times. Prints the clip facts and MOCAP RESULT PASS. Args after "--": <trial> <t1,t2,...>

static func copy_to_body(src: Animation, body: Node3D, rig: Skeleton3D) -> Animation:
	var a := src.duplicate(true) as Animation
	var skel_path := String(body.get_path_to(rig))
	for i: int in a.get_track_count():
		var p := a.track_get_path(i)
		if p.get_subname_count() > 0:
			a.track_set_path(i, NodePath(skel_path + ":" + String(p.get_subname(0))))
	return a


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var trial := args[0] if args.size() > 0 else "13_39"
	var times: Array = (args[1] if args.size() > 1 else "0.8,1.2,1.4,1.5,1.6,1.7,1.85,2.1").split(",")
	var src_scene: Node = load("res://assets/character/mocap/cmu_%s.glb" % trial).instantiate()
	var src_ap: AnimationPlayer = src_scene.find_children("*", "AnimationPlayer", true, false)[0]
	var names := src_ap.get_animation_list()
	var src_anim := src_ap.get_animation(names[0])
	print("MOCAP clip %s animations=%s length=%.2fs tracks=%d first_track=%s" % [trial, str(names), src_anim.length, src_anim.get_track_count(), str(src_anim.track_get_path(0))])
	var vp := SubViewport.new()
	vp.size = Vector2i(400, 600)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.own_world_3d = true
	root.add_child(vp)
	var world := Node3D.new()
	vp.add_child(world)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.55, 0.6, 0.62)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.6, 0.6, 0.6)
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 30, 0)
	world.add_child(sun)
	var floor_mesh := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(8, 8)
	floor_mesh.mesh = pm
	world.add_child(floor_mesh)
	var body: Node3D = load("res://assets/character/standin_body.glb").instantiate()
	world.add_child(body)
	var rig: Skeleton3D = body.find_children("*", "Skeleton3D", true, false)[0]
	var ap := AnimationPlayer.new()
	body.add_child(ap)
	ap.root_node = ap.get_path_to(body)
	var lib := AnimationLibrary.new()
	lib.add_animation("jump", copy_to_body(src_anim, body, rig))
	ap.add_animation_library("mocap", lib)
	var cam := Camera3D.new()
	cam.fov = 30
	world.add_child(cam)
	cam.position = Vector3(4.0, 1.2, 0.0)
	cam.look_at(Vector3(0, 1.1, 0))
	cam.current = true
	await process_frame
	var cell := vp.size
	var sheet := Image.create(cell.x * times.size(), cell.y, false, Image.FORMAT_RGBA8)
	ap.play("mocap/jump")
	for i: int in times.size():
		ap.seek(float(times[i]), true)
		ap.pause()
		var hips := rig.find_bone("Hips")
		var hy := (rig.global_transform * rig.get_bone_global_pose(hips).origin).y
		for k: int in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		var img := vp.get_texture().get_image()
		img.convert(Image.FORMAT_RGBA8)
		sheet.blit_rect(img, Rect2i(Vector2i.ZERO, cell), Vector2i(i * cell.x, 0))
		print("MOCAP t=%.2f hips_y=%.2f" % [float(times[i]), hy])
	sheet.save_png(ProjectSettings.globalize_path("res://evidence/mocap_%s.png" % trial))
	print("MOCAP RESULT PASS")
	quit(0)
