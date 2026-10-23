extends Node3D
## A monster of the far zones (life_v3, Claude, Oct 11, 2026). Follows the combat contract (VISION_CHARACTERS
## section 7): it is in group "combat_target" with take_hit(hit), is_alive(), hit_radius and the signals
## hit_taken / died. It roams its zone, notices the player (about 20 m), warns first (a roar), then chases and
## attacks with a clear wind-up; at the hit time it checks the player's distance and angle (no physics) and
## calls player.take_hit(hit) when the player has it. It never attacks a flying (god mode) player. Hit, it
## flashes and staggers; at low health it flees; at zero it dies, and after a few minutes it comes back
## somewhere else in its zone. A health bar shows over it once it is hurt. Numbers: res://data/life/monsters.json.
## wildlife (Oct 13, 2026): temper (aggressive / skittish / passive / defensive / ambush), hover_m for flyers and
## floaters, rooted plants, tint on any model (tint_any), a per-kind yaw, a leash (chased too far from home: walk
## back, heal, forget), a procedural gait for models without clips, a garage keep-out, slow thinking when frozen.
## creature-behaviour fix (Oct 14, 2026), temper rules (Tyler: aggressive monsters attack until they win or lose; only
## docile creatures shy away): aggressive, territorial and ambush kinds never flee (every way into FLEE goes through
## _enter, which refuses it for them); defensive kinds may break off below 10 %; passive and skittish run as before.
## New temper "territorial": attacks when you come within notice range, chases only on a short leash (chase_leash_m
## from where it engaged), never flees. Level of detail from the spawner (set_lod): far and calm monsters think on their
## own staggered beat and glide smoothly in between, and their clip keeps looping at that rate (a cheap manual advance)
## instead of freezing. World bosses always think every frame and walk a roam loop from data/life/boss_roams.json:
## wander at home, then out through the waypoints (snapped to the ground like spawns) and back home; that file's quiet
## zones shrink a boss's notice range and keep it out of a circle (the demon near the quest trail).

signal hit_taken(hit: Dictionary)
signal died(target: Node)
signal respawned(target: Node)
signal retired(target: Node)       # wildlife: a dead monster that the spawner manages is gone for good (the spawner picks a new one)

const U := preload("res://scripts/ambient/ambient_util.gd")
const NEVER_FLEE := ["aggressive", "territorial", "ambush"]
const ROAMS := "res://data/life/boss_roams.json"
enum State { ROAM, ROAR, CHASE, WINDUP, RECOVER, STAGGER, FLEE, DEAD, LEASH }

const TELE := preload("res://scripts/combat/telegraph.gd")
var kind: String = ""
var cfg: Dictionary = {}
var hab: RefCounted
var zone: Dictionary = {}
var zone_centre: Vector3
var zone_radius: float = 110.0
var model: Node3D
var ap: AnimationPlayer
var hp: float = 100.0
var max_hp: float = 100.0
var hit_radius: float = 1.5
var state: int = State.ROAM
var animating: bool = true
var attacks_made: int = 0          # tests read these
var hits_landed: int = 0
var windups_completed: int = 0     # v4.0 (bugs40): wind-ups that struck / that a staggering hit interrupted
var windups_interrupted: int = 0
var deaths: int = 0
var respawns: int = 0
var respawn_scale: float = 1.0     # tests shorten the wait
var managed: bool = false          # wildlife: the spawner owns respawns (a dead monster retires instead of coming back as the same kind)
var temper: String = "aggressive"
var size_tier: String = "medium"
var level: int = 1
var hover_m: float = 0.0
var rooted: bool = false
var garage_keep_m: float = 0.0     # monsters never step closer than this to the garage (set by the spawner)
var leashes: int = 0               # tests read it
var _leash_m: float = 160.0
var _clock: float = 0.0
var _moved: bool = false
var _has_walk: bool = false
var _t: float = 0.0
var _goal: Vector3
var _rng := RandomNumberGenerator.new()
var _target: Node3D
var _tint: Material
var _flash: Material
var _flash_t: float = 0.0
var _bar: Node3D
var _bar_fill: MeshInstance3D
var _scale: float = 1.0
var _bob: Node3D                   # inner pivot for the made-up roar / lunge / wobble when clips are missing
var _clip_attack: bool = false
var _clip_roar: bool = false
var flee_blocked: int = 0          # tests read it: times a never-flee kind was asked to flee and refused
var is_boss: bool = false
var lod_full: bool = true          # level of detail (set_lod, from the spawner): true = think and animate every frame
var lod_interval: float = 0.2      # far: seconds between thoughts
var lod_anim: bool = true          # far: keep the clip looping at that rate (false: hold the pose)
var route_legs: int = 0            # tests read it: boss roam waypoints reached
var _lod_set: bool = false
var _lod_acc: float = 0.0
var _anim_acc: float = 0.0
var lod_anim_step: float = 0.1     # far: seconds between clip advances
var _gliding: bool = false
var _g_from: Vector3
var _g_to: Vector3
var _g_yaw_from: float = 0.0
var _g_yaw_to: float = 0.0
var _g_t: float = 0.0
var _engage_at: Vector3            # where it took up a fight (territorial chase leash; a roaming boss walks back here)
var _leash_to: Vector3             # where a leash walk goes: home, or the engage spot for a boss out on its loop
var _walk_steep: bool = false      # bosses: any dry ground, steep or not
var _route: Array = []             # boss roam loop: ground-snapped waypoints (Vector3)
var _route_i: int = -1             # -1 = wandering at home; _route.size() = on the way home
var _home_t: float = 0.0
var _stop_t: float = 0.0
var _route_best: float = 1e9
var _route_stuck: float = 0.0
var _roam_cfg: Dictionary = {}
var _quiet: Array = []             # [centre, radius, notice_m, lose_m, no_enter_m] per quiet zone


