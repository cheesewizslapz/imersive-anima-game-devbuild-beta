extends SceneTree
const OUT := "C:/LocalStudio/GameEngine/_terrain_work/codex-tree-check/"
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("IDLE %s %s" % ["PASS" if ok else "FAIL", label])
	if not ok: failures += 1

func shot(label: String) -> void:
	if not OS.get_cmdline_user_args().has("--shots"): return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT + label + ".png")

func run() -> void:
	check(OS.get_user_data_dir().contains("codex-tree-check"), "isolated saves")
	if failures:
		quit(1)
		return
	root.get_node("SaveManager").set("autosave_enabled", false)
	root.get_node("SaveMirror").set("folder_override", OUT + "mirror-test/")
	root.get_node("SettingsRegistry").call("set_value", "save_mirror", false)
	var stage := Node3D.new()
	root.add_child(stage)
	current_scene = stage
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color(0.09, 0.11, 0.15)
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color.WHITE
	world.environment.ambient_light_energy = 0.65
	stage.add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, -25, 0)
	sun.light_energy = 1.1
	stage.add_child(sun)
	var cam := Camera3D.new()
	stage.add_child(cam)
	cam.position = Vector3(2.6, 1.6, -4)
	cam.look_at(Vector3(0, 0.95, 0))
	cam.current = true
	var avatar: Variant = load("res://scripts/avatar/avatar.gd").new()
	stage.add_child(avatar)
	var rec: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters/warrior_orange.json"))
	avatar.build(rec)
	for i in 100:
		avatar.set_motion(Vector2.ZERO, true, 1.0 / 60.0)
		await process_frame
	check(avatar.anim.current_animation == "ual1/Idle", "drawn weapons use the earlier relaxed idle")
	check(avatar.weapons.size() == 2, "both original swords remain equipped")
	await shot("warrior-relaxed-idle")
	var arm_index := -1
	for i: int in avatar.skeleton.get_bone_count():
		var bone_name: String = avatar.skeleton.get_bone_name(i).to_lower()
		if "upperarm" in bone_name or "upper_arm" in bone_name or "leftarm" in bone_name:
			arm_index = i
			break
	check(arm_index >= 0, "avatar has an upper arm for the transition check")
	if arm_index < 0:
		quit(1)
		return
	var before: Quaternion = avatar.skeleton.get_bone_pose_rotation(arm_index)
	avatar.play_action("Sword_Regular_A", 1.0, 0.4)
	var after: Quaternion = avatar.skeleton.get_bone_pose_rotation(arm_index)
	check(before.is_equal_approx(after), "starting an action preserves the outgoing arm pose until the animation tick")
	avatar.stop_action()
	avatar.play_action("combat_idle", 1.0, 1.0)
	for i in 30:
		avatar.set_motion(Vector2.ZERO, true, 1.0 / 60.0)
		await process_frame
	check(avatar.anim.current_animation == "own/x_combat_idle", "explicit combat pose remains available")
	await shot("warrior-guard-comparison")
	avatar.play_action("Sword_Block", 1.0, 0.0, 0.12, 0.45)
	for i in 100:
		avatar.set_motion(Vector2.ZERO, true, 1.0 / 60.0)
		await physics_frame
	print("IDLE guard time=", avatar.anim.current_animation_position, " speed=", avatar.anim.speed_scale)
	check(absf(avatar.anim.current_animation_position - 0.45) < 0.003 and avatar.anim.speed_scale == 0.0, "guard eases to its exact held frame")
	avatar.stop_action()
	avatar.play_action("Sword_Regular_A", 1.0, 0.4)
	for i in 70:
		avatar.set_motion(Vector2.ZERO, true, 1.0 / 60.0)
		await process_frame
	check(avatar.state == "idle" and avatar.anim.current_animation == "ual1/Idle", "attack settles back into relaxed idle")
	await shot("warrior-after-attack")
	avatar.set_stowed(true)
	avatar.set_motion(Vector2.ZERO, true, 1.0 / 60.0)
	check(avatar.anim.current_animation == "ual1/Idle", "sheathed weapons retain relaxed idle")
	print("IDLE RESULT ", "PASS" if failures == 0 else "FAIL", " failures=", failures)
	stage.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
