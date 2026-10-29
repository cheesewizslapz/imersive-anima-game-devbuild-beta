extends Node
## Route follower (first-playable S2, 2026-10-29). A lean port of v4.3 scripts/campaign/route_follower.gd: moves an
## actor (Node3D) along a polyline at a fixed speed in _physics_process, turning to face the way it walks. The points
## already carry their ground height (callers use pilot.height_at). S3 adds the wagon wait/regroup rules on top.

signal arrived
signal moving_changed(on: bool)

var actor: Node3D = null
var points: PackedVector3Array = PackedVector3Array()
var index: int = 0
var speed: float = 1.4
var active: bool = false
var paused: bool = false


func setup(p_actor: Node3D) -> void:
	actor = p_actor


func follow(p: PackedVector3Array, p_speed: float) -> void:
	points = p
	speed = p_speed
	index = 0
	active = not p.is_empty()
	moving_changed.emit(active)


func stop() -> void:
	if active:
		active = false
		moving_changed.emit(false)


func _physics_process(delta: float) -> void:
	if not active or paused or actor == null:
		return
	var step := speed * delta
	while step > 0.0 and index < points.size():
		var to := points[index] - actor.global_position
		var d := to.length()
		if d <= step:
			actor.global_position = points[index]
			step -= d
			index += 1
		else:
			actor.global_position += to / d * step
			var flat := Vector3(to.x, 0, to.z)
			if flat.length() > 0.01:
				actor.rotation.y = atan2(flat.x, flat.z)
			step = 0.0
	if index >= points.size():
		active = false
		moving_changed.emit(false)
		arrived.emit()
