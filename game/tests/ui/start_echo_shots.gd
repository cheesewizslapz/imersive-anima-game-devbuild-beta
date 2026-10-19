extends Node3D
## Pictures for the void glass start screen and Echo following (build lead, Oct 14, 2026). Run alone:
## tests/ui/start_echo_shots.tscn.
##  1) renders Warrior Orange's portrait (720 x 1000, void backdrop, swords crossed) to
##     res://assets/characters/portraits/warrior_orange.png (the start screen and the roster read it)
##  2) Echo following a stand-in player (Warrior Orange) with a saying up
##  3) the start screen's main, Characters and Load pages
## Pictures go to res://captures/start/, a log to captures/start/start_shots_log.txt. Autosave is off for the run.

const REC := "res://data/characters/warrior_orange.json"
const OUT := "res://captures/start"
const PORTRAIT := "res://captures/start/portrait_godot_render.png"   ## Oct 14: the game portrait is now the Blender render; this tool no longer writes it
const START := "res://scenes/ui/start_screen.tscn"
const GLASS := "res://materials/void_glass.tres"
var log_lines: PackedStringArray = []


func _say(s: String) -> void:
	print(s)
	log_lines.append(s)


func _ready() -> void:
	_run.call_deferred()


func _frames(n: int) -> void:
	for _i: int in n:
		await get_tree().process_frame


func _run() -> void:
	var sm := get_node_or_null(^"/root/SaveManager")
	if sm:
		sm.set("autosave_enabled", false)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var rec: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(REC)) as Dictionary
	await _echo_follow(rec)
	await _start_pages()
	_say("SHOTS DONE")
	var lf := FileAccess.open(OUT + "/start_shots_log.txt", FileAccess.WRITE)
	lf.store_string("\n".join(log_lines) + "\n")
	lf.close()
	get_tree().quit()


func _stage(parent: Node) -> Node3D:
	var stage := Node3D.new()
	stage.name = "Stage"
	parent.add_child(stage)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.03, 0.02, 0.07)
	env.glow_enabled = true
	env.glow_intensity = 0.8
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.42, 0.4, 0.62)
	env.ambient_light_energy = 0.9
	var we := WorldEnvironment.new()
	we.environment = env
	stage.add_child(we)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-30, 200, 0)
	key.light_energy = 1.1
	key.light_color = Color(0.85, 0.9, 1.0)
	stage.add_child(key)
	for e: Array in [[Vector3(-2.2, 2.4, 1.6), Color(0.62, 0.4, 1.0)], [Vector3(2.2, 1.8, 1.4), Color(0.3, 0.85, 1.0)]]:
		var l := OmniLight3D.new()
		l.position = e[0]
		l.light_color = e[1]
		l.light_energy = 4.0
		l.omni_range = 6.0
		stage.add_child(l)
	var back := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(16, 11)
	back.mesh = q
	back.position = Vector3(0, 2.0, 4.0)
	back.rotation_degrees = Vector3(0, 180, 0)
	if ResourceLoader.exists(GLASS):
		back.material_override = load(GLASS) as Material
	stage.add_child(back)
	return stage


func _avatar(rec: Dictionary, parent: Node) -> Node3D:
	var av := Node3D.new()
	av.set_script(load("res://scripts/avatar/avatar.gd"))
	parent.add_child(av)
	av.call("build", rec)
	return av


func _hold(av: Node3D, clip: String, t: float) -> bool:
	var anim: AnimationPlayer = av.get("anim")
	var map: Dictionary = av.get("_clip_of")
	if anim == null or not map.has(clip):
		return false
	anim.play(StringName(str(map[clip])))
	anim.seek(t, true)
	anim.pause()
	return true


func _shot(name_: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("%s/%s.png" % [OUT, name_]))
	_say("SHOT %s" % name_)