func setup(kind_name: String, c: Dictionary, z: Dictionary, h: RefCounted, model_path: String, seed_v: int, fade_s: float) -> void:
	kind = kind_name
	cfg = c
	hab = h
	zone = z
	zone_centre = h.v3(z.get("centre", [0, 0, 0]))
	zone_radius = float(z.get("radius", 110.0))
	name = "monster_%s_%s" % [kind, str(z.get("id", ""))]
	_rng.seed = seed_v
	temper = str(c.get("temper", "aggressive"))
	size_tier = str(c.get("size", "medium"))
	hover_m = float(c.get("hover_m", 0.0))
	rooted = bool(c.get("rooted", false))
	is_boss = bool(c.get("world_boss", false))
	_walk_steep = bool(c.get("walk_steep", false))
	_leash_m = float(c.get("leash_m", maxf(zone_radius * 1.6, 40.0)))
	var lb: Array = c.get("level_band", [1, 1])
	level = _rng.randi_range(int(lb[0]), int(lb[1])) if lb.size() >= 2 else 1
	max_hp = float(c.get("hp", 100.0))
	hp = max_hp
	hit_radius = float(c.get("hit_radius", 1.5))
	_scale = float((c.get("model_scale", {}) as Dictionary).get(model_path, c.get("scale", 1.0)))
	add_to_group(&"combat_target")
	add_to_group(&"ambient_monster")
	_bob = Node3D.new()
	_bob.name = "body"
	add_child(_bob)
	model = U.instance_model(model_path)
	if model:
		_bob.add_child(model)
		ap = U.find_ap(model)
		if ap and c.has("anim_speeds"):
			ap.set_meta(&"anim_speeds", c["anim_speeds"])
		_clip_attack = ap != null and ap.has_animation(&"attack")
		_clip_roar = ap != null and ap.has_animation(&"roar")
		_has_walk = ap != null and (ap.has_animation(&"walk") or ap.has_animation(&"run"))
		model.rotation.y = deg_to_rad(float(c.get("yaw_deg", 0.0)))   # per kind: a model that faces the wrong way
		var tc: Array = c.get("tint", [])
		# stand-ins borrow a gentle beast's body: a tint marks them as monsters (new models keep their colours,
		# unless the kind says tint_any: colour variants of one model, e.g. ember_hound = rift_hound tinted)
		if tc.size() == 3 and (model_path.contains("/creatures/") or bool(c.get("tint_any", false))):
			_tint = U.tint_material(Color(float(tc[0]), float(tc[1]), float(tc[2])))
			U.set_overlay(model, _tint)
	_flash = U.flash_material()
	_make_bar()
	var by: Variant = (c.get("bar_y", {}) as Dictionary).get(model_path)
	if by != null:
		_bar.position.y = float(by)
	if model:
		load("res://scripts/bosses/paint_skin.gd").call("apply", model)   # vertex-painted creatures (M_Beast_Paint)
	if model and bool(c.get("world_boss", false)):
		# world bosses: rift shaders, aura, stomp / fire moves (look/boss, scripts/bosses)
		var bfx: Script = load("res://scripts/bosses/world_boss_fx.gd")
		if bfx:
			bfx.call("attach", self, model, kind_name, _scale, c)
	_place(zone_centre)
	_goal = position
	_leash_to = zone_centre
	_engage_at = position
	if is_boss:
		_load_roam()
	U.play(ap, ["idle"], true, 0.0, true)
	if model:
		U.grow_in(_bob, _scale, fade_s)
	else:
		_bob.scale = Vector3.ONE * _scale


