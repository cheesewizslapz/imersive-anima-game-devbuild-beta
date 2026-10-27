extends SceneTree
## Sparring Grounds pictures (sparring helper, Oct 11, 2026): loads the real hub, then saves 640x360 shots of the
## grounds from above and from eye level and close-ups of the three target types (a dummy mid-wobble, a construct
## winding up next to a shattered one, a brawler recoiling), each with its health bar.
## usage: xvfb-run godot --rendering-driver vulkan --resolution 640x360 --path <proj> --script res://tools/sparring/shots.gd -- --out /abs/dir --day

var out_dir := "/tmp/sparring_shots"


func _initialize() -> void:
	_run.call_deferred()


func _wait(n: int) -> void:
	for _i in n:
		await process_frame


func _shot(cam: Camera3D, hub: Node, from: Vector3, look: Vector3, file: String, frames: int = 12) -> void:
	cam.global_position = from
	cam.look_at(look, Vector3.UP)
	if hub.has_method("set_terrain_camera"):
		hub.call("set_terrain_camera", cam)
	await _wait(frames)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out_dir + "/" + file)
	print("SHOT ", out_dir + "/" + file)


func _hit(t: Node3D, amount: float, from: Vector3, knock: float) -> void:
	var d := t.global_position - from
	d.y = 0.0
	t.call("take_hit", {"amount": amount, "kind": "heavy", "element": "", "source": null, "point": t.global_position + Vector3.UP,
		"dir": d.normalized(), "knockback": knock, "stagger": 0.3})


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var i := args.find("--out")
	if i >= 0 and i + 1 < args.size():
		out_dir = args[i + 1]
	DirAccess.make_dir_recursive_absolute(out_dir)
	# the preview stage (sun, sky, toon look, ground) without its own script, plus the grounds and a stand-in player
	# (the full hub does not fit in memory with the software renderer on this shared machine)
	var hub: Node3D = (load("res://preview/preview.tscn") as PackedScene).instantiate()
	hub.set_script(null)
	root.add_child(hub)
	current_scene = hub
	var g: Node3D = (load("res://scenes/sparring/sparring_grounds.tscn") as PackedScene).instantiate()
	hub.add_child(g)
	await _wait(3)
	var c: Vector3 = g.get("arena_centre")
	var ground := hub.get_node_or_null("Ground") as MeshInstance3D
	if ground:
		var gm: ShaderMaterial = (load("res://look/anima_toon/toon_default.tres") as ShaderMaterial).duplicate()
		gm.next_pass = null
		gm.set_shader_parameter("albedo", Color(0.42, 0.55, 0.36))
		ground.material_override = gm
		var pm := PlaneMesh.new()
		pm.size = Vector2(160, 160)
		ground.mesh = pm
		ground.global_position = c - Vector3.UP * 0.07
	var s := GDScript.new()
	s.source_code = "extends Node3D\nfunc take_hit(_h: Dictionary) -> void:\n\tpass\nfunc is_alive() -> bool:\n\treturn true\n"
	s.reload()
	var player := Node3D.new()
	player.set_script(s)
	player.add_to_group("player")
	hub.add_child(player)
	player.global_position = Vector3(0, 0, 26)
	var cam := Camera3D.new()
	cam.fov = 60.0
	hub.add_child(cam)
	cam.current = true
	var toward := (Vector3(0, c.y, 26) - c) * Vector3(1, 0, 1)
	toward = toward.normalized()
	var side := toward.cross(Vector3.UP)
	await _shot(cam, hub, c + Vector3.UP * 25.0 + toward * 13.0, c - toward * 1.5, "grounds_top.png", 30)
	await _shot(cam, hub, c + toward * 24.0 + side * 5.0 + Vector3.UP * 2.0, c + Vector3.UP * 1.5, "grounds_sign.png")
	await _shot(cam, hub, c + toward * 12.0 - side * 3.0 + Vector3.UP * 1.7, c - toward * 4.0 + Vector3.UP * 1.0, "grounds_eye.png")
	var targets: Array = g.get("targets")
	var dm: Node3D = targets[1]
	var cn: Node3D = targets[3]
	var cn2: Node3D = targets[4]
	var br: Node3D = targets[6]
	# dummy mid-wobble with its health bar
	_hit(dm, 60.0, dm.global_position + side * 2.0, 5.0)
	await _wait(4)
	var dv := (c - dm.global_position).normalized()
	await _shot(cam, hub, dm.global_position + dv * 3.4 + side * 1.2 + Vector3.UP * 1.8, dm.global_position + Vector3.UP * 1.2, "target_dummy.png", 3)
	# a construct glowing in its wind-up (held still) beside one that has shattered
	_hit(cn2, 999.0, cn2.global_position - toward, 6.0)
	await _wait(25)
	cn.set("state", 4)
	cn.set("_t", 0.0)
	cn.set("_glow", 1.0)
	await _wait(1)
	cn.set_process(false)
	cn2.set_process(false)
	var mid := cn.global_position.lerp(cn2.global_position, 0.5)
	var cv := (c - mid).normalized()
	await _shot(cam, hub, mid + cv * 7.5 + Vector3.UP * 3.0, mid + Vector3.UP * 0.9, "target_construct.png", 4)
	# brawler recoiling from a hit
	_hit(br, 50.0, br.global_position + side * 2.0, 6.0)
	await _wait(5)
	var bv := (c - br.global_position).normalized()
	await _shot(cam, hub, br.global_position + bv * 7.0 + side * 2.5 + Vector3.UP * 2.6, br.global_position + Vector3.UP * 1.0, "target_brawler.png", 3)
	quit()
