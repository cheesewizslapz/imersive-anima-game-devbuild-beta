extends SceneTree
## Staged inspection images; this is not route or human-play evidence.
const Lib = preload("res://tests/opening_test_lib.gd")
const Capture = preload("res://tests/capture_lib.gd")
var lib
var camera: Camera3D
var out := "res://evidence/inn_review"

func _initialize() -> void:
	_run.call_deferred()

func _shot(name_: String, eye: Vector3, target: Vector3) -> void:
	camera.global_position = eye
	camera.look_at(target, Vector3.UP)
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(out.path_join(name_ + ".png")))

func _run() -> void:
	lib = Lib.new(self, "INN_REVIEW")
	if not await lib.load_scene():
		print("INN_REVIEW RESULT FAIL"); quit(1); return
	await lib.choose_origin_first()
	lib.op.set_process(false)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	for label in root.find_children("*", "Label3D", true, false): label.visible = false
	for layer in root.find_children("*", "CanvasLayer", true, false): layer.visible = false
	for marker in lib.op.get("markers"): marker.visible = false
	var p: Node3D = lib.player()
	p.set_physics_process(false)
	p.visible = false
	camera = Camera3D.new(); camera.fov = 65.0; camera.near = 0.05; root.add_child(camera); camera.current = true
	var site: Vector3 = lib.pos("SITE_OPEN_INN")
	await _shot("street", site + Vector3(-12, 3.8, 7.3), site + Vector3(-0.5, 3.2, 0))
	await _shot("door_steps", site + Vector3(-8.0, 1.8, -0.15), site + Vector3(-4.4, 1.25, -0.15))
	await _shot("common_room", site + Vector3(-2.9, 2.1, -2.8), site + Vector3(1.8, 1.5, 1.2))
	await _shot("common_room_bar", site + Vector3(-1.6, 2.1, -4.8), site + Vector3(2.9, 1.5, -2.0))
	await _shot("hearth", site + Vector3(1.55, 1.75, 0.85), site + Vector3(1.55, 1.30, 4.1))
	await _shot("stairs", site + Vector3(-3.0, 2.0, 2.3), site + Vector3(-1.5, 2.4, 5.05))
	await _shot("bed", site + Vector3(-0.3, 4.8, 0.9), site + Vector3(-3.0, 3.35, 2.0))
	# Exercise the actual conversation camera, not the review camera.
	camera.current = false
	p.visible = true
	p.get("camera").current = true
	var dialogue: Node = lib.dialogue()
	if bool(dialogue.call("busy")): dialogue.call("close")
	p.global_position = site + Vector3(-1.8, 0.54, 0.0)
	p.set("yaw", -PI / 2.0)
	p.get("visual").rotation.y = PI / 2.0
	var dena: Node3D = lib.scene.get_node("OpeningMQ02").get("npcs")["OPEN_DENA"]
	var dena_body: Node3D = dena.get("body")
	var dena_direction := p.global_position - dena.global_position
	dena_body.global_rotation.y = atan2(dena_direction.x, dena_direction.z)
	dialogue.call("bark", "NPC323", "Welcome.")
	p.call("_shoulder_camera")
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(out.path_join("dena_dialogue.png")))
	var cam: Camera3D = p.get("camera")
	var pt := cam.unproject_position(dena.global_position + Vector3(0, 1.25, 0))
	var viewport := root.get_visible_rect().size
	print("INN_REVIEW Dena screen=", pt / viewport, " behind=", cam.is_position_behind(dena.global_position + Vector3(0, 1.25, 0)))
	var ok := pt.x >= viewport.x / 3.0 and pt.x <= viewport.x * 2.0 / 3.0 and not cam.is_position_behind(dena.global_position + Vector3(0, 1.25, 0))
	var cap = Capture.new()
	var dena_visibility: Dictionary = await cap.visible_fraction(self, cam, [dena_body])
	print("INN_REVIEW Dena visibility=", dena_visibility)
	ok = ok and float(dena_visibility.fraction) >= 0.85
	for role in ["ROLE_PARENT_A", "ROLE_PARENT_B", "ROLE_BROTHER", "ROLE_SISTER"]:
		dialogue.call("close")
		var family: Node3D = lib.op.get("npcs")[role]
		p.global_position = family.global_position + Vector3(0, 0, 1.6)
		p.set("yaw", 0.0)
		p.get("visual").rotation.y = PI
		var family_body: Node3D = family.get("body")
		var family_direction := p.global_position - family.global_position
		family_body.global_rotation.y = atan2(family_direction.x, family_direction.z)
		dialogue.call("bark", role, "Good morning.")
		p.call("_shoulder_camera")
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path(out.path_join("family_" + role.to_lower() + ".png")))
		pt = cam.unproject_position(family.global_position + Vector3(0, 1.25, 0))
		var family_visibility: Dictionary = await cap.visible_fraction(self, cam, [family_body])
		print("INN_REVIEW ", role, " screen=", pt / viewport, " visibility=", family_visibility)
		ok = ok and pt.x >= viewport.x / 3.0 and pt.x <= viewport.x * 2.0 / 3.0 and not cam.is_position_behind(family.global_position + Vector3(0, 1.25, 0)) and float(family_visibility.fraction) >= 0.85
	print("INN_REVIEW RESULT ", "PASS" if ok else "FAIL")
	quit(0 if ok else 1)