func _place(p: Vector3) -> void:
	position = Vector3(p.x, hab.ground_y(p.x, p.z) + _hover_now(), p.z)


## Height above the ground: floaters and flyers hover when roaming and come down to strike.
func _hover_now() -> float:
	if hover_m <= 0.0:
		return 0.0
	if state == State.CHASE or state == State.WINDUP or state == State.RECOVER or state == State.ROAR:
		return float(cfg.get("hover_attack_m", hover_m))
	return hover_m


func _make_bar() -> void:
	_bar = Node3D.new()
	_bar.name = "health_bar"
	_bar.position = Vector3(0.0, 2.6 * _scale + 0.4, 0.0)
	_bar.visible = false
	add_child(_bar)
	var back := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(1.5, 0.16)
	back.mesh = q
	var bm := StandardMaterial3D.new()
	bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bm.albedo_color = Color(0.09, 0.07, 0.13)
	bm.no_depth_test = true
	bm.render_priority = 1
	back.material_override = bm
	back.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bar.add_child(back)
	_bar_fill = MeshInstance3D.new()
	var fq := QuadMesh.new()
	fq.size = Vector2(1.4, 0.09)
	fq.center_offset = Vector3(0.7, 0.0, 0.001)
	_bar_fill.mesh = fq
	_bar_fill.position = Vector3(-0.7, 0.0, 0.0)
	var fm := StandardMaterial3D.new()
	fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fm.albedo_color = Color(1.0, 0.3, 0.42)
	fm.no_depth_test = true
	fm.render_priority = 2
	_bar_fill.material_override = fm
	_bar_fill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bar.add_child(_bar_fill)


func is_alive() -> bool:
	return state != State.DEAD


## Level of detail from the spawner: full = think and animate every frame; otherwise think every `interval` seconds on
## its own beat and glide in between; anim = keep the clip looping at that rate (false: hold the pose).
func set_lod(full: bool, interval: float, anim: bool = true, anim_step: float = 0.1) -> void:
	lod_interval = maxf(interval, 0.02)
	lod_anim_step = maxf(anim_step, 0.0)
	if not _lod_set:
		_lod_set = true
		_lod_acc = randf() * lod_interval   # its own phase: a group never thinks on the same frame
		_anim_acc = randf() * lod_anim_step
	elif full == lod_full and anim == lod_anim:
		return
	lod_full = full
	lod_anim = anim
	animating = full
	U.set_lod_anim(ap, full, anim)


## Old switch (kept for callers that only know on/off): off now means the cheap far mode, not a frozen pose.
func set_animating(on: bool) -> void:
	set_lod(on, lod_interval, true)


func animated_count() -> int:
	return 1 if lod_full and state != State.DEAD else 0


func cheap_count() -> int:
	return 1 if (not lod_full and lod_anim and state != State.DEAD) else 0


func lod_cost() -> int:
	return 1


## Calm and far: roaming, walking home or running off, not hit just now, not a boss.
func _lod_calm() -> bool:
	return not lod_full and not is_boss and _flash_t <= 0.0 and (state == State.ROAM or state == State.LEASH or state == State.FLEE)


## Far: the clip advances every lod_anim_step seconds (cheap; about 10 poses a second) instead of every frame.
func _anim_tick(delta: float) -> void:
	if ap == null or not lod_anim:
		return
	_anim_acc += delta
	if _anim_acc >= lod_anim_step:
		ap.advance(_anim_acc)
		_anim_acc = 0.0


func _glide_finish() -> void:
	global_position = _g_to
	rotation.y = _g_yaw_to
	_gliding = false


