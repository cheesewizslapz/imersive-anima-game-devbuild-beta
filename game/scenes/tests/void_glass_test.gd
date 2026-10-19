extends Node3D
## Void glass test scene (voidglass, Oct 12, 2026): a void-glass pillar (default), rock (violet) and tree trunk (teal)
## in hub light. Press F6: the camera and the stand-in player glide toward each piece in turn and back out, so the
## pull rises and falls. N flips day and night (the hub's DayNight). Nothing here is placed in the world.

@export var auto_tour: bool = true
@export var leg_seconds: float = 9.0     ## one in-and-out glide per piece

var _t: float = 0.0
const STOPS := [  # [look-at point, direction to stand off in, nearest stand-off distance]
	[Vector3(0, 2.2, 0), Vector3(0.1, 0.12, 1.0), 1.2],
	[Vector3(4.2, 0.7, 1.6), Vector3(0.4, 0.35, 1.0), 1.3],
	[Vector3(-8.2, 3.2, -2.4), Vector3(0.3, 0.1, 1.0), 1.6],
]


func _process(delta: float) -> void:
	if not auto_tour:
		return
	_t += delta
	var leg := int(_t / leg_seconds) % STOPS.size()
	var f := fmod(_t, leg_seconds) / leg_seconds
	var stop: Array = STOPS[leg]
	var target: Vector3 = stop[0]
	var dir: Vector3 = (stop[1] as Vector3).normalized()
	var d: float = lerpf(16.0, float(stop[2]), 0.5 - 0.5 * cos(f * TAU))
	var cam := $Camera3D as Camera3D
	cam.global_position = target + dir * d
	cam.look_at(target, Vector3.UP)
	($PlayerProbe as Node3D).global_position = cam.global_position
