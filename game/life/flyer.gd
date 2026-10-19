class_name Flyer
extends Node3D
## Floating jellyfish and gliders (Claude, Oct 11, 2026). Drifts along smooth, never-repeating curves inside a
## box (it steers gently toward random waypoints, so the path is always a soft curve), bobs up and down, and
## sways its tentacles or flaps its wings.
##  - JELLY: slow, upright, pulses (squash and stretch) and pushes forward on each pulse; tentacles trail.
##  - GLIDER: faster, faces where it flies, banks into turns, wings flap now and then between glides.
## Sway, whichever the model has: a Skeleton3D (every bone waves, further down the chain = later and bigger),
## else child nodes named tentacle*, tail*, fin*, sway* (and wing* for gliders), else just the body pulse.

enum Style { JELLY, GLIDER }

@export var style: Style = Style.JELLY
@export_group("Space")
## Centre of the flying box. Zero = where it starts.
@export var volume_center: Vector3 = Vector3.ZERO
@export var volume_size: Vector3 = Vector3(8.0, 3.0, 8.0)
@export_group("Motion")
@export var speed: float = 0.45
@export var steer: float = 0.6
@export var bob_amount: float = 0.12
@export var bob_rate: float = 1.1
@export var pulse_rate: float = 1.4
@export var bank_amount: float = 0.6
@export var model_faces_plus_z: bool = true
## Drifts away from the player when closer than this (0 = ignores the player).
@export var shy_radius: float = 1.5
@export_group("Sway")
@export var sway_amount: float = 0.35
@export var sway_speed: float = 2.4
@export var sway_names: PackedStringArray = PackedStringArray(["tentacle", "tail", "fin", "sway"])
@export var wing_names: PackedStringArray = PackedStringArray(["wing"])
## The part that pulses (jelly). Empty = the first child with a mesh.
@export var body: Node3D
@export var rng_seed: int = 0

var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var velocity: Vector3 = Vector3.ZERO
var waypoint: Vector3 = Vector3.ZERO
var clock: float = 0.0

var _home: Vector3 = Vector3.ZERO
var _pos: Vector3 = Vector3.ZERO   # path position without the bob
var _skeleton: Skeleton3D
var _bone_rest: Array[Quaternion] = []
var _bone_depth: PackedInt32Array = PackedInt32Array()
var _sway_nodes: Array[Node3D] = []
var _sway_rest: Array[Basis] = []
var _sway_depth: PackedInt32Array = PackedInt32Array()
var _wings: Array[Node3D] = []
var _wing_rest: Array[Basis] = []
var _body_rest: Transform3D = Transform3D.IDENTITY
var _bank: float = 0.0
var _flap: float = 0.0
var _flap_timer: float = 0.0
var _seed_phase: float = 0.0


func _ready() -> void:
	if rng_seed != 0:
		rng.seed = rng_seed
	else:
		rng.randomize()
	_home = volume_center if volume_center != Vector3.ZERO else global_position
	_pos = global_position
	_seed_phase = rng.randf() * TAU
	waypoint = _random_point()
	velocity = (waypoint - _pos).normalized() * speed * 0.3
	if body == null:
		for c: Node in get_children():
			if c is Node3D and not LifeUtil.meshes_under(c, 4).is_empty():
				body = c as Node3D
				break
	if body:
		_body_rest = body.transform
	_collect_sway(self, 0)
	_skeleton = _find_skeleton(self)
	if _skeleton:
		for b: int in _skeleton.get_bone_count():
			_bone_rest.append(_skeleton.get_bone_pose_rotation(b))
			var depth := 0
			var p := _skeleton.get_bone_parent(b)
			while p >= 0:
				depth += 1
				p = _skeleton.get_bone_parent(p)
			_bone_depth.append(depth)


func _process(delta: float) -> void:
	step(delta)


## Advances the flyer by `delta` seconds (called every frame; tests call it by hand).
func step(delta: float) -> void:
	clock += delta
	var pulse := 0.5 + 0.5 * sin(clock * pulse_rate * TAU * 0.5 + _seed_phase)
	# steer softly toward the waypoint: smooth curves, never sharp corners
	var to := waypoint - _pos
	if to.length() < 0.8 or not _inside(waypoint):
		waypoint = _random_point()
		to = waypoint - _pos
	var top := speed
	if style == Style.JELLY:
		top = speed * (0.35 + 0.9 * pulse)   # pushes on each pulse
	var desired := to.normalized() * top
	var player := LifeUtil.player(get_tree())
	if player and shy_radius > 0.0:
		var away := _pos - (player.global_position + Vector3.UP * 1.2)
		if away.length() < shy_radius:
			desired += away.normalized() * speed * 1.5
	velocity = velocity.lerp(desired, 1.0 - exp(-steer * delta))
	_pos += velocity * delta
	_pos = _clamp_box(_pos)
	var bob := sin(clock * bob_rate + _seed_phase) * bob_amount
	global_position = _pos + Vector3.UP * bob
	_orient(delta)
	_animate(delta, pulse)


