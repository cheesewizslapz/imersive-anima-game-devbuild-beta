class_name NileLandmarkMotion
extends Node
## Moving parts of the Nine Prism Tombs (nile assembly, Oct 11, 2026). On start it finds, under its parent, the
## parts the landmarks helper put in groups (glTF tags):
##   pylon_float, gate_float : the floating crystals of the pylons and the cliff gate: bob (0.3 m, 4-6 s) and turn
##   spin_slow               : the crystal shard halos over the tomb caps: turn slowly
##   boats                   : the city's boats rock gently on the water (their models only; collision stays)
## (The travel beacon's ring is turned by its TravelBeacon.) Parts farther than `active_radius` from the camera
## stand still (nobody sees them move from there), so the cost stays tiny.

@export var bob_height: float = 0.3
@export var spin_speed: float = 0.35          ## radians per second (crystals)
@export var halo_speed: float = 0.12          ## radians per second (tomb halos)
@export var boat_bob: float = 0.07            ## metres
@export var active_radius: float = 700.0

var _movers: Array[Node3D] = []
var _base: Array[Transform3D] = []
var _kind: PackedByteArray = PackedByteArray()     # 0 bob + spin, 1 halo spin, 2 boat rocking
var _phase: PackedFloat32Array = PackedFloat32Array()
var _rate: PackedFloat32Array = PackedFloat32Array()
var _clock: float = 0.0
var _check: float = 0.0
var _awake: PackedByteArray = PackedByteArray()


func _ready() -> void:
	var root := get_parent()
	if root == null:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 7011
	for g: StringName in [&"pylon_float", &"gate_float", &"spin_slow", &"boats"]:
		for n: Node in get_tree().get_nodes_in_group(g):
			if not root.is_ancestor_of(n) or not (n is Node3D) or _movers.has(n as Node3D):
				continue
			_movers.append(n as Node3D)
			_base.append((n as Node3D).transform)
			_kind.append(1 if g == &"spin_slow" else (2 if g == &"boats" else 0))
			_phase.append(rng.randf() * TAU)
			_rate.append(TAU / rng.randf_range(4.0, 6.0))
			_awake.append(1)
	set_process(not _movers.is_empty())


func mover_count() -> int:
	return _movers.size()


func _process(delta: float) -> void:
	_clock += delta
	_check -= delta
	if _check <= 0.0:
		_check = 1.0
		var cam := get_viewport().get_camera_3d() if get_viewport() else null
		for i: int in _movers.size():
			var on := cam == null or not is_instance_valid(_movers[i]) or cam.global_position.distance_to(_movers[i].global_position) < active_radius
			_awake[i] = 1 if on else 0
	for i: int in _movers.size():
		if _awake[i] == 0 or not is_instance_valid(_movers[i]):
			continue
		var b := _base[i]
		if _kind[i] == 1:
			_movers[i].transform = Transform3D(b.basis.rotated(Vector3.UP, _clock * halo_speed), b.origin)
		elif _kind[i] == 2:
			var w := _clock * _rate[i] * 0.8 + _phase[i]
			var roll := Basis(Vector3.FORWARD, sin(w) * 0.02) * Basis(Vector3.RIGHT, sin(w * 0.7 + 1.3) * 0.012)
			_movers[i].transform = Transform3D(roll * b.basis, b.origin + Vector3.UP * sin(w * 1.3) * boat_bob)
		else:
			var lift := sin(_clock * _rate[i] + _phase[i]) * bob_height
			_movers[i].transform = Transform3D(b.basis.rotated(Vector3.UP, _clock * spin_speed + _phase[i]), b.origin + Vector3.UP * lift)
