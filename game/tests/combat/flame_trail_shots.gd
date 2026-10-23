extends Node3D
## Flame trail pictures (build lead, Oct 15, 2026). Warrior Orange's sword trails as living red fire, from several
## angles: (1) the real combat code on a stand-in player doing a light combo and a heavy, (2) a full spin arc like
## the in-game swirl. Pictures and a log go to captures/flame_trail/. Ends with "FT RESULT PASS" or "FT RESULT FAIL".
const REC := "res://data/characters/warrior_orange.json"
const OUT := "res://captures/flame_trail"
var fails := 0
var checks := 0
var log_lines: PackedStringArray = []
var cam: Camera3D


func _say(line: String) -> void:
	print(line)
	log_lines.append(line)


func _ok(cond: bool, what: String) -> void:
	checks += 1
	if not cond:
		fails += 1
	_say("FT %s %s" % ["ok  " if cond else "FAIL", what])


func _ready() -> void:
	_run.call_deferred()


func _env() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.04, 0.09, 0.12)
	env.glow_enabled = true
	env.glow_intensity = 0.9
	env.glow_bloom = 0.15
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.35, 0.42, 0.55)
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 140, 0)
	sun.light_energy = 0.7
	sun.shadow_enabled = true
	add_child(sun)
	var fl := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(40, 40)
	fl.mesh = pm
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.07, 0.13, 0.17)
	fl.material_override = fm
	add_child(fl)
	cam = Camera3D.new()
	cam.fov = 45
	add_child(cam)
	cam.current = true


func _view(pos: Vector3, at: Vector3) -> void:
	cam.position = pos
	cam.look_at(at)


func _shot(shot_name: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("%s/%s.png" % [OUT, shot_name]))


func _wait(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout


const PLAYER_SRC := """extends CharacterBody3D
var move_scale: float = 1.0
var forced_velocity: Vector3
var forced_left: float = 0.0
var controls_enabled: bool = true
func shake(_s: float) -> void:
	pass
"""


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	_env()
	var rec: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(REC))
	_ok(str(rec.get("trail_style", "")) == "flame", "the record asks for flame trails")
	var s := GDScript.new()
	s.source_code = PLAYER_SRC
	s.reload()
	var pl := CharacterBody3D.new()
	pl.set_script(s)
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
	await _wait(0.3)
	var views := [["threeq", Vector3(-2.8, 1.9, -3.2), Vector3(0, 1.0, 0)], ["front", Vector3(0.3, 1.5, -4.2), Vector3(0, 1.1, 0)],
		["side", Vector3(4.0, 1.3, 0.2), Vector3(0, 1.0, 0)], ["high", Vector3(-1.5, 4.6, -2.6), Vector3(0, 0.8, 0)],
		["low", Vector3(1.8, 0.35, -2.6), Vector3(0, 1.4, 0)]]
	var checked := false
	for v: Array in views:
		_view(v[1], v[2])
		for step: int in 3:
			cb.call("light")
			await _wait(0.16)
			if not checked:
				var trail := get_tree().root.find_child("weapon_trail", true, false)
				_ok(trail != null, "a trail exists during the swing")
				if trail:
					var parts := trail.get_children()
					var flame := 0
					var embers := 0
					for p: Node in parts:
						if str(p.get("style")) == "flame":
							flame += 1
							var e := p.get_node_or_null(^"embers") as CPUParticles3D
							if e and e.emitting:
								embers += 1
					_ok(flame == 2, "both sword trails are flame style (%d)" % flame)
					_ok(embers == 2, "embers are on while swinging (%d)" % embers)
				checked = true
			await _shot("%s_light%d_a" % [v[0], step + 1])
			await _wait(0.1)
			await _shot("%s_light%d_b" % [v[0], step + 1])
			await _wait(0.35)
		cb.call("heavy")
		for k: int in 4:
			await _wait(0.14)
			await _shot("%s_heavy_%d" % [v[0], k])
		await _wait(1.2)
	# a full spin arc (like the in-game swirl), driven straight on two trails
	pl.queue_free()
	await get_tree().process_frame
	var trails: Array[Node3D] = []
	for i: int in 2:
		var t: Node3D = (load("res://assets/characters/fx/weapon_trail.tscn") as PackedScene).instantiate()
		t.set("style", "flame")
		add_child(t)
		t.call("play")
		trails.append(t)
	var spin_views := [["spin_threeq", Vector3(-3.0, 2.2, -3.4), Vector3(0, 0.9, 0)], ["spin_high", Vector3(0.0, 5.2, -2.2), Vector3(0, 0.6, 0)],
		["spin_side", Vector3(4.2, 1.1, 0.0), Vector3(0, 1.0, 0)]]
	for sv: Array in spin_views:
		_view(sv[1], sv[2])
		for t: Node3D in trails:
			t.call("clear")
			t.call("play")
		var ang := 0.0
		var shots := 0
		for f: int in 50:
			ang += TAU / 32.0
			for i: int in 2:
				var a := ang + PI * i
				var dir := Vector3(cos(a), 0.0, sin(a))
				var h := 1.0 + 0.15 * sin(a * 0.5) + (0.1 if i == 1 else 0.0)
				trails[i].call("add_points", dir * 0.35 + Vector3.UP * h, dir * 1.2 + Vector3.UP * (h - 0.08))
			await get_tree().process_frame
			if f in [18, 30, 44]:
				await _shot("%s_%d" % [sv[0], shots])
				shots += 1
	_say("FT RESULT %s (%d checks, %d failed)" % ["PASS" if fails == 0 else "FAIL", checks, fails])
	var lf := FileAccess.open(OUT + "/flame_log.txt", FileAccess.WRITE)
	lf.store_string("\n".join(log_lines) + "\n")
	lf.close()
	get_tree().quit()
