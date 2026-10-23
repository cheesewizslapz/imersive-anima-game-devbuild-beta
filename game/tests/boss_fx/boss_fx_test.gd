extends Node3D
## Boss look/animation test: shows both bosses, plays each clip, takes screenshots to user://boss_fx_*.png
var _ap: Array[AnimationPlayer] = []
var _t := 0.0
var _step := 0
var _cam: Camera3D

func _find_ap(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n
	for c in n.get_children():
		var r := _find_ap(c)
		if r:
			return r
	return null

func _ready() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.05, 0.04, 0.1)
	e.glow_enabled = true
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.4, 0.4, 0.5)
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	add_child(sun)
	var cfgs := {"world_boss_dragon": Vector3(-20, 0, 0), "world_boss_demon": Vector3(30, 0, 0)}
	for k: String in cfgs:
		var holder := Node3D.new()
		holder.name = "monster_" + k
		holder.position = cfgs[k]
		add_child(holder)
		var gl := load("res://assets/creatures_v4/%s.glb" % k) as PackedScene
		if gl == null:
			print("BOSSTEST FAIL load ", k)
			continue
		var m := gl.instantiate() as Node3D
		holder.add_child(m)
		var ap := _find_ap(m)
		print("BOSSTEST ", k, " clips: ", str(ap.get_animation_list()) if ap else "NO AP")
		_ap.append(ap)
		var fx := load("res://scripts/bosses/world_boss_fx.gd")
		fx.call("attach", holder, m, k, 1.0, {"damage": 50.0})
	_cam = Camera3D.new()
	add_child(_cam)
	_cam.position = Vector3(5, 18, 75)
	_cam.look_at(Vector3(5, 8, 0))
	_cam.far = 400.0

func _process(d: float) -> void:
	_t += d
	var clips := [["idle", "idle"], ["roar", "roar"], ["stomp", "fire"], ["attack", "attack"]]
	if _step < clips.size() and _t > _step * 4.0:
		for i in _ap.size():
			var c: String = clips[_step][i]
			if _ap[i] and _ap[i].has_animation(c):
				_ap[i].play(c)
			else:
				print("BOSSTEST missing clip ", c, " on ", i)
		_step += 1
	if _t > 3.0 + float(_step - 1) * 4.0 and _step > 0 and not has_meta("shot%d" % _step):
		set_meta("shot%d" % _step, true)
		get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://tests/boss_fx/shot_%d.png") % _step)
		print("BOSSTEST shot ", _step, " ", OS.get_user_data_dir())
	if _t > 18.0:
		print("BOSSTEST DONE")
		get_tree().quit()
