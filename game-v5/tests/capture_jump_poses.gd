extends SceneTree
## Capture (2026-10-29, Tyler: "the jumping feels off and he looks like spider man when he jumps"). Renders the jump
## poses side by side on the game body: the clips in play now (ual1 library: Jump_Start, Jump, Jump_Land) and the
## alternatives inside mannequin_grey.glb (Jump_Start, Jump_Loop, Jump_Land, NinjaJump_*). One contact sheet:
## evidence/jump_poses.png. Prints JUMPCAP RESULT PASS.

const POSES := [
	["Jump_Start @0.00", "ual1", "ual1/Jump_Start", 0.00],
	["Jump_Start @0.20", "ual1", "ual1/Jump_Start", 0.20],
	["Jump_Start @0.40", "ual1", "ual1/Jump_Start", 0.40],
	["Jump_Start @0.55", "ual1", "ual1/Jump_Start", 0.55],
	["Jump_Start @0.70", "ual1", "ual1/Jump_Start", 0.70],
	["Jump_Start @0.85", "ual1", "ual1/Jump_Start", 0.85],
	["Jump_Start @1.00", "ual1", "ual1/Jump_Start", 1.00],
	["Jump_Start @1.20", "ual1", "ual1/Jump_Start", 1.20],
	["Jump_Land @0.00", "ual1", "ual1/Jump_Land", 0.00],
	["Jump_Land @0.10", "ual1", "ual1/Jump_Land", 0.10],
	["Jump_Land @0.20", "ual1", "ual1/Jump_Land", 0.20],
	["Jump_Land @0.35", "ual1", "ual1/Jump_Land", 0.35],
	["Jump_Land @0.50", "ual1", "ual1/Jump_Land", 0.50],
	["Jump_Land @0.70", "ual1", "ual1/Jump_Land", 0.70],
	["Jump_Land @0.90", "ual1", "ual1/Jump_Land", 0.90],
	["Jump_Land @1.15", "ual1", "ual1/Jump_Land", 1.15],
]
const CELL := Vector2i(400, 450)


func _initialize() -> void:
	_run.call_deferred()


func _anim_player(n: Node) -> AnimationPlayer:
	for c: Node in n.find_children("*", "AnimationPlayer", true, false):
		return c
	return null


func _run() -> void:
	var world := Node3D.new()
	root.add_child(world)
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
	var cam := Camera3D.new()
	cam.fov = 30
	world.add_child(cam)
	cam.position = Vector3(3.6, 0.95, 0.0)   # side view: the body faces +z
	cam.look_at(Vector3(0, 0.95, 0))
	cam.current = true
	await process_frame
	var cell := root.get_texture().get_image().get_size()
	var sheet := Image.create(cell.x * 8, cell.y * 2, false, Image.FORMAT_RGBA8)
	var ok := true
	for i: int in POSES.size():
		var spec: Array = POSES[i]
		var body: Node3D
		var ap: AnimationPlayer
		var clip := str(spec[2])
		if str(spec[1]) == "ual1":
			body = load("res://assets/character/standin_body.glb").instantiate()
			world.add_child(body)
			ap = AnimationPlayer.new()
			body.add_child(ap)
			ap.root_node = ap.get_path_to(body)
			ap.add_animation_library("ual1", load("res://assets/character/ual1_lib.res").duplicate(true))
		else:
			body = load("res://assets/characters/mannequin/mannequin_grey.glb").instantiate()
			world.add_child(body)
			ap = _anim_player(body)
			if ap != null and not ap.has_animation(clip):
				for a: StringName in ap.get_animation_list():
					if String(a).ends_with(clip):
						clip = String(a)
		if ap == null or not ap.has_animation(clip):
			print("JUMPCAP missing ", spec[0])
			ok = false
			body.queue_free()
			continue
		ap.play(clip)
		ap.seek(float(spec[3]), true)
		ap.pause()
		for k: int in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		img.convert(Image.FORMAT_RGBA8)
		sheet.blit_rect(img, Rect2i(Vector2i.ZERO, cell), Vector2i((i % 8) * cell.x, (i / 8) * cell.y))
		print("JUMPCAP %d %s (%s, len %.2f s)" % [i, spec[0], clip, ap.get_animation(clip).length])
		body.queue_free()
		await process_frame
	sheet.save_png(ProjectSettings.globalize_path("res://evidence/jump_poses.png"))
	print("JUMPCAP RESULT ", "PASS" if ok else "FAIL")
	quit(0 if ok else 1)
