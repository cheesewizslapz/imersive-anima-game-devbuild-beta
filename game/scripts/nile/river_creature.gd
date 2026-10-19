class_name NileRiverCreature
extends Node3D
## The two big river creatures of the Lumen (nile assembly, Oct 11, 2026). The model is a child; its clips come
## from the creature helper (Godot names: wallow, yawn, swim, idle, slide, walk).
##  GIANT  (the wallow giant): wallows with its origin on the water surface (y = -8), turns slowly, and now and then
##          rears up for a yawn (5 s, plays once), then wallows again.
##  LURKER (the shoal lurker): basks on its sandbar facing the water. When the player comes within `alarm_radius`
##          it slides in (2.4 s, plays once), then the node moves 2 m forward onto the water surface and it swims
##          away a little. Once the player is far and the spot is out of view it is back on its sandbar.

enum Mode { GIANT, LURKER }

@export var mode: Mode = Mode.GIANT
@export var water_y: float = -8.0
@export var alarm_radius: float = 14.0
@export var swim_speed: float = 1.2
## Lurker only: it starts out swimming (a river spot) instead of basking on a sandbar.
@export var in_water: bool = false

var anim: AnimationPlayer
var state: String = "wallow"
var _home: Transform3D
var _timer: float = 0.0
var _rng := RandomNumberGenerator.new()
var _swim_left: float = 0.0
var _check: float = 0.0


func _ready() -> void:
	_rng.seed = int(absf(global_position.x * 13.0 + global_position.z * 7.0)) + 1
	anim = _find_anim(self)
	_home = global_transform
	if anim:
		anim.animation_finished.connect(_on_finished)
	if mode == Mode.GIANT:
		_enter("wallow")
	elif in_water:
		_enter("swim")
	else:
		_enter("bask")


func _physics_process(delta: float) -> void:
	_timer -= delta
	match state:
		"wallow":
			rotate_y(delta * 0.04)
			if _timer <= 0.0:
				_enter("yawn")
		"bask":
			_check -= delta
			if _check <= 0.0:
				_check = 0.25
				var p := _player()
				if p and p.global_position.distance_to(global_position) < alarm_radius:
					_enter("slide")
		"swim":
			if _swim_left > 0.0:
				var step := minf(swim_speed * delta, _swim_left)
				_swim_left -= step
				global_position += global_basis.z.normalized() * step
			_check -= delta
			if _check <= 0.0:
				_check = 1.0
				_maybe_return()


func _enter(s: String) -> void:
	state = s
	match s:
		"wallow":
			_play("wallow")
			_timer = _rng.randf_range(18.0, 40.0)
		"yawn":
			if not _play("yawn"):
				_enter("wallow")
		"bask":
			global_transform = _home
			_play("idle")
		"slide":
			if not _play("slide"):
				_after_slide()
		"swim":
			_play("swim")
			_swim_left = _rng.randf_range(6.0, 14.0)
			_check = 1.0


func _on_finished(clip: StringName) -> void:
	if clip == &"yawn":
		_enter("wallow")
	elif clip == &"slide":
		_after_slide()


## The slide clip moves the body 2 m forward and down; the node follows, onto the water surface.
func _after_slide() -> void:
	var fwd := global_basis.z.normalized()
	var p := global_position + Vector3(fwd.x, 0.0, fwd.z) * 2.0
	p.y = water_y
	global_position = p
	_enter("swim")


func _maybe_return() -> void:
	var p := _player()
	if p and p.global_position.distance_to(_home.origin) < 60.0:
		return
	var cam := get_viewport().get_camera_3d() if get_viewport() else null
	if cam and cam.is_position_in_frustum(_home.origin) and cam.global_position.distance_to(_home.origin) < 300.0:
		return
	if in_water:
		global_transform = _home
		_enter("swim")
	else:
		_enter("bask")


func _player() -> Node3D:
	return get_tree().get_first_node_in_group(&"player") as Node3D


func _play(clip: String) -> bool:
	if anim == null or not anim.has_animation(clip):
		return false
	anim.play(clip, 0.35)
	return true


func _find_anim(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n as AnimationPlayer
	for c: Node in n.get_children():
		var a := _find_anim(c)
		if a:
			return a
	return null
