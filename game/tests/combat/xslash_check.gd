extends Node3D
## Warrior Orange X-slash check (world-build, Oct 15, 2026). Two parts:
##  1. pictures (captures/xslash/): the body clip at set frames from the front, three-quarter and back, with the
##     swords moved between back and hands by the handoff's frame table and the fire placed at the impact frame
##  2. the real combat code (scripts/combat/player_combat.gd) on a stand-in player and one stand-in target: draw, fire,
##     hits, per-character freeze, stow, cooldown
## Prints lines starting with XS and ends with "XS RESULT PASS" or "XS RESULT FAIL".
const REC := "res://data/characters/warrior_orange.json"
const OUT := "res://captures/xslash"
const FPS := 24.0
var fails: int = 0
var checks: int = 0
var rec: Dictionary
var log_lines: PackedStringArray = []


func _say(line: String) -> void:
	print(line)
	log_lines.append(line)


func _ok(cond: bool, what: String) -> void:
	checks += 1
	if not cond:
		fails += 1
	_say("XS %s %s" % ["ok  " if cond else "FAIL", what])


func _ready() -> void:
	_run.call_deferred()


func _env() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.05, 0.05, 0.08)
	env.glow_enabled = true
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.45, 0.48, 0.58)
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 150, 0)
	add_child(sun)
	var fl := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(30, 30)
	fl.mesh = pm
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.1, 0.1, 0.13)
	fl.material_override = fm
	add_child(fl)


func _run() -> void:
	rec = JSON.parse_string(FileAccess.get_file_as_string(REC))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	_env()
	await _pictures()
	await _combat()
	_say("XS RESULT %s (%d checks, %d failed)" % ["PASS" if fails == 0 else "FAIL", checks, fails])
	var lf := FileAccess.open(OUT + "/xslash_log.txt", FileAccess.WRITE)
	lf.store_string("\n".join(log_lines) + "\n")
	lf.close()
	get_tree().quit()


func _pictures() -> void:
	var av: Node3D = Node3D.new()
	av.set_script(load("res://scripts/avatar/avatar.gd"))
	add_child(av)
	av.call("build", rec)
	_ok(bool(av.call("has_clip", "xslash")), "the body's own X-slash clip is in the avatar")
	_ok(absf(float(av.call("clip_length", "xslash")) - 80.0 / FPS) < 0.05, "clip length %.3f s (80 frames at 24 fps = 3.333)" % float(av.call("clip_length", "xslash")))
	var weapons: Array = av.get("weapons")
	_ok(weapons.size() == 2, "two swords built (%d)" % weapons.size())
	av.call("set_stowed", true)
	var stow_ok := true
	for g: Node3D in weapons:
		stow_ok = stow_ok and String(g.get_parent().name) == "stow"
	_ok(stow_ok and bool(av.get("stowed")), "stowed: both swords on the back attachment")
	var anim: AnimationPlayer = av.get("anim")
	var full: String = (av.get("_clip_of") as Dictionary).get("xslash", "")
	var cam := Camera3D.new()
	cam.fov = 40
	add_child(cam)
	cam.current = true
	# idle, swords on the back
	anim.play(&"ual1/Idle" if anim.has_animation(&"ual1/Idle") else StringName(full))
	anim.seek(0.5, true)
	anim.pause()
	for v: Array in [["back", Vector3(1.2, 1.6, 3.6), Vector3(0, 1.15, 0)], ["side", Vector3(3.8, 1.5, 0.4), Vector3(0, 1.1, 0)]]:
		cam.position = v[1]
		cam.look_at(v[2])
		await _shot("idle_%s" % v[0])
	# the clip, frame by frame
	anim.play(StringName(full))
	anim.pause()
	var fx: Node3D = null
	var views := {"front": [Vector3(0.8, 1.4, -5.2), Vector3(0, 1.2, -0.8)], "threeq": [Vector3(-3.6, 1.7, -3.6), Vector3(0, 1.2, -1.0)]}
	var frames := [7, 11, 20, 26, 34, 52, 62, 70]
	for v: String in views:
		cam.position = views[v][0]
		cam.look_at(views[v][1])
		for fr: int in frames:
			var t := (fr - 1.0) / FPS
			anim.seek(t, true)
			var in_hand := fr >= 9 and fr < 68
			if in_hand:
				av.call("set_stowed", false)
				av.call("set_grip_set", "xslash")
			else:
				av.call("set_grip_set", "")
				av.call("set_stowed", true)
			var ft := t - 25.0 / FPS
			if ft >= 0.0:
				if fx == null or not is_instance_valid(fx):
					fx = Node3D.new()
					fx.set_script(load("res://scripts/combat/move_fx.gd"))
					add_child(fx)
					var model: Node3D = av.get("model")
					fx.global_transform = Transform3D(model.global_transform.basis.orthonormalized(), model.global_position)
					var moves: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string("res://data/combat/moves.json")) as Dictionary)["moves"]
					var okf := bool(fx.call("setup", moves["orange_xslash"]["fx"]))
					_ok(okf, "fire effect loaded (%d mesh pieces)" % fx.find_children("*", "MeshInstance3D", true, false).size())
					fx.set_process(false)
				fx.visible = true
				fx.call("seek", ft)
			elif fx and is_instance_valid(fx):
				fx.visible = false
			await _shot("%s_%02d" % [v, fr])
		if v == "front":
			var held_ok := true
			for g: Node3D in weapons:
				held_ok = held_ok and String(g.get_parent().name).begins_with("hold_")
			_ok(not held_ok, "frame 70: swords back on the back")
	av.queue_free()
	if fx:
		fx.queue_free()
	cam.queue_free()
	await get_tree().process_frame


