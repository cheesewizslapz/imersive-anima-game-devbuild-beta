class_name HerdManager
extends Node3D
## Lots of small critters for little cost (Claude, Oct 11, 2026). One manager moves N critters kept in plain
## arrays (no script per critter). Every frame all of them glide toward their own target; only a small slice
## per frame does the "thinking" (pick a new spot, check the ground with a ray, notice the player). So 60
## critters cost about the same as 6.
##
## Two ways to draw them:
##  - Node mode (default): give `critter_scene`; each critter is an instance of it (animations inside play).
##  - MultiMesh mode: tick `use_multimesh` and give `critter_mesh`; all critters are one draw call. Best for
##    tiny critters that need no animation of their own (they still hop and turn).
## The herd lives in a circle of `area_radius` around this node and scatters from the player.

signal herd_ready

@export var count: int = 24
@export var critter_scene: PackedScene
@export var use_multimesh: bool = false
@export var critter_mesh: Mesh
@export var critter_material: Material
@export var critter_scale: Vector2 = Vector2(0.8, 1.2)

@export_group("Area")
@export var area_radius: float = 6.0
@export_flags_3d_physics var ground_mask: int = 1
## Ground rays look from this far above the herd's height (keep below any ceiling or loft).
@export var ground_ray_up: float = 2.0

@export_group("Movement")
@export var speed: Vector2 = Vector2(0.3, 0.9)
@export var pause_time: Vector2 = Vector2(0.5, 4.0)
@export var hop_height: float = 0.04
@export var hop_rate: float = 14.0
@export var turn_speed: float = 8.0
@export var model_faces_plus_z: bool = true
## Critters run off when the player comes this close (0 = they don't care).
@export var scatter_radius: float = 2.5
@export var scatter_speed: float = 2.2
## Critters stop and settle down at night.
@export var rest_at_night: bool = false

@export_group("Cost")
## How many critters think per frame.
@export var think_per_frame: int = 6
@export var rng_seed: int = 0

var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var nodes: Array[Node3D] = []
var multimesh_instance: MultiMeshInstance3D

var _pos: PackedVector3Array = PackedVector3Array()
var _target: PackedVector3Array = PackedVector3Array()
var _speed: PackedFloat32Array = PackedFloat32Array()
var _pause: PackedFloat32Array = PackedFloat32Array()
var _yaw: PackedFloat32Array = PackedFloat32Array()
var _phase: PackedFloat32Array = PackedFloat32Array()
var _ground: PackedFloat32Array = PackedFloat32Array()
var _scale: PackedFloat32Array = PackedFloat32Array()
var _fleeing: PackedByteArray = PackedByteArray()
var _cursor: int = 0
var _clock: float = 0.0
var _night: float = 0.0
var _night_timer: float = 0.0


func _ready() -> void:
	if rng_seed != 0:
		rng.seed = rng_seed
	else:
		rng.randomize()
	_spawn()
	herd_ready.emit()


func _physics_process(delta: float) -> void:
	step(delta)


## Advances the herd by `delta` seconds (called every physics frame; tests call it by hand).
func step(delta: float) -> void:
	_clock += delta
	_night_timer -= delta
	if _night_timer <= 0.0:
		_night_timer = 1.0
		_night = LifeUtil.night_amount(get_tree())
	var n := _pos.size()
	if n == 0:
		return
	# think: a small slice per frame
	var player := LifeUtil.player(get_tree())
	var thinkers := mini(think_per_frame, n)
	for k: int in thinkers:
		_think(_cursor, player)
		_cursor = (_cursor + 1) % n
	# move: everyone, cheap vector math only
	var centre := global_position
	for i: int in n:
		if _pause[i] > 0.0:
			_pause[i] -= delta
			continue
		var p := _pos[i]
		var to := Vector3(_target[i].x - p.x, 0.0, _target[i].z - p.z)
		var d := to.length()
		if d < 0.05:
			continue
		var spd := scatter_speed if _fleeing[i] == 1 else _speed[i]
		var stepv := to / d * minf(spd * delta, d)
		p += stepv
		# hard limit: never outside the area
		var off := Vector3(p.x - centre.x, 0.0, p.z - centre.z)
		if off.length() > area_radius:
			off = off.normalized() * area_radius
			p = Vector3(centre.x + off.x, p.y, centre.z + off.z)
		p.y = lerpf(p.y, _ground[i], 1.0 - exp(-12.0 * delta))
		_pos[i] = p
		_yaw[i] = lerp_angle(_yaw[i], LifeUtil.yaw_for(to, model_faces_plus_z), 1.0 - exp(-turn_speed * delta))
		_phase[i] += delta * hop_rate * (spd / maxf(speed.y, 0.01))
	_write_transforms()


