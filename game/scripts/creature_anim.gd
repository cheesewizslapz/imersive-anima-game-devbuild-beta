class_name CreatureAnim
extends Node
## Small glue for creatures whose life script moves them but does not play clips (cleaner bots, flyers,
## herd critters, night crawlers). Put it anywhere under the creature: it finds the AnimationPlayer below its
## parent (or below `target`), starts a clip at a random point (so herds don't move in step), and switches
## between a "moving" and a "still" clip from how fast the creature actually moves.
## (Assembly, Oct 11, 2026.) Godot drops the "-loop" ending from clip names on import (walk-loop -> walk).

@export var target: Node3D                                  ## the node that moves; empty = parent
@export var moving_clips: PackedStringArray = PackedStringArray(["walk", "move", "swim"])
@export var still_clips: PackedStringArray = PackedStringArray(["idle"])
## Glide/flap style for flyers: alternate the still clip (glide) and the moving clip (flap) at random.
@export var alternate: bool = false
@export var move_threshold: float = 0.06                    ## metres per second that count as moving
@export var speed_scale_by_motion: bool = false

var anim: AnimationPlayer
var _last: Vector3 = Vector3.ZERO
var _speed: float = 0.0
var _timer: float = 0.0
var _moving: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	if target == null:
		target = get_parent() as Node3D
	anim = _find(target if target else get_parent())
	if target:
		_last = target.global_position
	if anim == null:
		set_process(false)
		return
	_play(still_clips if not alternate else moving_clips, true)


func _process(delta: float) -> void:
	if target == null or delta <= 0.0:
		return
	var p := target.global_position
	var v := Vector2(p.x - _last.x, p.z - _last.z).length() / delta
	_last = p
	_speed = lerpf(_speed, v, 1.0 - exp(-6.0 * delta))
	if alternate:
		_timer -= delta
		if _timer <= 0.0:
			_moving = not _moving
			_timer = _rng.randf_range(1.5, 4.5) if _moving else _rng.randf_range(2.0, 6.0)
			_play(moving_clips if _moving else still_clips, false)
		return
	var now := _speed > move_threshold
	if now != _moving:
		_moving = now
		_play(moving_clips if _moving else still_clips, false)
	if speed_scale_by_motion and _moving:
		anim.speed_scale = clampf(_speed / 0.5, 0.6, 1.8)


func _play(names: PackedStringArray, random_start: bool) -> void:
	for n: String in names:
		if anim.has_animation(n):
			var a := anim.get_animation(n)
			if a and a.loop_mode == Animation.LOOP_NONE:
				a.loop_mode = Animation.LOOP_LINEAR
			anim.play(n, 0.25)
			if random_start and a:
				anim.seek(_rng.randf() * a.length, true)
			return
	# nothing matched: play the first clip so eyelids and poses are never stuck in the rest pose
	var list := anim.get_animation_list()
	if not list.is_empty() and not anim.is_playing():
		anim.play(list[0])


static func _find(n: Node) -> AnimationPlayer:
	if n == null:
		return null
	if n is AnimationPlayer:
		return n as AnimationPlayer
	for c: Node in n.get_children():
		var a := _find(c)
		if a:
			return a
	return null
