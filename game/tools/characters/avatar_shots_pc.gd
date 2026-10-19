extends SceneTree
## Avatar pictures (avatar helper, Oct 11, 2026): the player in third person on the hub clearing, as Korvax (idle,
## mid-combo, special) and Gorran (idle, heavy slam). --stage=1 (default) uses a small stage (the alien sky, a sun,
## a flat floor and the game's real Player) so it fits beside other jobs; --stage=0 uses the whole hub.
## Needs a renderer (not --headless), 640x360:
##   xvfb-run godot --rendering-driver vulkan --resolution 640x360 --path . --script res://tools/characters/avatar_shots.gd -- --out=<folder> [--only=a,b]

const HUB := "res://scenes/hub/hub_main.tscn"
## name, character, move to start ("" = none), seconds into the move, camera yaw (0 = behind), pitch, boom scale
const SHOTS := [
	["korvax_idle", "korvax", "", 0.0, 2.5, -0.12, 0.9],
	["korvax_combo", "korvax", "korvax_light_c", 0.32, 2.3, -0.1, 0.9],
	["korvax_heavy", "korvax", "korvax_heavy", 1.15, 1.6, -0.12, 1.0],
	["korvax_special", "korvax", "korvax_special", 0.45, 2.6, -0.3, 1.25],
	["gorran_idle", "gorran", "", 0.0, 2.5, -0.15, 1.35],
	["gorran_slam", "gorran", "gorran_heavy", 3.3, 2.2, -0.3, 1.5],
	["gorran_special", "gorran", "gorran_special", 0.6, 2.6, -0.3, 1.5],
]


func _initialize() -> void:
	_run.call_deferred()


func _wait(n: int) -> void:
	for _i in n:
		await process_frame


func _run() -> void:
	var out := "C:/LocalStudio/GameEngine/immersive-anima-v3/captures/claude_oct11"
	var only := PackedStringArray()
	var stage := false
	for a: String in OS.get_cmdline_user_args():
		if a == "--stage=0":
			stage = false
		if a.begins_with("--out="):
			out = a.substr(6)
		elif a.begins_with("--only="):
			only = a.substr(7).split(",")
	DirAccess.make_dir_recursive_absolute(out)
	var hub: Node3D = _stage() if stage else (load(HUB) as PackedScene).instantiate()
	hub.set_meta(&"flora_density", 0.25)
	root.add_child(hub)
	current_scene = hub
	await _wait(30)
	var player: CharacterBody3D = hub.get_node("Player")
	var ctl: Node = player.get_node("avatar_controller")
	var combat: Node = player.get_node("combat")
	var hud: Node = hub.get_node_or_null("Hud")
	for s: Array in SHOTS:
		if not only.is_empty() and not only.has(s[0]):
			continue
		if str(ctl.get("current_id")) != s[1]:
			ctl.call("switch_to", s[1], false)
		player.global_position = ctl.call("ground_at", Vector3(-1.5, 0, 28.0))
		player.rotation.y = deg_to_rad(200.0)
		player.velocity = Vector3.ZERO
		await _wait(45)
		if hud:
			hud.call("flash", "", 0.0)
		var head: Node3D = player.get("head")
		head.rotation = Vector3(float(s[5]), float(s[4]), 0)
		var boom: SpringArm3D = player.get("boom")
		boom.spring_length = float(root.get_node("Settings").call("get_v", "cam_distance")) * float(player.get("cam_scale")) * float(s[6])
		if str(s[2]) != "":
			combat.call("start_move", s[2])
			var t := 0.0
			while t < float(s[3]):
				await physics_frame
				t += 1.0 / Engine.physics_ticks_per_second
			Engine.time_scale = 1.0
			# hold the pose for the capture
			var av: Node3D = ctl.get("avatar")
			(av.get("anim") as AnimationPlayer).speed_scale = 0.0
		else:
			await _wait(20)
		await _wait(3)
		var img := root.get_texture().get_image()
		img.save_png(out.path_join(str(s[0]) + ".png"))
		print("SHOT %s saved (%s, move %s)" % [s[0], s[1], s[2]])
		combat.call("_cancel_move")
		await _wait(10)
	quit(0)


## A small stage: sky, sun, the toon look's shader globals, a big flat floor and the real Player.
func _stage() -> Node3D:
	var st := Node3D.new()
	st.name = "Stage"
	var we := WorldEnvironment.new()
	we.environment = load("res://look/anima_world/anime_world_environment.tres")
	st.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -30, 0)
	sun.shadow_enabled = true
	sun.light_energy = 1.1
	st.add_child(sun)
	var pv := (load("res://preview/preview.tscn") as PackedScene).instantiate()
	var sg := pv.get_node_or_null("ShaderGlobals")
	if sg:
		pv.remove_child(sg)
		st.add_child(sg)
	pv.free()
	var floor_body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(400, 1, 400)
	cs.shape = box
	cs.position.y = -0.5
	floor_body.add_child(cs)
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(400, 400)
	mi.mesh = pm
	var gm: ShaderMaterial = (load("res://look/anima_toon/toon_default.tres") as ShaderMaterial).duplicate()
	gm.next_pass = null
	gm.set_shader_parameter("albedo", Color(0.62, 0.6, 0.45))
	mi.material_override = gm
	floor_body.add_child(mi)
	floor_body.position = Vector3(0, 0, 28)
	st.add_child(floor_body)
	var p := CharacterBody3D.new()
	p.set_script(load("res://scripts/player.gd"))
	p.name = "Player"
	st.add_child(p)
	p.position = Vector3(0, 0.2, 28)
	return st