## World positions of every critter (a copy).
func positions() -> PackedVector3Array:
	return _pos.duplicate()


func critter_count() -> int:
	return _pos.size()


# --- inside ---------------------------------------------------------------------------------------------

func _spawn() -> void:
	_pos.resize(count)
	_target.resize(count)
	_speed.resize(count)
	_pause.resize(count)
	_yaw.resize(count)
	_phase.resize(count)
	_ground.resize(count)
	_scale.resize(count)
	_fleeing.resize(count)
	for i: int in count:
		var p := _random_point()
		var h := _ground_at(p)
		p.y = h
		_pos[i] = p
		_ground[i] = h
		_target[i] = p
		_speed[i] = rng.randf_range(speed.x, speed.y)
		_pause[i] = rng.randf_range(0.0, pause_time.y)
		_yaw[i] = rng.randf() * TAU
		_phase[i] = rng.randf() * TAU
		_scale[i] = rng.randf_range(critter_scale.x, critter_scale.y)
		_fleeing[i] = 0
	if use_multimesh and critter_mesh:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = critter_mesh
		mm.instance_count = count
		multimesh_instance = MultiMeshInstance3D.new()
		multimesh_instance.name = "Herd"
		multimesh_instance.multimesh = mm
		multimesh_instance.top_level = true   # instance transforms are world positions
		multimesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if critter_material:
			multimesh_instance.material_override = critter_material
		add_child(multimesh_instance)
		multimesh_instance.global_transform = Transform3D.IDENTITY
	elif critter_scene:
		for i: int in count:
			var c := critter_scene.instantiate() as Node3D
			if c == null:
				push_warning("HerdManager: critter_scene's root must be a Node3D")
				break
			c.top_level = true
			add_child(c)
			nodes.append(c)
	_write_transforms()


func _think(i: int, player: Node3D) -> void:
	# ground under it (one ray)
	var h := _ground_at(_pos[i])
	_ground[i] = h
	# the player close by: scatter
	if player and scatter_radius > 0.0:
		var away := Vector3(_pos[i].x - player.global_position.x, 0.0, _pos[i].z - player.global_position.z)
		if away.length() < scatter_radius and _fleeing[i] == 0:
			_fleeing[i] = 1
			_pause[i] = 0.0
			var t := _pos[i] + away.normalized() * (scatter_radius + rng.randf_range(0.5, 1.5))
			_target[i] = _clamp(t)
			return
	var arrived := Vector3(_target[i].x - _pos[i].x, 0.0, _target[i].z - _pos[i].z).length() < 0.06
	if not arrived:
		return
	_fleeing[i] = 0
	if rest_at_night and _night > 0.6:
		_pause[i] = 2.0
		return
	if _pause[i] <= 0.0:
		_pause[i] = rng.randf_range(pause_time.x, pause_time.y)
		var a := rng.randf() * TAU
		var t := _pos[i] + Vector3(cos(a), 0.0, sin(a)) * rng.randf_range(0.4, 1.8)
		_target[i] = _clamp(t)


func _write_transforms() -> void:
	var n := _pos.size()
	var mm := multimesh_instance.multimesh if multimesh_instance else null
	for i: int in n:
		var moving := _pause[i] <= 0.0 and Vector3(_target[i].x - _pos[i].x, 0.0, _target[i].z - _pos[i].z).length() > 0.05
		var hop := absf(sin(_phase[i])) * hop_height if moving else 0.0
		var s := _scale[i]
		var t := Transform3D(Basis(Vector3.UP, _yaw[i]).scaled(Vector3(s, s, s)), _pos[i] + Vector3.UP * hop)
		if mm:
			mm.set_instance_transform(i, t)
		elif i < nodes.size():
			nodes[i].global_transform = t


func _random_point() -> Vector3:
	var a := rng.randf() * TAU
	var r := sqrt(rng.randf()) * area_radius * 0.95
	return global_position + Vector3(cos(a) * r, 0.0, sin(a) * r)


func _clamp(p: Vector3) -> Vector3:
	var off := Vector3(p.x - global_position.x, 0.0, p.z - global_position.z)
	if off.length() > area_radius * 0.97:
		off = off.normalized() * area_radius * 0.97
	return Vector3(global_position.x + off.x, p.y, global_position.z + off.z)


func _ground_at(p: Vector3) -> float:
	var probe := Vector3(p.x, global_position.y, p.z)
	var h := LifeUtil.ground_height(self, probe, ground_ray_up, 4.0, ground_mask)
	return h if not is_nan(h) else global_position.y
