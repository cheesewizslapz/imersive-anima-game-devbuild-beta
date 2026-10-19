class_name NileRoostBat
extends Node3D
## A palm bat (nile assembly, Oct 11, 2026). By day it hangs asleep under a palm crown: the node's origin is the
## gripping feet at the roost and the body hangs below it (the creature helper's sleep and idle clips are made that
## way). After dark it lets go and circles over its grove (flight clip), and it is back on its roost by morning.

@export var roost: Vector3 = Vector3.ZERO
@export var circle_radius: float = 10.0
@export var circle_height: float = 6.0
@export var fly_speed: float = 5.0

var anim: AnimationPlayer
var flying: bool = false
var _angle: float = 0.0
var _check: float = 0.0
var _roost_yaw: float = 0.0


func _ready() -> void:
	anim = _find_anim(self)
	if roost == Vector3.ZERO:
		roost = global_position
	_roost_yaw = rotation.y
	_angle = fposmod(roost.x * 0.37 + roost.z * 0.11, TAU)
	_set_flying(false, true)


func _physics_process(delta: float) -> void:
	_check -= delta
	if _check <= 0.0:
		_check = 2.0
		var night := LifeUtil.night_amount(get_tree())
		if night > 0.6 and not flying:
			_set_flying(true, false)
		elif night < 0.4 and flying:
			_set_flying(false, false)
	if flying:
		_angle += delta * fly_speed / maxf(circle_radius, 1.0)
		var c := roost + Vector3(0.0, circle_height, 0.0)
		global_position = c + Vector3(cos(_angle), sin(_angle * 2.3) * 0.15, sin(_angle)) * circle_radius
		rotation.y = -_angle


func _set_flying(on: bool, first: bool) -> void:
	flying = on
	if not on:
		global_position = roost
		rotation.y = _roost_yaw
	if anim:
		var clip := "swim" if on else "sleep"
		if anim.has_animation(clip):
			anim.play(clip, 0.0 if first else 0.3)
			if first:
				anim.seek(fposmod(roost.x * 0.7, anim.get_animation(clip).length), true)


func _find_anim(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n as AnimationPlayer
	for c: Node in n.get_children():
		var a := _find_anim(c)
		if a:
			return a
	return null