func _portrait(rec: Dictionary) -> void:
	var stage := _stage(self)
	var av := _avatar(rec, stage)
	av.call("set_stowed", false)
	av.call("set_grip_set", "xslash")
	var posed := _hold(av, "xslash", 30.0 / 24.0)
	if not posed:
		av.call("set_grip_set", "")
		posed = _hold(av, "Sword_Idle", 0.5)
	var vp := SubViewport.new()
	vp.size = Vector2i(720, 1000)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.msaa_3d = Viewport.MSAA_4X
	add_child(vp)
	var cam := Camera3D.new()
	cam.fov = 30.0
	vp.add_child(cam)
	cam.position = Vector3(-1.3, 1.05, -3.3)
	cam.look_at(Vector3(0, 1.1, 0))
	await _frames(15)
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	var ok_a := img.save_png(ProjectSettings.globalize_path(PORTRAIT)) == OK
	img.save_png(ProjectSettings.globalize_path(OUT + "/portrait_warrior_orange.png"))
	_say("PORTRAIT saved=%s posed=%s size=%dx%d" % [ok_a, posed, img.get_width(), img.get_height()])
	vp.queue_free()
	stage.queue_free()
	await _frames(3)


func _echo_follow(rec: Dictionary) -> void:
	var stage := _stage(self)
	var p := Node3D.new()
	p.name = "StandInPlayer"
	p.add_to_group("player")
	stage.add_child(p)
	var av := _avatar(rec, p)
	av.call("set_stowed", true)
	_hold(av, "Idle", 0.5)
	var cam := Camera3D.new()
	stage.add_child(cam)
	cam.current = true
	cam.position = Vector3(2.1, 2.0, -3.4)
	cam.look_at(Vector3(0.35, 1.55, 0))
	var ef := Node3D.new()
	ef.set_script(load("res://scripts/companion/echo_follower.gd"))
	stage.add_child(ef)
	await _frames(30)
	ef.call("say", "Your swords hum when you walk. Did you know?")
	await _frames(45)
	await _shot("echo_follow")
	var want: Vector3 = p.global_position + p.global_transform.basis * Vector3(0.75, 1.95, 0.35)
	var bubble := ef.get_node_or_null(^"Saying") as Label3D
	_say("ECHO follower %.2f m from her spot, saying visible=%s text='%s'" % [ef.global_position.distance_to(want),
		bubble != null and bubble.modulate.a > 0.5, bubble.text if bubble else ""])
	p.remove_from_group("player")
	stage.queue_free()
	await _frames(3)


func _start_pages() -> void:
	var cl := CanvasLayer.new()
	add_child(cl)
	var ss: Control = (load(START) as PackedScene).instantiate() as Control
	ss.set_meta(&"no_skip", true)
	cl.add_child(ss)
	await _frames(40)
	await _shot("start_main")
	var greet := ss.get_node_or_null(^"EchoGreeting") as Label
	_say("START echo built=%s greeting='%s'" % [ss.get("echo") != null, greet.text if greet else ""])
	for m: ShaderMaterial in _aura_mats(ss):
		m.set_shader_parameter("motion", 1.0)   # pictures show the full aura even with Reduce Motion on
	_say("AURA materials on cards: %d" % _aura_mats(ss).size())
	for i: int in 3:
		await get_tree().create_timer(1.1 if i < 2 else 3.2).timeout
		await _shot("start_main_aura_%d" % i)
	ss.call("show_page", "characters")
	await _frames(25)
	for m: ShaderMaterial in _aura_mats(ss):
		m.set_shader_parameter("motion", 1.0)
	_say("AURA materials on the Characters page: %d" % _aura_mats(ss).size())
	await get_tree().create_timer(0.8).timeout
	await _shot("start_characters")
	ss.call("show_page", "load")
	await _frames(25)
	await _shot("start_load")
	ss.call("show_page", "main")
	await _frames(5)


func _aura_mats(root: Node) -> Array[ShaderMaterial]:
	var out: Array[ShaderMaterial] = []
	for n: Node in root.find_children("*", "TextureRect", true, false):
		var m := (n as TextureRect).material as ShaderMaterial
		if m and m.shader and m.shader.resource_path.ends_with("portrait_aura.gdshader"):
			out.append(m)
	return out
