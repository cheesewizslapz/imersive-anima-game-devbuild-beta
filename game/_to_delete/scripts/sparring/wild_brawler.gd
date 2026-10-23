extends "res://scripts/sparring/sparring_target.gd"
## Sparring Grounds wild brawler (sparring helper, Oct 11, 2026): one of the hub's beast models, re-used as a
## fighter that lives only inside the grounds (the hub's own herds are left alone). It idles at home, chases
## the player when they come close, rears back and strikes in a cone in front (through player.take_hit, never a
## flying god-mode player), recoils when hit (a procedural lean and shove on top of its walk and run clips),
## dies (tips over and sinks) and comes back at home after a while.
## Numbers: data/sparring/targets.json "brawler" plus its "kinds" entry.

enum State { IDLE, CHASE, WINDUP, STRIKE, COOLDOWN, STAGGER, RETURN, DEAD }

const TELE := preload("res://scripts/combat/telegraph.gd")
var state: int = State.IDLE
var strikes: int = 0
var respawns: int = 0
var _t: float = 0.0
var _push := Vector3.ZERO
var _lean: float = 0.0            ## procedural pitch of the model (rear back < 0 < lunge)
var _anim: AnimationPlayer
var _clip: String = ""
var _yaw: float = 0.0


func _setup() -> void:
	_glow_col = Color(1.0, 0.55, 0.3)
	if model:
		_anim = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	_yaw = rotation.y
	_play("idle")


func _play(clip: String, speed: float = 1.0) -> void:
	if _anim == null:
		return
	var name_ := clip
	if not _anim.has_animation(name_) and _anim.has_animation(clip + "-loop"):
		name_ = clip + "-loop"
	if not _anim.has_animation(name_):
		return
	if _clip != name_:
		_clip = name_
		_anim.play(name_, 0.2)
	_anim.speed_scale = speed


func _set_state(s: int) -> void:
	state = s
	_t = 0.0


func _react(hit: Dictionary) -> void:
	var k := maxf(float(cfg.get("recoil_min", 0.5)), float(hit.get("knockback", 0.0)) * float(cfg.get("recoil_per_knockback", 0.55)))
	_push = flat_dir(hit) * k * 3.0
	_lean = -0.35 if not from_above(hit) else 0.25
	if is_alive():
		_set_state(State.STAGGER)


func _die(_hit: Dictionary) -> void:
	_set_state(State.DEAD)
	_play("idle", 0.0)


func _tick(delta: float) -> void:
	_t += delta
	var p := fightable_player()
	var pos := global_position
	var to_p := Vector3.ZERO
	var dist := 1e9
	if p:
		to_p = (p.global_position - pos) * Vector3(1, 0, 1)
		dist = to_p.length()
	var home_d := Vector2(pos.x - home.x, pos.z - home.z).length()
	var player_home_d := Vector2(p.global_position.x - home.x, p.global_position.z - home.z).length() if p else 1e9
	var move := Vector3.ZERO
	var lean_target := 0.0
	match state:
		State.DEAD:
			_dead(delta)
			return
		State.IDLE:
			_play("idle")
			if p and dist < float(cfg.get("aggro_range", 11.0)) and player_home_d < float(cfg.get("leash_range", 14.0)):
				_set_state(State.CHASE)
		State.CHASE:
			if p == null or player_home_d > float(cfg.get("leash_range", 14.0)):
				_set_state(State.RETURN)
			elif dist < float(cfg.get("attack_range", 2.4)):
				_set_state(State.WINDUP)
				TELE.on(self, float(cfg.get("windup_seconds", 0.45)), float(cfg.get("attack_range", 2.4)), hit_radius * 2.4)   # Oct 15: attack warning
			else:
				move = to_p.normalized() * float(cfg.get("run_speed", 5.0))
				_play("run")
		State.WINDUP:
			_play("idle", 1.6)
			lean_target = -0.3
			if p:
				_face(to_p, delta * 2.0)
			if _t >= float(cfg.get("windup_seconds", 0.45)):
				_set_state(State.STRIKE)
				_strike(p, to_p, dist)
		State.STRIKE:
			lean_target = 0.35
			move = global_basis.z * 3.0 * (1.0 - _t / maxf(float(cfg.get("strike_seconds", 0.25)), 0.01))
			if _t >= float(cfg.get("strike_seconds", 0.25)):
				_set_state(State.COOLDOWN)
		State.COOLDOWN:
			_play("idle")
			if p:
				_face(to_p, delta)
			if _t >= float(cfg.get("cooldown_seconds", 1.4)):
				_set_state(State.CHASE if p else State.RETURN)
		State.STAGGER:
			_play("idle", 0.5)
			if _t >= float(cfg.get("stagger_seconds", 0.4)):
				_set_state(State.CHASE if p else State.RETURN)
		State.RETURN:
			if home_d < 0.4:
				_set_state(State.IDLE)
			else:
				move = Vector3(home.x - pos.x, 0.0, home.z - pos.z).normalized() * float(cfg.get("walk_speed", 1.2))
				_play("walk")
				if p and dist < float(cfg.get("aggro_range", 11.0)) and player_home_d < float(cfg.get("leash_range", 14.0)):
					_set_state(State.CHASE)
	if move.length() > 0.05 and state != State.STRIKE:
		_face(move, delta)
	global_position += (move + _push) * delta
	_push = _push.move_toward(Vector3.ZERO, delta * 14.0)
	_keep_inside()
	global_position.y = lerpf(global_position.y, ground_y(global_position.x, global_position.z, home.y), 1.0 - exp(-10.0 * delta))
	_lean = lerpf(_lean, lean_target, 1.0 - exp(-8.0 * delta))
	if model:
		model.rotation = Vector3(_lean, 0.0, 0.0)


