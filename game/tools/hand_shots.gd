extends SceneTree
## Close-ups of the right hand and its weapon at idle, walk and attack, per body (charpolish, Oct 12, 2026).
##   xvfb-run -a godot --rendering-driver vulkan --resolution 480x360 --path <proj> --script res://tools/hand_shots.gd -- --out=<dir> [--bodies=a,b] [--gear=main_hand:w_gorran_maul] [--views=front,side]
var out := "user://hand_shots"
var bodies: PackedStringArray = ["korvax", "gorran", "korvax_card", "gorran_card", "s09_drak", "s19_valka"]
var views: PackedStringArray = ["front", "side"]
var gear := ""
var poses: PackedStringArray = ["idle", "walk", "attack", "attack2", "heavy"]
var dist := 1.0
var no_weapon := false
var no_springs := false
func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.trim_prefix("--out=")
		elif a.begins_with("--bodies="): bodies = a.trim_prefix("--bodies=").split(",")
		elif a.begins_with("--views="): views = a.trim_prefix("--views=").split(",")
		elif a.begins_with("--poses="): poses = a.trim_prefix("--poses=").split(",")
		elif a.begins_with("--dist="): dist = float(a.trim_prefix("--dist="))
		elif a == "--noweapon": no_weapon = true
		elif a == "--nosprings": no_springs = true
		elif a.begins_with("--gear="): gear = a.trim_prefix("--gear=")
	_run.call_deferred()
func _run() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute(out)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.55, 0.7, 0.85)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.8, 0.8, 0.8)
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, -30, 0)
	root.add_child(sun)
	var cam := Camera3D.new()
	cam.fov = 30
	cam.cull_mask = 0xFFFFF
	root.add_child(cam)
	cam.current = true
	for id: String in bodies:
		var rec: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters/%s.json" % id))
		var av := Node3D.new()
		av.set_script(load("res://scripts/avatar/avatar.gd"))
		root.add_child(av)
		av.build(rec)
		if no_springs and av.springs:
			av.springs.active = false
		if no_weapon:
			av.call("set_hand_weapon", "right", {})
			for g: Node3D in av.weapons.duplicate():
				g.get_parent().visible = false
		av.set_physics_process(false)
		av.set_process(false)
		if gear != "":
			var p := gear.split(":")
			var g: Dictionary = {p[0]: p[1]}
			load("res://scripts/character/gear.gd").apply(av, g)
		for pose: Array in [["idle", "Idle", 0.5], ["walk", "Walk", 0.35], ["attack", "Sword_Regular_A", 0.3], ["attack2", "Sword_Regular_A", 0.55], ["heavy", "Sword_Regular_C", 0.5]]:
			if not poses.has(str(pose[0])):
				continue
			var clip := str(pose[1])
			if not av._clip_of.has(clip):
				continue
			var full: String = av._clip_of[clip]
			av.anim.play(StringName(full))
			av.anim.seek(float(pose[2]) * av.anim.get_animation(StringName(full)).length, true)
			av.anim.pause()
			await process_frame
			await process_frame
			var sk: Skeleton3D = av.skeleton
			var hb: String = av.find_hand_bone("RightHand")
			var hp := sk.global_transform * sk.get_bone_global_pose(sk.find_bone(hb)).origin
			var d := float(rec.get("height_m", 1.8)) * dist
			for v: String in views:
				var dir := Vector3(0.6, 0.25, -0.75).normalized() if v == "front" else (Vector3(1, 0.2, 0) if v == "side" else Vector3(0.0, 0.3, -1.0).normalized())
				cam.global_position = hp + dir * d
				cam.look_at(hp, Vector3.UP)
				await RenderingServer.frame_post_draw
				await process_frame
				await RenderingServer.frame_post_draw
				var img := root.get_texture().get_image()
				var fn := out.path_join("%s_%s_%s.png" % [id, pose[0], v])
				img.save_png(fn)
				print("SHOT ", fn)
		av.queue_free()
		await process_frame
	quit(0)
