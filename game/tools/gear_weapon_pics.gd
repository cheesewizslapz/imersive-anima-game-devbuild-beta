extends SceneTree
## Slot pictures for the gear pieces that have a 3D file (charscreen, Oct 12, 2026): each item's model rendered on a
## clear background to its "picture" path (256 px), so the paper doll shows them like the sheet pieces.
##   xvfb-run -a godot --rendering-driver vulkan --resolution 256x256 --path <proj> --script res://tools/gear_weapon_pics.gd
const Gear := preload("res://scripts/character/gear.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(256, 256)
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 30, 0)
	vp.add_child(sun)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_CLEAR_COLOR
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.7, 0.72, 0.78)
	vp.add_child(env)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	vp.add_child(cam)
	var n := 0
	for id: String in Gear.items():
		if not Gear.has_3d(id):
			continue
		var it := Gear.item(id)
		var m := (load(str(it["model"])) as PackedScene).instantiate() as Node3D
		m.rotation_degrees = Vector3(0, -90, -35)   # blade side on, tilted like a held weapon
		vp.add_child(m)
		await process_frame
		var box := AABB()
		var first := true
		for v: Node in m.find_children("*", "VisualInstance3D", true, false):
			var b := (v as VisualInstance3D).global_transform * (v as VisualInstance3D).get_aabb()
			box = b if first else box.merge(b)
			first = false
		var mid := box.get_center()
		cam.size = maxf(box.size.x, box.size.y) * 1.12
		cam.position = mid + Vector3(0, 0, 10)
		cam.look_at(mid)
		for _i in 4:
			await process_frame
		await RenderingServer.frame_post_draw
		var img := vp.get_texture().get_image()
		img.save_png(ProjectSettings.globalize_path(str(it["picture"])))
		print("WEAPONPIC ", it["picture"])
		m.queue_free()
		n += 1
	print("WEAPONPICS %d" % n)
	quit(0)
