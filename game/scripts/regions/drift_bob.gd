extends Node3D
## Slow bob and sway for floating things (the Hollowmaw's drifting rock shards; regions_assembly, Oct 11, 2026).
## Moves up and down by `bob_m` over `period_s` seconds and turns a little about the vertical axis.

@export var bob_m: float = 1.0
@export var period_s: float = 10.0
@export var sway_deg: float = 1.5

var _base: Transform3D
var _t: float = 0.0


func _ready() -> void:
	_base = transform
	_t = fposmod(position.x * 0.37 + position.z * 0.11, period_s)


func _process(delta: float) -> void:
	_t += delta
	var w := TAU * _t / maxf(period_s, 0.5)
	var b := Basis(Vector3.UP, deg_to_rad(sway_deg) * sin(w * 0.5)) * _base.basis
	transform = Transform3D(b, _base.origin + Vector3(0.0, sin(w) * bob_m, 0.0))
