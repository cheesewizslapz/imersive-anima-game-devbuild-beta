extends "res://scripts/sparring/sparring_target.gd"
## Sparring Grounds crystal construct (sparring helper, Oct 11, 2026): a floating crystal golem. It wakes when
## the player comes near, circles them, telegraphs an attack (glow and a short wind-up), then lunges and hits
## lightly through player.take_hit (never a flying god-mode player). Hits make it recoil; at 0 HP it shatters
## into its crystal pieces, which fall, lie still and fly back together after a while.
## Numbers: data/sparring/targets.json "construct".

enum State { IDLE, CIRCLE, WINDUP, LUNGE, RECOVER, STAGGER, SHATTERED, REFORM }

var state: int = State.IDLE
var strikes: int = 0                ## times it hit the player
var reforms: int = 0
var _t: float = 0.0                 ## time in the current state
var _next_attack: float = 2.5
var _angle: float = 0.0
var _push := Vector3.ZERO
var _lunge_dir := Vector3.FORWARD
var _struck: bool = false
var _clock: float = 0.0
var _pieces: Array[Node3D] = []
var _rest: Array[Transform3D] = []
var _vel: Array[Vector3] = []
var _spin: Array[Vector3] = []


func _setup() -> void:
	_glow_col = Color(0.45, 0.95, 1.0)
	_clock = rng.randf() * 10.0
	_next_attack = SData.pick(cfg.get("attack_interval", 3.0), rng)
	if model:
		for n: Node in model.find_children("construct_*", "Node3D", true, false):
			_pieces.append(n as Node3D)
			_rest.append((n as Node3D).transform)
			_vel.append(Vector3.ZERO)
			_spin.append(Vector3.ZERO)


func _set_state(s: int) -> void:
	state = s
	_t = 0.0


func _react(hit: Dictionary) -> void:
	if state == State.SHATTERED or state == State.REFORM:
		return
	var k := maxf(float(cfg.get("recoil_min", 0.6)), float(hit.get("knockback", 0.0)) * float(cfg.get("recoil_per_knockback", 0.6)))
	_push = flat_dir(hit) * k * 4.0
	_glow = 0.0
	_set_state(State.STAGGER)


func _die(hit: Dictionary) -> void:
	_glow = 0.0
	_set_state(State.SHATTERED)
	var away := flat_dir(hit)
	var sp: Variant = cfg.get("shatter_speed", [3.0, 7.5])
	for i in _pieces.size():
		var out := (_pieces[i].position * Vector3(1, 0, 1)).normalized()
		var v := (out + away * 0.8 + Vector3.UP * rng.randf_range(0.4, 1.2)).normalized() * SData.pick(sp, rng)
		_vel[i] = model.global_basis.inverse() * v
		_spin[i] = Vector3(rng.randf_range(-8, 8), rng.randf_range(-8, 8), rng.randf_range(-8, 8))


