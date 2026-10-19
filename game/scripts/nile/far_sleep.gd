class_name NileFarSleep
extends Node
## Lets a creature (or a herd) rest when the camera is far away (nile assembly, Oct 11, 2026): beyond `radius`
## metres its node stops processing, so its script, its clip player and its rays cost nothing; it wakes as soon as
## the camera comes back. Its model is hidden from that distance anyway (ViewRange), so nobody sees it pause.
## This node keeps running itself (process mode Always) so it can wake its parent up.

@export var radius: float = 160.0

var asleep: bool = false
var _timer: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_timer = randf() * 0.5


func _process(delta: float) -> void:
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = 1.0
	var p := get_parent() as Node3D
	var vp := get_viewport()
	var cam := vp.get_camera_3d() if vp else null
	if p == null or cam == null:
		return
	var far := cam.global_position.distance_to(p.global_position) > radius
	if far != asleep:
		asleep = far
		p.process_mode = Node.PROCESS_MODE_DISABLED if far else Node.PROCESS_MODE_INHERIT
