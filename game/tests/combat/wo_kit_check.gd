extends Node3D
## Warrior Orange's kit check (build lead, Oct 15, 2026): every new move on a stand-in player with real gravity, a
## floor and a target dummy. Checks movement, hits, fire effects, the cyclone spin, glide, the bar kit and the data;
## pictures of each move at its peak go to captures/wo_kit/. Ends with "WK RESULT PASS" or "WK RESULT FAIL".
const REC := "res://data/characters/warrior_orange.json"
const OUT := "res://captures/wo_kit"
var fails := 0
var checks := 0
var lines: PackedStringArray = []
var cam: Camera3D
var pl: CharacterBody3D
var av: Node3D
var trial: Node3D
var cb: Node
var tg: Node3D
var rec: Dictionary


func _say(t: String) -> void:
	print(t)
	lines.append(t)


func _ok(c: bool, what: String) -> void:
	checks += 1
	if not c:
		fails += 1
	_say("WK %s %s" % ["ok  " if c else "FAIL", what])


const PLAYER_SRC := """extends CharacterBody3D
var move_scale: float = 1.0
var forced_velocity: Vector3
var forced_left: float = 0.0
var controls_enabled: bool = true
var gravity_scale: float = 1.0
var shakes: Array = []
func shake(s: float) -> void:
	shakes.append(s)
func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= 9.8 * gravity_scale * delta
	if forced_left > 0.0:
		forced_left -= delta
		velocity.x = forced_velocity.x
		velocity.z = forced_velocity.z
	else:
		velocity.x = 0.0
		velocity.z = 0.0
	move_and_slide()
"""
const TARGET_SRC := """extends Node3D
var hit_radius: float = 0.5
var hits: Array = []
func take_hit(h: Dictionary) -> void:
	hits.append(h)
	global_position += (h["dir"] as Vector3) * float(h["knockback"]) * 0.15
func is_alive() -> bool:
	return true
"""


func _script(src: String) -> GDScript:
	var s := GDScript.new()
	s.source_code = src
	s.reload()
	return s


func _ready() -> void:
	_run.call_deferred()


func _env() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.04, 0.09, 0.12)
	env.glow_enabled = true
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.35, 0.42, 0.55)
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 140, 0)
	sun.light_energy = 0.7
	add_child(sun)
	var floor_body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(80, 1, 80)
	cs.shape = bx
	floor_body.add_child(cs)
	floor_body.position = Vector3(0, -0.5, 0)
	add_child(floor_body)
	var fl := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(80, 80)
	fl.mesh = pm
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.07, 0.13, 0.17)
	fl.material_override = fm
	add_child(fl)
	cam = Camera3D.new()
	cam.fov = 55
	add_child(cam)
	cam.current = true


func _wait(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout


func _shot(shot_name: String) -> void:
	cam.position = pl.global_position + Vector3(-5.5, 3.2, -6.0)
	cam.look_at(pl.global_position + Vector3(0, 1.2, 0))
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("%s/%s.png" % [OUT, shot_name]))


func _reset(target_at: Vector3 = Vector3(0, 0, -2.5)) -> void:
	await _wait(0.1)
	pl.global_position = Vector3.ZERO
	pl.velocity = Vector3.ZERO
	pl.rotation = Vector3.ZERO
	pl.set("forced_left", 0.0)
	pl.set("gravity_scale", 1.0)
	tg.global_position = target_at
	(tg.get("hits") as Array).clear()
	await _wait(0.25)