func _tick(delta: float) -> void:
	_t += delta
	_clock += delta
	var p := fightable_player()
	match state:
		State.SHATTERED:
			_fall(delta)
			if _t > float(cfg.get("reform_after", 8.0)):
				_set_state(State.REFORM)
			return
		State.REFORM:
			var f := clampf(_t / maxf(float(cfg.get("reform_seconds", 0.9)), 0.01), 0.0, 1.0)
			for i in _pieces.size():
				_pieces[i].transform = _pieces[i].transform.interpolate_with(_rest[i], f)
			_glow = sin(f * PI)
			if f >= 1.0:
				for i in _pieces.size():
					_pieces[i].transform = _rest[i]
				reforms += 1
				_glow = 0.0
				restore()
				_set_state(State.IDLE)
			return
	var pos := global_position
	var target := home
	var face := Vector3.ZERO
	var speed := float(cfg.get("move_speed", 3.5))
	var near := p != null and p.global_position.distance_to(home) < float(cfg.get("leash_range", 20.0))
	match state:
		State.IDLE:
			_glow = 0.0
			if p and near and p.global_position.distance_to(pos) < float(cfg.get("wake_range", 12.0)):
				_angle = atan2(pos.z - p.global_position.z, pos.x - p.global_position.x)
				_set_state(State.CIRCLE)
		State.CIRCLE:
			if not near:
				_set_state(State.IDLE)
			else:
				_angle += float(cfg.get("circle_speed", 0.55)) * delta
				var r := float(cfg.get("circle_radius", 5.0))
				target = p.global_position + Vector3(cos(_angle) * r, 0.0, sin(_angle) * r)
				face = p.global_position - pos
				if _t > _next_attack:
					_set_state(State.WINDUP)
		State.WINDUP:
			speed = 0.0
			if p == null:
				_set_state(State.IDLE)
			else:
				face = p.global_position - pos
				_glow = clampf(_t / maxf(float(cfg.get("windup_seconds", 0.6)), 0.01), 0.0, 1.0)
				if _t >= float(cfg.get("windup_seconds", 0.6)):
					_lunge_dir = (p.global_position - pos) * Vector3(1, 0, 1)
					_lunge_dir = _lunge_dir.normalized() if _lunge_dir.length() > 0.01 else global_basis.z
					_struck = false
					_set_state(State.LUNGE)
		State.LUNGE:
			_glow = 1.0
			global_position = pos + _lunge_dir * float(cfg.get("lunge_speed", 13.0)) * delta
			face = _lunge_dir
			if p and not _struck and _flat_dist(p.global_position) < float(cfg.get("reach", 1.6)) + 0.5 and absf(p.global_position.y - global_position.y) < 3.0:
				_struck = true
				if strike_player(p, float(cfg.get("damage", 6.0)), String(cfg.get("damage_kind", "light")), String(cfg.get("damage_element", "")),
						float(cfg.get("damage_knockback", 3.0)), float(cfg.get("damage_stagger", 0.2))):
					strikes += 1
			if _t >= float(cfg.get("lunge_seconds", 0.38)):
				_set_state(State.RECOVER)
			speed = 0.0
			target = global_position
		State.RECOVER:
			_glow = move_toward(_glow, 0.0, delta * 3.0)
			speed *= 0.5
			target = global_position
			if _t >= float(cfg.get("recover_seconds", 0.6)):
				_next_attack = SData.pick(cfg.get("attack_interval", 3.0), rng)
				_set_state(State.CIRCLE if p else State.IDLE)
		State.STAGGER:
			target = global_position
			global_position += _push * delta
			_push = _push.move_toward(Vector3.ZERO, delta * 20.0)
			if _t >= float(cfg.get("stagger_seconds", 0.35)):
				_next_attack = SData.pick(cfg.get("attack_interval", 3.0), rng) * 0.6
				_set_state(State.CIRCLE if p else State.IDLE)
	# move toward the target point, keep inside the ring and float over the ground
	var flat := (target - global_position) * Vector3(1, 0, 1)
	if speed > 0.0 and flat.length() > 0.05:
		global_position += flat.normalized() * minf(speed * delta, flat.length())
	_keep_inside()
	var gy := ground_y(global_position.x, global_position.z, home.y)
	global_position.y = lerpf(global_position.y, gy + sin(_clock * 2.0) * float(cfg.get("hover_bob", 0.18)), 1.0 - exp(-8.0 * delta))
	if face.length() > 0.05:
		rotation.y = lerp_angle(rotation.y, atan2(face.x, face.z), 1.0 - exp(-6.0 * delta))
	if model and _pieces.size() > 0:   # a slow idle spin of the halo and shards
		for i in _pieces.size():
			if String(_pieces[i].name).begins_with("construct_shard") or String(_pieces[i].name).begins_with("construct_halo"):
				_pieces[i].transform = Transform3D(Basis(Vector3.UP, _clock * 0.8), Vector3.ZERO) * _rest[i]


func _fall(delta: float) -> void:
	var floor_y := ground_y(global_position.x, global_position.z, home.y) - global_position.y + 0.08
	for i in _pieces.size():
		var n := _pieces[i]
		if n.position.y <= floor_y and _vel[i].y <= 0.0:
			_vel[i] = _vel[i].move_toward(Vector3.ZERO, delta * 12.0)
			_spin[i] = _spin[i].move_toward(Vector3.ZERO, delta * 20.0)
			n.position.y = floor_y
		else:
			_vel[i].y -= 9.8 * delta
		n.position += _vel[i] * delta
		if _spin[i].length() > 0.01:
			n.basis = Basis(_spin[i].normalized(), _spin[i].length() * delta) * n.basis


func _keep_inside() -> void:
	if grounds == null or not is_instance_valid(grounds):
		return
	var c: Vector3 = grounds.get("arena_centre")
	var r: float = float(grounds.get("arena_radius")) - 1.6
	var off := (global_position - c) * Vector3(1, 0, 1)
	if off.length() > r:
		var keep := c + off.normalized() * r
		global_position = Vector3(keep.x, global_position.y, keep.z)


func _flat_dist(at: Vector3) -> float:
	return Vector2(at.x - global_position.x, at.z - global_position.z).length()