func _face(d: Vector3, delta: float) -> void:
	if d.length() < 0.05:
		return
	_yaw = lerp_angle(rotation.y, atan2(d.x, d.z), 1.0 - exp(-float(cfg.get("turn_speed", 5.0)) * delta))
	rotation.y = _yaw


## The blow lands at strike time on a player within reach and inside the cone in front.
func _strike(p: Node3D, to_p: Vector3, dist: float) -> void:
	if p == null or dist > float(cfg.get("reach", 2.9)) + hit_radius:
		return
	var fwd := global_basis.z * Vector3(1, 0, 1)
	if to_p.length() > 0.05 and rad_to_deg(fwd.normalized().angle_to(to_p.normalized())) > float(cfg.get("cone_deg", 70.0)) * 0.5:
		return
	if strike_player(p, float(cfg.get("damage", 9.0)), String(cfg.get("damage_kind", "heavy")), String(cfg.get("damage_element", "")),
			float(cfg.get("damage_knockback", 4.5)), float(cfg.get("damage_stagger", 0.35))):
		strikes += 1


func _dead(delta: float) -> void:
	var tip := float(cfg.get("death_seconds", 0.7))
	var sink := float(cfg.get("sink_seconds", 2.0))
	global_position += _push * delta
	_push = _push.move_toward(Vector3.ZERO, delta * 14.0)
	if model:
		var f := clampf(_t / maxf(tip, 0.01), 0.0, 1.0)
		model.rotation = Vector3(0.0, 0.0, f * f * PI * 0.5)
		if _t > tip:
			model.position.y = -clampf((_t - tip) / maxf(sink, 0.01), 0.0, 1.0) * float(cfg.get("height", 2.3))
		model.visible = _t < tip + sink
	if _t >= float(cfg.get("respawn_after", 15.0)):
		respawns += 1
		global_position = home
		if model:
			model.position = Vector3.ZERO
			model.rotation = Vector3.ZERO
			model.visible = true
		_lean = 0.0
		restore()
		_play("idle", 1.0)
		_set_state(State.IDLE)


func _keep_inside() -> void:
	if grounds == null or not is_instance_valid(grounds):
		return
	var c: Vector3 = grounds.get("arena_centre")
	var r: float = float(grounds.get("arena_radius")) - 1.8
	var off := (global_position - c) * Vector3(1, 0, 1)
	if off.length() > r:
		var keep := c + off.normalized() * r
		global_position = Vector3(keep.x, global_position.y, keep.z)
