extends Node3D
## Echo follows the player (build lead, Oct 14, 2026; Tyler: "add Echo in to follow me and maybe some random sayings
## she would say pop up from her; we'll build it better later, this is just testing").
## Floats at the player's right shoulder, eases after them, looks at the camera, and every so often says a line from
## data/echo/sayings.json ("idle") in a floating caption that fades in and out. Added by scripts/hub_main.gd.
## Turn off: ENABLED := false. Her body is scripts/ui/echo_actor.gd (the orb now; the baby dragon swaps in there).

const EchoActor := preload("res://scripts/ui/echo_actor.gd")
const SAYINGS := "res://data/echo/sayings.json"
const ENABLED := true
const OFFSET := Vector3(0.75, 1.95, 0.35)   ## player space: right, up, behind (the player faces -Z)
const FOLLOW := 4.0                          ## how quickly she catches up (higher = tighter)
const JUMP_AFTER := 30.0                     ## farther than this (fast travel): she appears beside you at once
const FIRST_SAY := 6.0
const GAP := Vector2(22.0, 45.0)             ## seconds between lines
const SHOW := 5.0                            ## seconds a line stays up
const MOODS: Array[String] = ["Happy", "Curious", "Excited"]

var actor: Node3D
var bubble: Label3D
var _player: Node3D
var _lines: Array = []
var _last := -1
var _say_t := FIRST_SAY
var _show_t := 0.0
var _placed := false


func _ready() -> void:
	if not ENABLED:
		queue_free()
		return
	name = "EchoCompanion"
	top_level = true
	actor = EchoActor.new()
	actor.name = "Echo"
	actor.scale = Vector3.ONE * 1.2
	add_child(actor)
	bubble = Label3D.new()
	bubble.name = "Saying"
	bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bubble.no_depth_test = true
	bubble.pixel_size = 0.0022
	bubble.font_size = 44
	bubble.outline_size = 14
	bubble.modulate = Color(0.86, 0.9, 1.0, 0.0)
	bubble.outline_modulate = Color(0.12, 0.06, 0.3, 0.0)
	bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble.width = 520.0
	bubble.position = Vector3(0.0, 0.42, 0.0)
	bubble.render_priority = 10
	add_child(bubble)
	_lines = load_lines("idle")


static func load_lines(pool: String) -> Array:
	if not FileAccess.file_exists(SAYINGS):
		return []
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAYINGS))
	if d is Dictionary and (d as Dictionary).get(pool) is Array:
		return (d as Dictionary)[pool] as Array
	return []


func _process(delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
		if _player == null:
			return
	var b: Basis = _player.global_transform.basis.orthonormalized()
	var target: Vector3 = _player.global_position + b * OFFSET
	if not _placed or global_position.distance_to(target) > JUMP_AFTER:
		global_position = target
		_placed = true
	else:
		global_position = global_position.lerp(target, 1.0 - exp(-FOLLOW * delta))
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam:
		actor.call("look_at_point", cam.global_position)
	_tick_sayings(delta)


func _tick_sayings(delta: float) -> void:
	if _show_t > 0.0:
		_show_t -= delta
		var a: float = clampf(minf((SHOW - _show_t) / 0.4, _show_t / 0.6), 0.0, 1.0)
		bubble.modulate.a = a
		bubble.outline_modulate.a = a * 0.9
		if _show_t <= 0.0:
			bubble.modulate.a = 0.0
			bubble.outline_modulate.a = 0.0
			actor.call("mood", "")
		return
	_say_t -= delta
	if _say_t <= 0.0 and not _lines.is_empty():
		var i: int = randi() % _lines.size()
		if _lines.size() > 1 and i == _last:
			i = (i + 1) % _lines.size()
		_last = i
		say(str(_lines[i]))


## Show one line now (tests and other scripts can call this too).
func say(text: String) -> void:
	bubble.text = text
	_show_t = SHOW
	_say_t = randf_range(GAP.x, GAP.y)
	actor.call("mood", MOODS[randi() % MOODS.size()])
