extends SceneTree
## Capture (2026-10-29): the Oct 8-9 P0 code walk (scripts/p0_body_modifier.gd) on the game body, side view.
## Frames: standing, 4 walk moments at 4.2 m/s, 2 run moments at 6.5 m/s, in the air. evidence/p0_body.png.
## Checks by eye: legs swing forward/back (not sideways), knees bend backward, arms swing opposite the legs.

func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(360, 560)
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
	var body: Node3D = load("res://assets/character/standin_body.glb").instantiate()
	world.add_child(body)
	var rig: Skeleton3D = body.find_children("*", "Skeleton3D", true, false)[0]
	var ap := AnimationPlayer.new()
	body.add_child(ap)
	ap.root_node = ap.get_path_to(body)
	ap.add_animation_library("ual1", load("res://assets/character/ual1_lib.res").duplicate(true))
	ap.play("ual1/Idle")
	ap.seek(0.0, true)
	ap.speed_scale = 0.0
	var mod: SkeletonModifier3D = load("res://scripts/p0_body_modifier.gd").new()
	rig.add_child(mod)
	var cam := Camera3D.new()
	cam.fov = 32
	world.add_child(cam)
	cam.position = Vector3(4.2, 1.0, 0.0)   # the body faces +z: screen-left is its front
	cam.look_at(Vector3(0, 0.95, 0))
	cam.current = true
	var plan := [["stand", Vector2.ZERO, true, 0.6], ["walk a", Vector2(0, 4.2), true, 1.2], ["walk b", Vector2(0, 4.2), true, 0.18],
		["walk c", Vector2(0, 4.2), true, 0.18], ["walk d", Vector2(0, 4.2), true, 0.18], ["run a", Vector2(0, 6.5), true, 0.8],
		["run b", Vector2(0, 6.5), true, 0.15], ["air", Vector2(0, 4.2), false, 0.6]]
	var sheet := Image.create(vp.size.x * plan.size(), vp.size.y, false, Image.FORMAT_RGBA8)
	for i: int in plan.size():
		var step: Array = plan[i]
		mod.call("set_motion", step[1], step[2])
		var t := Time.get_ticks_msec() + int(float(step[3]) * 1000)
		while Time.get_ticks_msec() < t:
			await process_frame
		await RenderingServer.frame_post_draw
		var img := vp.get_texture().get_image()
		img.convert(Image.FORMAT_RGBA8)
		sheet.blit_rect(img, Rect2i(Vector2i.ZERO, vp.size), Vector2i(i * vp.size.x, 0))
		print("P0BODY %d %s" % [i, step[0]])
	sheet.save_png(ProjectSettings.globalize_path("res://evidence/p0_body.png"))
	print("P0BODY RESULT PASS")
	quit(0)