func _orient(delta: float) -> void:
	var flat := LifeUtil.flat(velocity)
	if flat.length() < 0.02:
		return
	var yaw := LifeUtil.yaw_for(flat, model_faces_plus_z)
	if style == Style.GLIDER:
		var turn := wrapf(yaw - rotation.y, -PI, PI)
		_bank = lerpf(_bank, clampf(-turn * 2.0, -1.0, 1.0) * bank_amount, 1.0 - exp(-3.0 * delta))
		rotation = Vector3(clampf(-velocity.y * 0.4, -0.4, 0.4), lerp_angle(rotation.y, yaw, 1.0 - exp(-2.5 * delta)), _bank)
	else:
		# jellies stay upright, leaning a little into where they drift
		rotation.y = lerp_angle(rotation.y, yaw, 1.0 - exp(-0.8 * delta))
		rotation.x = lerpf(rotation.x, clampf(flat.length() * 0.25, 0.0, 0.25), 1.0 - exp(-2.0 * delta))


func _animate(delta: float, pulse: float) -> void:
	if body and style == Style.JELLY:
		var s := Vector3(1.0 + 0.12 * (1.0 - pulse), 1.0 - 0.14 * (1.0 - pulse), 1.0 + 0.12 * (1.0 - pulse))
		body.transform = Transform3D(_body_rest.basis * Basis.from_scale(s), _body_rest.origin)
	var amt := sway_amount * (1.3 if style == Style.JELLY else 0.6)
	for i: int in _sway_nodes.size():
		var d := float(_sway_depth[i])
		var w := sin(clock * sway_speed - d * 0.7 + float(i) * 1.3 + _seed_phase)
		var w2 := cos(clock * sway_speed * 0.8 - d * 0.6 + float(i) * 0.7)
		_sway_nodes[i].basis = _sway_rest[i] * Basis.from_euler(Vector3(w * amt * (0.4 + 0.25 * d), 0.0, w2 * amt * 0.5))
	if style == Style.GLIDER and not _wings.is_empty():
		# glide, then a burst of flaps
		_flap_timer -= delta
		if _flap_timer <= 0.0:
			_flap_timer = rng.randf_range(2.0, 5.0)
			_flap = 1.5
		_flap = maxf(_flap - delta, 0.0)
		var beat := sin(clock * 14.0) * 0.6 * minf(_flap, 1.0) + 0.08 * sin(clock * 2.0)
		for i: int in _wings.size():
			var side := -1.0 if _wings[i].position.x < 0.0 else 1.0
			_wings[i].basis = _wing_rest[i] * Basis.from_euler(Vector3(0.0, 0.0, beat * side))
	if _skeleton:
		for b: int in _bone_rest.size():
			var d := float(_bone_depth[b])
			if d == 0.0:
				continue
			var w := sin(clock * sway_speed - d * 0.8 + float(b) * 0.9 + _seed_phase) * amt * 0.35 * d
			_skeleton.set_bone_pose_rotation(b, _bone_rest[b] * Quaternion(Vector3.RIGHT, w))


func _collect_sway(n: Node, depth: int) -> void:
	for c: Node in n.get_children():
		var lname := String(c.name).to_lower()
		var next := depth
		if c is Node3D:
			var is_wing := false
			for w: String in wing_names:
				if lname.begins_with(w):
					is_wing = true
			var is_sway := false
			for s: String in sway_names:
				if lname.begins_with(s):
					is_sway = true
			if is_wing:
				_wings.append(c as Node3D)
				_wing_rest.append((c as Node3D).basis)
			elif is_sway:
				_sway_nodes.append(c as Node3D)
				_sway_rest.append((c as Node3D).basis)
				_sway_depth.append(depth)
				next = depth + 1
		_collect_sway(c, next)


func _find_skeleton(n: Node) -> Skeleton3D:
	for c: Node in n.get_children():
		if c is Skeleton3D:
			return c as Skeleton3D
		var s := _find_skeleton(c)
		if s:
			return s
	return null


func _random_point() -> Vector3:
	var h := volume_size * 0.5
	return _home + Vector3(rng.randf_range(-h.x, h.x), rng.randf_range(-h.y, h.y), rng.randf_range(-h.z, h.z))


func _inside(p: Vector3) -> bool:
	var h := volume_size * 0.5 + Vector3.ONE * 0.01
	var d := p - _home
	return absf(d.x) <= h.x and absf(d.y) <= h.y and absf(d.z) <= h.z


func _clamp_box(p: Vector3) -> Vector3:
	var h := volume_size * 0.5
	var d := p - _home
	return _home + Vector3(clampf(d.x, -h.x, h.x), clampf(d.y, -h.y, h.y), clampf(d.z, -h.z, h.z))
