extends SceneTree
## Avatar test (avatar helper, Oct 11, 2026): the playable characters, their animation states, the combat test
## bed's hits, the player's health and knockout, K switching to the giant (capsule, camera, moved out to
## the clearing; build-1-40 A1: walks over the old garage pad, which has ground now) and back, and god mode leaving the player alone.
##   godot --headless --fixed-fps 60 --path <proj> --script res://tests/test_avatar.gd
const SCENE := "res://scenes/hub/hub_main.tscn"
const STUB := """extends Node3D
@warning_ignore("unused_signal")
signal hit_taken(hit: Dictionary)
@warning_ignore("unused_signal")
signal died(target: Node)
var hit_radius: float = 0.5
var hits: Array = []
var times: Array = []
func take_hit(hit: Dictionary) -> void:
	hits.append(hit)
	times.append(Time.get_ticks_msec())
	hit_taken.emit(hit)
func is_alive() -> bool:
	return true
"""
var fails := 0
var hub: Node3D
var player: CharacterBody3D
var ctl: Node
var combat: Node
var stub_script: GDScript


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("AVATAR %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _key(k: Key) -> void:
	for down: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = k
		ev.physical_keycode = k
		ev.pressed = down
		root.push_input(ev)
		await process_frame


## Waits n frames of 1/60 s (the project runs 120 physics ticks per second).
func _frames(n: int) -> void:
	for _i in n * maxi(roundi(Engine.physics_ticks_per_second / 60.0), 1):
		await physics_frame


func _tap(action: String, frames: int = 3) -> void:
	Input.action_press(action)
	await _frames(frames)
	Input.action_release(action)
	await _frames(2)


func _stub(pos: Vector3) -> Node3D:
	var s: Node3D = stub_script.new()
	s.add_to_group(&"combat_target")
	hub.add_child(s)
	s.global_position = pos
	return s


func _avatar() -> Node3D:
	return ctl.get("avatar") as Node3D


func _run() -> void:
	stub_script = GDScript.new()
	stub_script.source_code = STUB
	stub_script.reload()
	await process_frame
	# v4.0 (bugs40): the adventure skills' accuracy roll makes 1 hit in 5 a half-damage glance, so a damage check here
	# failed at random (the slam's >= 100). Skill effects on combat are tested in test_adventure_skills; off here.
	root.get_node("SettingsRegistry").call("set_value", "adventure_combat", false)
	hub = (load(SCENE) as PackedScene).instantiate()
	hub.set_meta(&"flora_density", 0.25)
	root.add_child(hub)
	current_scene = hub
	await _frames(90)
	player = hub.get_node("Player")
	ctl = player.get_node_or_null("avatar_controller")
	combat = player.get_node_or_null("combat")
	_check(ctl != null and combat != null, "avatar controller and combat are on the player")
	if ctl == null or combat == null:
		_finish()
		return
	var ids: Array = ctl.get("ids")
	# Oct 15: since Oct 14 Warrior Orange is the first (and only K-playable) body; these checks were written for
	# Korvax's kit, so the test picks Korvax itself and lets K walk every body
	_k_all_was = bool(root.get_node("Settings").call("get_v", "k_cycles_all"))
	root.get_node("Settings").call("set_v", "k_cycles_all", true)
	ctl.call("switch_to", "korvax_card", false)
	await _frames(10)
	_check(ids.size() >= 2 and str(ctl.get("current_id")) == "korvax_card", "records loaded, Korvax picked for the kit checks", str(ids))
	var av := _avatar()
	var anim: AnimationPlayer = av.get("anim") if av else null
	_check(av != null and anim != null and anim.has_animation(&"ual2/Sword_Regular_A") and anim.has_animation(&"ual1/Idle"), "Korvax loads with the UAL clips", "stand-in %s, %d weapons" % [av.get("using_standin"), (av.get("weapons") as Array).size()])
	var sk: Skeleton3D = av.get("skeleton")
	_check(sk != null and sk.find_bone("Hips") >= 0 and sk.find_bone("RightHand") >= 0, "skeleton has humanoid bone names")
	# the clips really move the bones
	var hand := sk.find_bone("RightHand")
	var p0 := sk.get_bone_global_pose(hand).origin
	await _frames(40)
	_check(sk.get_bone_global_pose(hand).origin.distance_to(sk.get_bone_global_pose_no_override(hand).origin) >= 0.0 and p0 != sk.get_bone_global_rest(hand).origin, "idle clip poses the skeleton (not the rest pose)")
	# --- autopilot on the open clearing: walk, run, sprint, jump ---
	player.global_position = ctl.call("ground_at", Vector3(0, 0, 30.0))
	player.rotation.y = PI
	await _frames(30)
	var seen: Dictionary = av.get("states_seen")
	seen.clear()
	player.set("auto_dir", Vector3(0, 0, 1))   # north to south over the open clearing
	await _frames(70)
	var walk_state := str(av.get("state"))
	player.set("auto_run", true)
	await _frames(60)
	var jog_state := str(av.get("state"))
	player.set("auto_speed", float(player.get("sprint_speed")))
	await _frames(40)
	var sprint_state := str(av.get("state"))
	player.set("auto_dir", Vector3.ZERO)
	player.set("auto_run", false)
	player.set("auto_speed", 0.0)
	await _frames(60)
	player.velocity.y = float(player.get("jump_speed"))
	await _frames(70)
	_check(walk_state == "walk" and jog_state == "jog" and sprint_state == "sprint", "walk / jog / sprint by speed", "%s %s %s" % [walk_state, jog_state, sprint_state])
	_check(seen.has("jump_start") and (seen.has("jump") or seen.has("fall")) and seen.has("land"), "jump start, air and land states", str(seen.keys()))
	await _frames(30)
	print("AVATAR info  after jump: floor %s pos %s vel %s" % [player.is_on_floor(), player.global_position, player.velocity])
	_check(str(av.get("state")) == "idle", "back to idle", str(av.get("state")))
	# --- F: light hit on a stub in front, at the move's hit time ---
	var fwd := -player.global_transform.basis.z
	fwd.y = 0
	fwd = fwd.normalized()
	var front := _stub(player.global_position + fwd * 1.6)
	var behind := _stub(player.global_position - fwd * 2.5)
	var t0 := Time.get_ticks_msec()
	await _tap("attack", 3)
	var mv := str(combat.get("last_move"))
	await _frames(40)
	var fh: Array = front.get("hits")
	var bh: Array = behind.get("hits")
	var dt := (float(front.get("times")[0]) - t0) / 1000.0 if not fh.is_empty() else -1.0
	_check(mv == "korvax_light_a" and fh.size() == 1 and bh.is_empty(), "F tap: light hit lands on the target in front only", "move %s, front %d, behind %d" % [mv, fh.size(), bh.size()])
	_check(not fh.is_empty() and str(fh[0].get("kind")) == "light" and fh[0].get("source") == player and float(fh[0].get("amount")) > 0.0, "hit follows the contract", str(fh[0]) if not fh.is_empty() else "")
	print("AVATAR info  light hit after %.2f s (move hit time 0.18 s plus the tap)" % dt)
	# combo continues
	print("AVATAR info  before 2nd tap: move %s t %.2f clock %.2f combo_until %.2f timescale %.2f" % [combat.get("move_id"), combat.get("move_t"), combat.get("_clock"), combat.get("_combo_until"), Engine.time_scale])
	await _tap("attack", 3)
	var mv2 := str(combat.get("last_move"))
	await _frames(50)
	_check(mv2 == "korvax_light_b", "second tap continues the combo", mv2)
	await _frames(60)
	# heavy: hold F
	Input.action_press("attack")
	await _frames(30)
	Input.action_release("attack")
	var mv3 := str(combat.get("last_move"))
	await _frames(170)
	_check(mv3 == "korvax_heavy" and (front.get("hits") as Array).size() >= 3, "F hold: heavy combo hits", "%s, front hits %d" % [mv3, (front.get("hits") as Array).size()])
	# --- R: special hits all around (the one behind too), aura, then cooldown ---
	var before_b := (behind.get("hits") as Array).size()
	await _tap("special", 3)
	await _frames(10)
	var aura := bool(av.call("aura_active"))
	await _frames(40)
	_check((behind.get("hits") as Array).size() == before_b + 1 and str((behind.get("hits") as Array)[-1].get("kind")) == "special", "R: special hits the target behind", "behind %d" % (behind.get("hits") as Array).size())
	_check(aura, "R: aura shows")
	await _tap("special", 3)
	_check(float(combat.call("special_ready_in")) > 3.0, "special has a cooldown", "%.1f s" % float(combat.call("special_ready_in")))
	# --- roll ---
	await _frames(40)
	var rp := player.global_position
	await _tap("roll", 3)
	var rolled := str(combat.get("last_move"))
	await _frames(40)
	_check(rolled == "roll" and player.global_position.distance_to(rp) > 2.0, "Ctrl: roll moves the player", "%s, %.2f m" % [rolled, player.global_position.distance_to(rp)])
	await _frames(40)
	# --- health ---
	var hp0 := float(combat.get("hp"))
	player.call("take_hit", {"amount": 50.0, "kind": "light", "element": "", "source": front, "point": player.global_position, "dir": fwd, "knockback": 2.0, "stagger": 0.3})
	_check(is_equal_approx(float(combat.get("hp")), hp0 - 50.0), "take_hit lowers HP", "%.0f -> %.0f" % [hp0, float(combat.get("hp"))])
	await _frames(30)   # the hit's stagger ends first
	Input.action_press("guard")
	await _frames(5)
	var hp1 := float(combat.get("hp"))
	player.call("take_hit", {"amount": 50.0, "kind": "light", "source": front, "dir": fwd, "knockback": 0.0, "stagger": 0.0})
	Input.action_release("guard")
	_check(is_equal_approx(hp1 - float(combat.get("hp")), 15.0), "guard takes 30 %", "%.1f" % (hp1 - float(combat.get("hp"))))
	await _frames(20)
	player.call("take_hit", {"amount": 9999.0, "kind": "heavy", "source": front, "dir": fwd, "knockback": 0.0, "stagger": 1.0})
	_check(not bool(player.call("is_alive")), "0 HP knocks out")
	await _frames(300)
	_check(bool(player.call("is_alive")) and is_equal_approx(float(combat.get("hp")), float(combat.get("max_hp"))) and bool(player.get("controls_enabled")), "wakes with full HP", "hp %.0f at %s" % [float(combat.get("hp")), player.global_position])
	_check(player.global_position.z > 15.0, "wakes at the clearing", str(player.global_position))
	# back inside for the giant test
	player.global_position = Vector3(0, 0.2, 6)
	await _frames(30)
	# --- K: the giant ---
	var cap := player.get_node("capsule") as CollisionShape3D
	var boom: SpringArm3D = player.get("boom")
	var len_k := boom.spring_length
	var eye_k := (player.get("head") as Node3D).position.y
	var mo0 := int(ctl.get("moved_outside"))
	ctl.call("switch_to", "gorran_card")   # Oct 15: Gorran is an asset body since Oct 14 (K only walks the playable list)
	await _frames(20)
	var cap_g := cap.shape as CapsuleShape3D
	_check(str(ctl.get("current_id")) == "gorran_card", "switching to Gorran")
	_check(is_equal_approx(cap_g.height, 7.6) and is_equal_approx(cap_g.radius, 1.1), "giant capsule", "r %.2f h %.2f" % [cap_g.radius, cap_g.height])
	_check(boom.spring_length > len_k * 3.0 and (player.get("head") as Node3D).position.y > eye_k * 3.0, "giant camera boom and eye height", "boom %.1f -> %.1f" % [len_k, boom.spring_length])
	# build-1-40 A1: there is no garage to be too big for, so the giant stays where he switched (old pad, z 6)
	_check(int(ctl.get("moved_outside")) == mo0 and Vector2(player.global_position.x, player.global_position.z).distance_to(Vector2(0.0, 6.0)) < 1.0,
		"switching on the old garage pad keeps him there (no garage to move out of)", str(player.global_position))
	var gav := _avatar()
	var gsk: Skeleton3D = gav.get("skeleton")
	var head_y: float = gsk.get_bone_global_pose(gsk.find_bone("Head")).origin.y * gav.get("model").scale.y
	print("AVATAR info  Gorran stand-in %s, head at %.1f m" % [gav.get("using_standin"), head_y])
	await _frames(60)
	# build-1-40 A1 (2026-10-19): the garage and its door are gone; the giant walks onto the old garage pad and stays
	# on the ground there (the terrain hole under the old garage is filled when the hub starts)
	player.global_position = ctl.call("ground_at", Vector3(0, 0, 19.0))
	player.rotation.y = 0.0
	await _frames(20)
	player.set("auto_dir", Vector3(0, 0, -1))
	await _frames(240)
	player.set("auto_dir", Vector3.ZERO)
	await _frames(10)
	_check(player.global_position.z < 12.0 and absf(player.global_position.y) < 0.6 and player.is_on_floor(),
		"the giant walks onto the old garage pad and stays on the ground (no door, no hole)", "at %s" % str(player.global_position.snapped(Vector3.ONE * 0.01)))
	# giant walk animation and footstep quake
	var gseen: Dictionary = gav.get("states_seen")
	_check(gseen.has("walk"), "giant walks with the walk clip", str(gseen.keys()))
	# giant heavy: slam hits a target to the side
	player.global_position = ctl.call("ground_at", Vector3(0, 0, 26.0))
	await _frames(30)
	var side := _stub(player.global_position + player.global_transform.basis.x * 7.0)
	Input.action_press("attack")
	await _frames(30)
	Input.action_release("attack")
	await _frames(260)
	var sh: Array = side.get("hits")
	_check(str(combat.get("last_move")) == "gorran_heavy" and not sh.is_empty() and float(sh[-1].get("amount")) >= 100.0, "giant heavy ends in a ground slam area hit", "side hits %d" % sh.size())
	# back to Korvax (Oct 15: picked directly; K walks the playable list only)
	ctl.call("switch_to", "korvax_card")
	await _frames(20)
	var cap_k := cap.shape as CapsuleShape3D
	_check(str(ctl.get("current_id")) == "korvax_card" and cap_k.height < 2.5 and absf(boom.spring_length - len_k) < 0.01, "switching back restores Korvax", "h %.2f boom %.2f" % [cap_k.height, boom.spring_length])
	# --- god mode: no combat, no damage ---
	var god: Node = player.get_node("god_mode")
	god.call("set_flying", true)
	await _frames(5)
	var hp2 := float(combat.get("hp"))
	player.call("take_hit", {"amount": 40.0, "kind": "light", "source": front, "dir": fwd, "knockback": 0.0, "stagger": 0.0})
	var lm := str(combat.get("last_move"))
	await _tap("attack", 3)
	await _frames(10)
	_check(is_equal_approx(float(combat.get("hp")), hp2) and str(combat.get("move_id")) == "" and str(combat.get("last_move")) == lm, "flying: take_hit does nothing and F does nothing")
	_check(str(_avatar().get("state")) == "fly", "flying holds a calm pose", str(_avatar().get("state")))
	god.call("set_flying", false)
	await _frames(60)
	# --- the card station picker ---
	var use := _card_station(hub, ctl)   # A1: the garage's card station is gone (see _card_station)
	_check(use != null and use.is_in_group(&"usable"), "card station use (mounted by the test) is usable")
	if use:
		use.call("use")
		await process_frame
		var picker := root.get_node_or_null("character_picker")
		_check(picker != null and picker.find_child("card_gorran_card", true, false) != null, "picker shows the cards")
		if picker:
			picker.call("choose", "gorran_card")
			await _frames(5)
			_check(str(ctl.get("current_id")) == "gorran_card" and bool(player.get("controls_enabled")), "picking a card switches")
	_finish()


var _k_all_was := false


func _finish() -> void:
	if root.get_node_or_null("Settings"):
		root.get_node("Settings").call("set_v", "k_cycles_all", _k_all_was)
	Engine.time_scale = 1.0
	print("AVATAR RESULT %s" % ("PASS" if fails == 0 else "FAIL"))
	root.get_node("SettingsRegistry").call("set_value", "adventure_combat", true)   # v4.0: back to the default for later suites
	quit(0 if fails == 0 else 1)


## build-1-40 A1 (2026-10-19): the garage and its card station are gone. The station's use script (card_station.gd)
## still opens the body chooser, so the test mounts one on its own in the hub.
func _card_station(where: Node, controller: Node) -> Node3D:
	var u: Node3D = load("res://scripts/avatar/card_station.gd").new()
	u.name = "character_picker_use"
	u.set("controller", controller)
	where.add_child(u)
	return u