## The combat contract: a hit from the player (or anything else).
func take_hit(hit: Dictionary) -> void:
	if state == State.DEAD:
		return
	if _gliding:
		_glide_finish()
	var amount := float(hit.get("amount", 0.0))
	hp = maxf(hp - amount, 0.0)
	_flash_t = 0.12
	if model:
		U.set_overlay(model, _flash)
	_bar.visible = true
	_bar_fill.scale.x = maxf(hp / max_hp, 0.001)
	var src := hit.get("source") as Node3D
	if src and src.is_in_group(&"player"):
		if _target == null or state == State.ROAM:
			_engage()
		_target = src
	var dir: Vector3 = hit.get("dir", Vector3.ZERO)
	var kb := float(hit.get("knockback", 0.0))
	if kb > 0.0 and dir.length() > 0.01:
		var p := position + LifeUtil.flat(dir).normalized() * minf(kb * 0.15, 1.5)
		if hab.is_dry(p.x, p.z):
			_place(p)
	hit_taken.emit(hit)
	if hp <= 0.0:
		_die()
		return
	if state == State.LEASH:
		return   # walking home: only flashes
	if temper == "passive" or temper == "skittish":
		# wildlife: gentle kinds run when hurt instead of fighting
		_target = null
		_enter(State.FLEE, float(cfg.get("flee_s", 6.0)))
		U.play(ap, ["run", "walk"])
		return
	if hp / max_hp <= _flee_below():
		# only defensive kinds get here (aggressive, territorial and ambush: _flee_below() is 0, they fight to the end)
		_enter(State.FLEE, float(cfg.get("flee_s", 6.0)))
		U.play(ap, ["run", "walk"])
		return
	var st := maxf(float(hit.get("stagger", 0.0)), float(cfg.get("stagger_s", 0.4)))
	# v4.0 (bugs40): a light hit during the wind-up only flashes, so the wind-up plays on and strikes (the hit clip
	# used to replace the attack clip while the state kept counting down); a staggering hit interrupts it cleanly:
	# the reared-back pose is reset and the interrupt is counted, then the monster staggers
	if state == State.WINDUP:
		if float(hit.get("stagger", 0.0)) <= 0.0:
			return
		windups_interrupted += 1
		_reset_pose()
	_enter(State.STAGGER, st)
	U.play(ap, ["hit"], false, 0.05)


## v4.0 (bugs40): back to the neutral pose (after a wind-up or a stagger shake).
func _reset_pose() -> void:
	_bob.rotation = Vector3.ZERO
	_bob.position.z = 0.0


