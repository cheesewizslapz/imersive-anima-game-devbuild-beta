extends Node3D
## Pommel chain and tassel sway (build lead, Oct 15, 2026; Tyler: "the pommel decoration to sway around").
## Sits at the top of a sword's pommel chain; the chain, knot and tassel hang under it. A damped pendulum: it hangs
## toward gravity, lags behind the sword's own movement (so swings whip it out), and never folds back up into the
## grip (MAX_ANGLE from the handle's own line). No physics bodies, so it costs almost nothing.

const STIFF := 55.0        ## how hard it is pulled toward its hanging direction
const DAMP := 6.5          ## how quickly a swing dies down
const INERTIA := 0.055     ## how much the sword's acceleration throws it (seconds squared per metre)
const MAX_ANGLE := deg_to_rad(105.0)

var _h := Vector3.DOWN     ## the chain's direction now (world)
var _hv := Vector3.ZERO
var _prev_pos := Vector3.ZERO
var _prev_vel := Vector3.ZERO
var _started := false


func _ready() -> void:
	top_level = false
	process_physics_priority = 10


func _physics_process(delta: float) -> void:
	if delta <= 0.0:
		return
	var parent := get_parent() as Node3D
	if parent == null:
		return
	var pb := parent.global_basis.orthonormalized()
	var rest_down := -(pb.y).normalized()          # the line the chain sits on when nothing moves it
	var p := global_position
	if not _started:
		_started = true
		_prev_pos = p
		_h = rest_down
		return
	var vel := (p - _prev_pos) / delta
	var acc := (vel - _prev_vel) / delta
	_prev_pos = p
	_prev_vel = vel
	acc = acc.limit_length(400.0)
	var want := (Vector3.DOWN * 9.8 - acc * INERTIA * 9.8).normalized()
	# spring toward `want` on the sphere, damped
	var f := (want - _h) * STIFF - _hv * DAMP
	_hv += f * delta
	_h = (_h + _hv * delta).normalized()
	# never fold back up into the grip
	var ang := _h.angle_to(rest_down)
	if ang > MAX_ANGLE:
		var axis := rest_down.cross(_h)
		if axis.length() > 0.0001:
			_h = rest_down.rotated(axis.normalized(), MAX_ANGLE)
			_hv *= 0.3
	var r := Quaternion(rest_down, _h) if rest_down.dot(_h) > -0.999 else Quaternion(pb.x.normalized(), PI)
	global_basis = Basis(r) * pb