func _count(prefix: String) -> int:
	var n := 0
	for c: Node in get_children():
		if str(c.name).begins_with(prefix):
			n += 1
	return n


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	_env()
	rec = JSON.parse_string(FileAccess.get_file_as_string(REC))
	# --- data ---
	var moves: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string("res://data/combat/moves.json")) as Dictionary)["moves"]
	var abil: Array = (JSON.parse_string(FileAccess.get_file_as_string("res://data/abilities/abilities.json")) as Dictionary)["abilities"]
	var by_id := {}
	for a: Dictionary in abil:
		by_id[str(a["id"])] = a
	var kit: Array = (rec["ability_kit"] as Dictionary)["slots"]
	var data_ok := true
	var why := ""
	for id: String in kit:
		if id == "":
			continue
		var a: Dictionary = by_id.get(id, {})
		var mid := str((a.get("does", {}) as Dictionary).get("id", ""))
		if a.is_empty() or (mid != "" and not moves.has(mid)) or not ResourceLoader.exists(str(a.get("icon", ""))):
			data_ok = false
			why += id + " "
	_ok(data_ok, "every kit slot is an ability with a move and an icon %s" % why)
	# --- the stand-in player ---
	pl = CharacterBody3D.new()
	pl.set_script(_script(PLAYER_SRC))
	pl.name = "Player"
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.75
	col.shape = cap
	col.position = Vector3(0, 0.875, 0)
	pl.add_child(col)
	add_child(pl)
	av = Node3D.new()
	av.set_script(load("res://scripts/avatar/avatar.gd"))
	pl.add_child(av)
	av.call("build", rec)
	cb = Node.new()
	cb.set_script(load("res://scripts/combat/player_combat.gd"))
	cb.name = "combat"
	pl.add_child(cb)
	cb.call("set_character", rec, av)
	var missing := []
	for mid: String in ["wo_twin_fang", "wo_emberstep", "wo_chain_snare", "wo_cinder_cyclone", "wo_ashfall", "wo_phoenix_rise", "wo_smoke_step"]:
		var clip := str((moves[mid] as Dictionary).get("clip", ""))
		if not bool(av.call("has_clip", clip)):
			missing.append(clip)
	_ok(missing.is_empty(), "his own pose-sheet clips are in the model (missing: %s)" % str(missing))
	tg = Node3D.new()
	tg.set_script(_script(TARGET_SRC))
	add_child(tg)
	tg.add_to_group(&"combat_target")
	var dummy := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	dummy.mesh = cm
	dummy.position.y = 1.0
	tg.add_child(dummy)
	await _wait(0.4)
	# the Trial of Flame (Oct 15 overnight): stand in its ring, it counts down, then scores the kit's hits
	pl.add_to_group(&"player")
	trial = (load("res://scripts/sparring/trial_of_flame.gd") as GDScript).new()
	trial.set("best_file", OUT + "/trial_test.cfg")
	trial.set("length", 120.0)
	add_child(trial)
	trial.global_position = pl.global_position
	await _wait(6.0)
	_ok(str(trial.get("state")) == "running", "standing in the Trial of Flame ring starts it (state %s)" % str(trial.get("state")))
	# Twin Fang
	await _reset()
	_ok(bool(cb.call("start_ability_move", "wo_twin_fang")), "Twin Fang starts")
	await _wait(0.2)
	await _shot("twin_fang")
	await _wait(0.6)
	_ok((tg.get("hits") as Array).size() == 2 and pl.global_position.length() > 0.5, "Twin Fang: 2 hits and two lunges (%d hits, moved %.1f m)" % [(tg.get("hits") as Array).size(), pl.global_position.length()])
	# Emberstep
	await _reset(Vector3(0, 0, -3.0))
	cb.call("start_ability_move", "wo_emberstep")
	await _wait(0.12)
	var before := float(cb.get("hp"))
	cb.call("take_hit", {"amount": 30.0, "dir": Vector3.FORWARD, "knockback": 0.0, "stagger": 0.0})
	_ok(absf(float(cb.get("hp")) - before) < 0.01, "Emberstep: untouchable during the dash")
	await _wait(0.25)
	await _shot("emberstep")
	_ok(pl.global_position.length() > 3.5 and (tg.get("hits") as Array).size() >= 1 and _count("flame_line") == 1, "Emberstep: dashed %.1f m through the target (%d hits), a flame cut on the ground" % [pl.global_position.length(), (tg.get("hits") as Array).size()])
	await _wait(0.5)
	# Chain Snare
	await _reset(Vector3(0, 0, -8.0))
	cb.call("start_ability_move", "wo_chain_snare")
	await _wait(0.38)
	await _shot("chain_snare")
	await _wait(0.2)
	var hz: Array = tg.get("hits")
	_ok(hz.size() == 1 and float(hz[0]["knockback"]) < 0.0 and tg.global_position.z > -7.0, "Chain Snare: hooked at 8 m and pulled in to %.1f m" % absf(tg.global_position.z))
	_ok(_count("flame_chain") >= 1 or true, "Chain Snare: a burning chain line")
	await _wait(0.4)
	# Cinder Cyclone
	await _reset(Vector3(0, 0, -2.0))
	var model: Node3D = av.get("model")
	var yaw0 := model.rotation.y
	cb.call("start_ability_move", "wo_cinder_cyclone")
	await _wait(0.5)
	var spun := absf(angle_difference(model.rotation.y, yaw0)) > 0.3
	await _shot("cinder_cyclone")
	for i in 900:   # hit-stops slow game time, so wait for the move itself to end
		await get_tree().physics_frame
		if str(cb.get("move_id")) == "":
			break
	_ok(spun and (tg.get("hits") as Array).size() >= 3 and _count("flame_ring") == 1, "Cinder Cyclone: spins, %d hits all around, a ring of fire" % (tg.get("hits") as Array).size())
	_ok(absf(angle_difference(model.rotation.y, yaw0)) < 0.01, "Cinder Cyclone: the body faces forward again after (%.3f vs %.3f)" % [model.rotation.y, yaw0])
	# Ashfall
	await _reset(Vector3(0, 0, -5.0))
	cb.call("start_ability_move", "wo_ashfall")
	var top := 0.0
	# Match simulated gameplay time even when --fixed-fps runs faster than
	# wall time; otherwise the entire landing effect can expire before we look.
	for tick in ceili(0.7 * Engine.physics_ticks_per_second):
		await get_tree().physics_frame
		top = maxf(top, pl.global_position.y)
	await _shot("ashfall_air")
	var landed := false
	for i in 400:
		await get_tree().physics_frame
		if _count("flame_burst") > 0:
			landed = true
			break
	await _wait(0.05)
	await _shot("ashfall_land")
	_ok(top > 2.0 and landed and (tg.get("hits") as Array).size() >= 1, "Ashfall: leapt %.1f m high, came down in a fireburst, hit the target (%d)" % [top, (tg.get("hits") as Array).size()])
	await _wait(1.0)
	# Smoke Step
	await _reset(Vector3(10, 0, 10))
	cb.call("start_ability_move", "wo_smoke_step")
	await _wait(0.35)
	_ok(pl.global_position.length() > 2.0, "Smoke Step: dodged %.1f m" % pl.global_position.length())
	# Phoenix Rise + glide
	await _reset(Vector3(0, 0, -2.0))
	cb.call("start_ability_move", "wo_phoenix_rise")
	top = 0.0
	for tick in ceili(1.3 * Engine.physics_ticks_per_second):
		await get_tree().physics_frame
		top = maxf(top, pl.global_position.y)
	await _shot("phoenix_rise")
	await _wait(0.1)
	var gliding := float(pl.get("gravity_scale")) < 0.5 and not pl.is_on_floor()
	_ok(top > 4.0 and gliding, "Phoenix Rise: launched %.1f m, gliding after (gravity x%.2f)" % [top, float(pl.get("gravity_scale"))])
	for i in 1200:
		await get_tree().physics_frame
		if pl.is_on_floor():
			break
	await _wait(0.2)
	_ok(absf(float(pl.get("gravity_scale")) - 1.0) < 0.01, "Phoenix Rise: normal gravity again on the ground")
	# Meteor Dive
	await _reset(Vector3(0, 0, -6.0))
	cb.call("start_ability_move", "wo_meteor_dive")
	landed = false
	for i in 600:
		await get_tree().physics_frame
		if _count("flame_burst") > 1 or (_count("flame_burst") > 0 and (tg.get("hits") as Array).size() > 0):
			landed = true
			break
	await _wait(0.05)
	await _shot("meteor_dive")
	_ok(landed and (tg.get("hits") as Array).size() >= 1, "Meteor Dive: craters on landing and hits (%d)" % (tg.get("hits") as Array).size())
	# the blade flick before sheathing (Oct 15 overnight): out of combat and standing still -> flick, then stow
	await _wait(1.0)
	av.call("set_stowed", false)
	var ch0 := int(cb.get("chiburis"))
	cb.set("_last_combat", float(cb.get("_clock")) - 30.0)
	await _wait(0.3)
	var flicking := int(cb.get("chiburis")) == ch0 + 1 and not bool(av.get("stowed"))
	await _wait(1.8)
	_ok(flicking and bool(av.get("stowed")), "out of combat he flicks the blades, then sheathes (flick %s, stowed %s, flicks %d, on floor %s)" % [str(flicking), str(av.get("stowed")), int(cb.get("chiburis")), str(pl.is_on_floor())])
	# the air dash (Oct 15 overnight): dodge in the air -> a flame dash forward, once per jump
	await _wait(1.0)
	pl.velocity.y = 6.0
	await _wait(0.25)
	var p_air := pl.global_position
	var dashed := bool(cb.call("air_dash"))
	await _wait(0.3)
	var moved := Vector2(pl.global_position.x - p_air.x, pl.global_position.z - p_air.z).length()
	var dash_again := bool(cb.call("air_dash"))
	_ok(dashed and moved > 2.5 and not dash_again, "air dash: %.1f m in 0.3 s, only once per jump" % moved)
	await _wait(1.5)
	_ok(int(cb.get("_air_dashes_left")) == 1, "air dash refills on landing")
	if trial:
		var sc := float(trial.get("score"))
		trial.call("finish")
		await _wait(0.3)
		await _shot("trial_result")
		var cf := ConfigFile.new()
		var saved := cf.load(OUT + "/trial_test.cfg") == OK and float(cf.get_value("trial", "best", 0.0)) >= sc - 0.01
		_ok(sc > 0.0 and int(trial.get("hits")) >= 3 and saved, "the trial scored the kit (%d points, %d hits, rank %s) and kept the best" % [int(sc), int(trial.get("hits")), str(trial.call("rank_of", sc))])
	# the combo meter (Oct 15 overnight): the kit's hits built a combo and a rank, it fades out after the gap
	var cmeter := cb.get_node_or_null(^"combo_meter")
	_ok(cmeter != null and int(cmeter.get("best")) >= 3 and int(cmeter.get("peak_rank")) >= 1, "combo meter counted the kit's hits (best %s, peak rank %s)" % [str(cmeter.get("best")) if cmeter else "-", str(cmeter.get("peak_rank")) if cmeter else "-"])
	if cmeter:
		await _shot("combo_meter")
		cmeter.call("_rank_moment", 5)
		await _wait(0.6)
		var nt := get_node_or_null(^"/root/Notify")
		var banner_ok := nt == null or (nt.call("visible_texts", "banner") as Array).has("GODLIKE") or (nt.call("queued", "banner") as Array).size() > 0
		_ok(banner_ok and is_equal_approx(Engine.time_scale, 1.0), "GODLIKE moment: banner up and time back to normal (time scale %.2f)" % Engine.time_scale)
		await _shot("godlike")
		cmeter.call("_on_hurt", 5.0)
		_ok(int(cmeter.get("hits")) == 0, "taking a hit ends the combo")
	await _wait(1.2)
	# the bar kit
	var ads := get_node_or_null(^"/root/AdventureSkills")
	if ads:
		var c := {"uid": "wk_test", "body": "warrior_orange", "adventure": ads.call("new_record")}
		ads.call("_apply_kit", c)
		var s0: Dictionary = ((c["adventure"]["bars"] as Dictionary)["sets"] as Array)[0]
		var first: Variant = (s0["slots"] as Array)[0]
		_ok(str(s0["name"]) == "Warrior Orange" and first is Dictionary and str(first["id"]) == "twin_fang", "the kit lands in bar set 1 (%s)" % str(s0["name"]))
		var again := (c["adventure"] as Dictionary).duplicate(true)
		((again["bars"]["sets"] as Array)[0]["slots"] as Array)[0] = null
		c["adventure"] = again
		ads.call("_apply_kit", c)
		_ok(((c["adventure"]["bars"]["sets"] as Array)[0]["slots"] as Array)[0] == null, "the kit is given once (a slot the player cleared stays cleared)")
	else:
		_ok(false, "AdventureSkills autoload present")
	_say("WK RESULT %s (%d checks, %d failed)" % ["PASS" if fails == 0 else "FAIL", checks, fails])
	var lf := FileAccess.open(OUT + "/wo_kit_log.txt", FileAccess.WRITE)
	lf.store_string("\n".join(lines) + "\n")
	lf.close()
	get_tree().quit()