func _die() -> void:
	deaths += 1
	_enter(State.DEAD, float(cfg.get("respawn_s", 180.0)) * respawn_scale)
	_bar.visible = false
	remove_from_group(&"combat_target")
	if ap and ap.has_animation(&"death"):
		U.play(ap, ["death"], false, 0.1)
	if hover_m > 0.0:
		# a flyer falls to the ground
		create_tween().tween_property(self, "position:y", hab.ground_y(position.x, position.z), 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	var tw := create_tween()
	tw.tween_property(_bob, "rotation:z", 1.4, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_interval(1.6)
	tw.tween_property(_bob, "scale", Vector3.ONE * 0.01, 0.8)
	tw.tween_callback(func() -> void: _bob.visible = false)
	died.emit(self)


func _respawn() -> void:
	# somewhere else in its zone: a dry, walkable spot away from where it fell
	var spot := zone_centre
	for _i in 24:
		var a := _rng.randf() * TAU
		var d := _rng.randf_range(20.0, zone_radius)
		var q := zone_centre + Vector3(cos(a) * d, 0.0, sin(a) * d)
		if hab.habitat(q.x, q.z) != "" and LifeUtil.flat_distance(q, position) > 15.0:
			spot = q
			break
	_place(spot)
	hp = max_hp
	_bar_fill.scale.x = 1.0
	_bob.rotation = Vector3.ZERO
	_bob.visible = true
	_target = null
	if model:
		U.set_overlay(model, _tint)
	add_to_group(&"combat_target")
	respawns += 1
	_enter(State.ROAM, _rng.randf_range(1.0, 3.0))
	U.play(ap, ["idle"])
	U.grow_in(_bob, _scale, 1.5)
	respawned.emit(self)


func _enter(s: int, seconds: float) -> void:
	if s == State.FLEE and _never_flees():
		# temper rule: these kinds never run; whatever asked, they keep fighting (or go back to roaming)
		flee_blocked += 1
		s = State.CHASE if _target != null else State.ROAM
		seconds = 0.0
	state = s
	_t = seconds


func _never_flees() -> bool:
	return temper in NEVER_FLEE or is_boss


## Health share below which it breaks off: 0 for aggressive, territorial, ambush and bosses; at most 10 % for defensive.
func _flee_below() -> float:
	if _never_flees():
		return 0.0
	if temper == "defensive":
		return minf(float(cfg.get("flee_below", 0.1)), 0.1)
	return float(cfg.get("flee_below", 0.25))


## It takes up a fight: remember where (a territorial kind guards only its patch; a boss on its loop walks back here).
func _engage() -> void:
	_engage_at = global_position


func _player_ok(p: Node3D) -> bool:
	if p == null or not is_instance_valid(p):
		return false
	if p.has_method("is_alive") and not bool(p.call("is_alive")):
		return false
	var god := p.get_node_or_null(^"god_mode")
	if god:
		var f: Variant = god.get("flying")
		if f is bool and f:
			return false
	return true


func _process(delta: float) -> void:
	if _flash_t > 0.0:
		_flash_t -= delta
		if _flash_t <= 0.0 and model:
			U.set_overlay(model, _tint)
	if _bar.visible:
		var cam := get_viewport().get_camera_3d()
		if cam:
			var to := cam.global_position - _bar.global_position
			to.y = 0.0
			if to.length() > 0.01:
				_bar.global_rotation = Vector3(0.0, atan2(to.x, to.z), 0.0)
	_clock += delta
	# creature-behaviour fix (Oct 14): far and calm, it thinks on its own beat (lod_interval, phase picked at random in
	# set_lod so a group never lurches together) and glides from where the eye sees it to where the last thought put it
	if _lod_calm():
		_lod_acc += delta
		if _lod_acc >= lod_interval:
			var dt := _lod_acc
			_lod_acc = 0.0
			var vis := global_position
			var vyaw := rotation.y
			if _gliding:
				global_position = _g_to   # think from the true spot
				rotation.y = _g_yaw_to
			_think(dt)
			_g_from = vis
			_g_to = global_position
			_g_yaw_from = vyaw
			_g_yaw_to = rotation.y
			_g_t = 0.0
			_gliding = true
			global_position = vis
			rotation.y = vyaw
		_anim_tick(delta)
		if _gliding:
			_g_t += delta
			var f := clampf(_g_t / lod_interval, 0.0, 1.0)
			global_position = _g_from.lerp(_g_to, f)
			rotation.y = lerp_angle(_g_yaw_from, _g_yaw_to, f)
		_gait()
		return
	if _gliding:
		_glide_finish()
	if not lod_full:
		_anim_tick(delta)   # far but busy (fighting, dying): the clip still moves
	_think(delta)


## One thought: the state machine (every frame when near or busy, on its beat when far and calm).
func _think(delta: float) -> void:
	_t -= delta
	if state == State.DEAD:
		if _t <= 0.0:
			if managed:
				set_process(false)
				retired.emit(self)
				leave()
			else:
				_respawn()
		return
	_moved = false
	if hover_m > 0.0 and state != State.ROAM:
		_settle_y(delta)
	var pl := LifeUtil.player(get_tree())
	var ok := _player_ok(pl)
	var d := LifeUtil.flat_distance(pl.global_position, global_position) if pl else 1e9
	match state:
		State.ROAM:
			if _route.is_empty() and LifeUtil.flat_distance(global_position, zone_centre) > _leash_m:
				_start_leash()
				return
			if hover_m > 0.0:
				_settle_y(delta)
			if ok and rooted:
				# a rooted ambusher (snap bloom) only strikes what comes within its reach
				if d <= float(cfg.get("reach_m", 2.6)) * 0.9:
					_target = pl
					_face(pl.global_position, 1.0)
					_enter(State.WINDUP, float(cfg.get("windup_s", 0.8)))
					TELE.on(self, float(cfg.get("windup_s", 0.8)), float(cfg.get("reach_m", 2.6)), hit_radius * 2.0)   # Oct 15: attack warning
					attacks_made += 1
					U.play(ap, ["attack", "idle"], false, 0.1)
				return
			if ok and d < _notice_m():
				if temper == "skittish":
					_target = null
					_enter(State.FLEE, float(cfg.get("flee_s", 6.0)))
					U.play(ap, ["run", "walk"])
					return
				if temper == "aggressive" or temper == "ambush" or temper == "territorial":
					_engage()
					_target = pl
					_face(pl.global_position, 1.0)
					_enter(State.ROAR, float(cfg.get("roar_s", 1.3)))
					U.play(ap, ["roar", "idle"], false, 0.1)
					return
			# passive and defensive kinds ignore the player until hit
			if _route.is_empty():
				_roam(delta)
			else:
				_boss_roam(delta)
		State.ROAR:
			if ok:
				_face(pl.global_position, delta * 6.0)
			if not _clip_roar:
				var k := 1.0 - clampf(_t / float(cfg.get("roar_s", 1.3)), 0.0, 1.0)
				_bob.position.y = sin(k * PI * 6.0) * 0.06 * _scale
				_bob.rotation.x = -sin(k * PI) * 0.35
			if _t <= 0.0:
				_bob.position.y = 0.0
				_bob.rotation.x = 0.0
				_enter(State.CHASE, 0.0)
				U.play(ap, ["run", "walk"])
		State.CHASE:
			if LifeUtil.flat_distance(global_position, _chase_home()) > _leash_m:
				_start_leash()   # chased too far from home: walk back, heal, forget
				return
			var cl := float(cfg.get("chase_leash_m", 0.0))
			if cl > 0.0 and LifeUtil.flat_distance(global_position, _engage_at) > cl:
				_start_leash()   # territorial: it only guards its own patch
				return
			if not ok or d > _lose_m():
				_target = null
				_enter(State.ROAM, 2.0)
				U.play(ap, ["walk", "idle"])
				return
			_face(pl.global_position, delta * 6.0)
			if d <= float(cfg.get("reach_m", 2.6)) * 0.9:
				_enter(State.WINDUP, float(cfg.get("windup_s", 0.8)))
				TELE.on(self, float(cfg.get("windup_s", 0.8)), float(cfg.get("reach_m", 2.6)), hit_radius * 2.0)   # Oct 15: attack warning
				attacks_made += 1
				U.play(ap, ["attack", "idle"], false, 0.1)
				return
			_move_toward(pl.global_position, float(cfg.get("speed_chase", 4.0)), delta)
		State.WINDUP:
			# the wind-up: rear back (clear to read), then strike at the end
			var k := 1.0 - clampf(_t / float(cfg.get("windup_s", 0.8)), 0.0, 1.0)
			if not _clip_attack:
				_bob.rotation.x = -0.4 * k
				_bob.position.z = -0.4 * k * _scale
			if ok:
				_face(pl.global_position, delta * 3.0)
			if _t <= 0.0:
				windups_completed += 1
				_strike(pl if ok else null)
				_enter(State.RECOVER, float(cfg.get("recover_s", 1.0)))
		State.RECOVER:
			_bob.rotation.x = lerpf(_bob.rotation.x, 0.0, 1.0 - exp(-6.0 * delta))
			_bob.position.z = lerpf(_bob.position.z, 0.0, 1.0 - exp(-6.0 * delta))
			if _t <= 0.0:
				_enter(State.CHASE, 0.0)
				U.play(ap, ["run", "walk"])
		State.STAGGER:
			_bob.rotation.z = sin(_t * 30.0) * 0.08
			if _t <= 0.0:
				_reset_pose()
				_enter(State.CHASE if ok and _target else State.ROAM, 0.0)
				U.play(ap, ["run", "walk"])
		State.FLEE:
			if pl:
				var away := LifeUtil.flat(global_position - pl.global_position).normalized()
				_move_toward(global_position + away * 6.0, float(cfg.get("speed_chase", 4.0)) * 0.9, delta)
			if _t <= 0.0:
				_enter(State.ROAM, 3.0)
				U.play(ap, ["walk", "idle"])
		State.LEASH:
			# wildlife leash: ignore the player, heal on the way, walk home; stuck for 40 s = put back home
			hp = minf(max_hp, hp + max_hp * 0.2 * delta)
			_bar_fill.scale.x = maxf(hp / max_hp, 0.001)
			_move_toward(_leash_to, float(cfg.get("speed_chase", 4.0)) * 1.1, delta)
			var home_d := LifeUtil.flat_distance(global_position, _leash_to)
			if home_d < zone_radius * 0.4 or _t <= 0.0:
				if home_d >= zone_radius * 0.4:
					_place(_leash_to)
				hp = max_hp
				_bar.visible = false
				_reset_pose()
				_enter(State.ROAM, 2.0)
				U.play(ap, ["idle"])
	_gait()


func _start_leash() -> void:
	leashes += 1
	_leash_to = _chase_home()
	_target = null
	_enter(State.LEASH, 40.0)
	U.play(ap, ["run", "walk"])


## Hovering kinds drift to their height (the terrain under them changes).
func _settle_y(delta: float) -> void:
	var ty: float = hab.ground_y(global_position.x, global_position.z) + _hover_now()
	position.y = lerpf(position.y, ty, 1.0 - exp(-4.0 * delta))


## Models without walk clips (the Blender wild kit) get a made-up hop while they move, and floaters bob.
func _gait() -> void:
	if state == State.DEAD or state == State.STAGGER or state == State.WINDUP or state == State.RECOVER or state == State.ROAR:
		return
	if _moved and not _has_walk:
		_bob.position.y = absf(sin(_clock * 8.0)) * 0.08 * _scale
		_bob.rotation.z = sin(_clock * 8.0) * 0.04
	elif hover_m > 0.0:
		_bob.position.y = sin(_clock * 1.6) * 0.15
		_bob.rotation.z = lerpf(_bob.rotation.z, 0.0, 0.2)
	else:
		_bob.position.y = lerpf(_bob.position.y, 0.0, 0.3)
		_bob.rotation.z = lerpf(_bob.rotation.z, 0.0, 0.3)


func _strike(pl: Node3D) -> void:
	# lunge forward (made-up when the model has no attack clip)
	if not _clip_attack:
		var tw := create_tween()
		tw.tween_property(_bob, "position:z", 0.7 * _scale, 0.08)
		tw.parallel().tween_property(_bob, "rotation:x", 0.25, 0.08)
	if pl == null:
		return
	var to := LifeUtil.flat(pl.global_position - global_position)
	var fwd := Vector3(sin(rotation.y), 0.0, cos(rotation.y))
	var reach := float(cfg.get("reach_m", 2.6))
	var cone := deg_to_rad(float(cfg.get("cone_deg", 70.0))) * 0.5
	if to.length() > reach or fwd.angle_to(to.normalized()) > cone:
		return
	if pl.has_method("take_hit"):
		var hit := {"amount": float(cfg.get("damage", 10.0)), "kind": "heavy", "element": "", "source": self,
			"point": pl.global_position + Vector3.UP, "dir": to.normalized(), "knockback": float(cfg.get("knockback", 4.0)),
			"stagger": float(cfg.get("stagger", 0.3))}
		pl.call("take_hit", hit)
		hits_landed += 1
		var ca: Node = get_tree().get_first_node_in_group(&"campaign_audio")   # build-1-40 audio pass 1: the spatial impact
		if ca != null:
			ca.call("impact", pl.global_position + Vector3.UP, float(cfg.get("windup_s", 0.8)) >= 1.1)


func _roam(delta: float) -> void:
	if rooted or temper == "ambush":
		return   # ambushers and plants wait where they are
	if _t > 0.0:
		return
	var to := LifeUtil.flat(_goal - global_position)
	if to.length() < 0.6:
		_t = _rng.randf_range(2.0, 6.0)
		U.play(ap, ["idle"])
		for _i in 8:
			var a := _rng.randf() * TAU
			var r := _rng.randf_range(5.0, zone_radius * 0.8)
			var q := zone_centre + Vector3(cos(a) * r, 0.0, sin(a) * r)
			if hab.habitat(q.x, q.z) != "" and not _too_close_to_garage(q):
				_goal = q
				break
		return
	if ap and ap.current_animation != "walk":
		U.play(ap, ["walk"])
	_move_toward(_goal, float(cfg.get("speed_walk", 1.2)), delta)


func _move_toward(goal: Vector3, speed: float, delta: float) -> void:
	var to := LifeUtil.flat(goal - global_position)
	if to.length() < 0.05:
		return
	if rooted:
		return
	var np := global_position + to.normalized() * minf(speed * delta, to.length())
	var blocked: bool = (not hab.is_dry(np.x, np.z)) if _walk_steep else (hab.habitat(np.x, np.z) == "" and not hab.has_flag(np.x, np.z, 8))
	if blocked:
		_goal = global_position
		return
	# nothing hostile near the garage: never step closer than the keep-out
	if garage_keep_m > 0.0 and _too_close_to_garage(np) and LifeUtil.flat_distance(np, Vector3.ZERO) < LifeUtil.flat_distance(global_position, Vector3.ZERO):
		_goal = global_position
		if state == State.CHASE:
			_target = null
			_enter(State.LEASH, 40.0)
		return
	# a boss's quiet zone: never steps into its no-go circle (the demon and the quest trail)
	if not _quiet.is_empty() and _no_go(np) and not _no_go(global_position):
		_goal = global_position
		if state == State.CHASE:
			_start_leash()
		return
	_moved = true
	np.y = lerpf(global_position.y, hab.ground_y(np.x, np.z) + _hover_now(), 1.0 - exp(-10.0 * delta))
	global_position = np
	_face(goal, delta * 4.0)


func _too_close_to_garage(p: Vector3) -> bool:
	return garage_keep_m > 0.0 and LifeUtil.flat_distance(p, Vector3.ZERO) < garage_keep_m


func _face(p: Vector3, k: float) -> void:
	var to := LifeUtil.flat(p - global_position)
	if to.length() > 0.05:
		rotation.y = lerp_angle(rotation.y, U.yaw(to), clampf(k, 0.0, 1.0))


# --- world bosses: the roam loop (data/life/boss_roams.json) ------------------------------------------------------------

## Reads this boss's loop. Waypoints snap to the ground the same way spawns do (hab.ground_y). Without the file or an
## entry the boss just wanders at home.
func _load_roam() -> void:
	if not FileAccess.file_exists(ROAMS):
		return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(ROAMS))
	if not (d is Dictionary):
		return
	_roam_cfg = ((d as Dictionary).get("bosses", {}) as Dictionary).get(kind, {})
	if _roam_cfg.is_empty():
		return
	var h: Array = _roam_cfg.get("home", [])
	if h.size() >= 2:
		zone_centre = _snap(float(h[0]), float(h[1]))
		zone_radius = float(_roam_cfg.get("home_radius_m", zone_radius))
		_leash_to = zone_centre
	_leash_m = float(_roam_cfg.get("leash_m", _leash_m))
	for w: Variant in _roam_cfg.get("loop", []):
		if w is Dictionary and (w as Dictionary).has("at"):
			var a: Array = (w as Dictionary)["at"]
			_route.append(_snap(float(a[0]), float(a[1])))
	for q: Variant in _roam_cfg.get("quiet_zones", []):
		if q is Dictionary:
			var qd: Dictionary = q
			var c: Array = qd.get("centre", [0, 0])
			_quiet.append([Vector3(float(c[0]), 0.0, float(c[1])), float(qd.get("radius_m", 0.0)), float(qd.get("notice_m", 30.0)),
				float(qd.get("lose_m", 60.0)), float(qd.get("no_enter_m", 0.0))])
	_home_t = _range_s("home_wander_s", 120.0)


func _snap(x: float, z: float) -> Vector3:
	return Vector3(x, hab.ground_y(x, z), z)


## A number from the roam data that may be a [min, max] range.
func _range_s(key: String, def: float) -> float:
	var r: Variant = _roam_cfg.get(key, def)
	if r is Array and (r as Array).size() >= 2:
		return _rng.randf_range(float(r[0]), float(r[1]))
	return float(r)


## A leash runs back to home, or (a boss out on its loop) to where it took up the fight.
func _chase_home() -> Vector3:
	return _engage_at if not _route.is_empty() else zone_centre


## The loop: wander at home for home_wander_s, then walk to each waypoint in turn (resting stop_s at each), then home.
## A waypoint it can't get closer to for stuck_s is skipped.
func _boss_roam(delta: float) -> void:
	if _route_i < 0:
		_home_t -= delta
		if _home_t > 0.0:
			_roam(delta)
			return
		_set_leg(0)
		return
	if _stop_t > 0.0:
		_stop_t -= delta
		if _stop_t <= 0.0:
			_set_leg(_route_i + 1)
		return
	var home_leg := _route_i >= _route.size()
	var target: Vector3 = zone_centre if home_leg else _route[_route_i]
	var d := LifeUtil.flat_distance(global_position, target)
	if d < float(_roam_cfg.get("arrive_m", 10.0)):
		U.play(ap, ["idle"])
		if home_leg:
			_route_i = -1
			_home_t = _range_s("home_wander_s", 120.0)
			_goal = global_position
		else:
			route_legs += 1
			_stop_t = _range_s("stop_s", 25.0)
		return
	if d < _route_best - 1.0:
		_route_best = d
		_route_stuck = 0.0
	else:
		_route_stuck += delta
		if _route_stuck > float(_roam_cfg.get("stuck_s", 25.0)):
			if home_leg:
				_place(zone_centre)   # can't find the way home: back home out of the blue (rare)
			else:
				_set_leg(_route_i + 1)
			return
	if ap and ap.current_animation != "walk":
		U.play(ap, ["walk"])
	_move_toward(target, float(cfg.get("speed_walk", 1.2)), delta)


func _set_leg(i: int) -> void:
	_route_i = i
	_route_best = 1e9
	_route_stuck = 0.0
	_stop_t = 0.0


func _quiet_at(p: Vector3) -> Array:
	for q: Array in _quiet:
		if LifeUtil.flat_distance(p, q[0]) < float(q[1]):
			return q
	return []


## Notice / lose distance, smaller inside a quiet zone (so a boss near a trail stays a small danger).
func _notice_m() -> float:
	var n := float(cfg.get("notice_m", 20.0))
	if _quiet.is_empty():
		return n
	var q := _quiet_at(global_position)
	return minf(n, float(q[2])) if not q.is_empty() else n


func _lose_m() -> float:
	var n := float(cfg.get("lose_m", 38.0))
	if _quiet.is_empty():
		return n
	var q := _quiet_at(global_position)
	return minf(n, float(q[3])) if not q.is_empty() else n


func _no_go(p: Vector3) -> bool:
	for q: Array in _quiet:
		if float(q[4]) > 0.0 and LifeUtil.flat_distance(p, q[0]) < float(q[4]):
			return true
	return false


func leave() -> void:
	set_process(false)
	remove_from_group(&"combat_target")
	var tw := create_tween()
	tw.tween_property(_bob, "scale", Vector3.ONE * 0.01, 0.5)
	tw.tween_callback(queue_free)