func _shot(shot_name: String) -> void:
	for i in 4:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("%s/%s.png" % [OUT, shot_name]))


## The real combat node on stand-ins.
const PLAYER_SRC := """extends CharacterBody3D
var move_scale: float = 1.0
var forced_velocity: Vector3
var forced_left: float = 0.0
var controls_enabled: bool = true
var shakes: Array = []
func shake(s: float) -> void:
	shakes.append(s)
"""
const TARGET_SRC := """extends Node3D
var hit_radius: float = 0.5
var hits: Array = []
func take_hit(h: Dictionary) -> void:
	hits.append(h)
func is_alive() -> bool:
	return true
"""


func _script(src: String) -> GDScript:
	var s := GDScript.new()
	s.source_code = src
	s.reload()
	return s


func _combat() -> void:
	var pl := CharacterBody3D.new()
	pl.set_script(_script(PLAYER_SRC))
	pl.name = "Player"
	add_child(pl)
	var av: Node3D = Node3D.new()
	av.set_script(load("res://scripts/avatar/avatar.gd"))
	pl.add_child(av)
	av.call("build", rec)
	var cb: Node = Node.new()
	cb.set_script(load("res://scripts/combat/player_combat.gd"))
	cb.name = "combat"
	pl.add_child(cb)
	cb.call("set_character", rec, av)
	var tg := Node3D.new()
	tg.set_script(_script(TARGET_SRC))
	add_child(tg)
	tg.add_to_group(&"combat_target")
	tg.position = Vector3(0, 0, -3.0)
	await _wait(0.2)
	_ok(bool(av.get("stowed")), "out of combat at the start: swords stowed by the combat node")
	cb.call("special")
	_ok(str(cb.get("move_id")) == "orange_xslash", "R special starts orange_xslash")
	_ok(str(av.get("action_clip")) == "xslash", "the body plays its own X-slash clip")
	await _wait(0.2)
	_ok(bool(av.get("stowed")), "0.2 s: still on the back (draw is at frame 9)")
	await _wait(0.25)
	_ok(not bool(av.get("stowed")), "0.45 s: swords in the hands")
	await _until(func() -> bool: return (tg.get("hits") as Array).size() > 0, 2.0)
	var fxn := pl.get_parent().get_node_or_null(^"move_fx")
	_ok(fxn != null, "fire effect placed at the impact")
	_ok((tg.get("hits") as Array).size() == 1, "first hit landed at the impact")
	_ok(tg.process_mode == Node.PROCESS_MODE_DISABLED and av.process_mode == Node.PROCESS_MODE_DISABLED, "freeze: target and caster paused")
	_ok(get_tree().paused == false and absf(Engine.time_scale - 1.0) < 0.01, "freeze: the rest of the game keeps running")
	_ok((pl.get("shakes") as Array).size() >= 1, "camera shake at the impact")
	await _wait(0.4)
	_ok(tg.process_mode != Node.PROCESS_MODE_DISABLED and av.process_mode != Node.PROCESS_MODE_DISABLED, "freeze ended")
	await _until(func() -> bool: return bool(av.get("stowed")), 3.0)
	_ok((tg.get("hits") as Array).size() == 3, "three hits over the cast window (%d)" % (tg.get("hits") as Array).size())
	_ok(bool(av.get("stowed")), "swords back on the back near the end")
	await _until(func() -> bool: return str(cb.get("move_id")) == "", 2.0)
	_ok(str(cb.get("move_id")) == "", "move ended")
	_ok(float(cb.call("special_ready_in")) > 3.0, "cooldown running (%.1f s left)" % float(cb.call("special_ready_in")))
	cb.call("light")
	_ok(not bool(av.get("stowed")), "a light attack draws the swords at once")
	pl.queue_free()
	tg.queue_free()


func _wait(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout


func _until(f: Callable, max_s: float) -> void:
	var t0 := Time.get_ticks_msec()
	while not bool(f.call()) and Time.get_ticks_msec() - t0 < int(max_s * 1000):
		await get_tree().physics_frame
