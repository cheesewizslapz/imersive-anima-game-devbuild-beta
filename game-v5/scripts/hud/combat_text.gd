extends Control
## First-playable S4 (2026-10-29): floating combat numbers, after v4.3 hud/widgets/combat_text.gd, fed directly:
## player_melee.gd hit_landed (damage dealt, pale gold) and graves.gd damaged (damage taken, red). Each number rises
## 1.2 m over 1.1 s above the world point and fades. Full-screen layer that never takes the mouse.

const Style := preload("res://scripts/hud/hud_style.gd")
const LIFE_S := 1.1
const RISE_M := 1.2
const MAX_LIVE := 24

var live: Array = []          ## {label, at: Vector3, t}
var popped: int = 0           ## total numbers shown (tests read it)
var last_text: String = ""
var player_fn: Callable = Callable()   ## () -> Node3D (where "damage taken" numbers appear)


func _init() -> void:
	name = "CombatText"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)   # whole screen (the plain preset left it 0x0, 2026-10-29)


func bind(melee: Node, graves: Node, p_player_fn: Callable) -> void:
	player_fn = p_player_fn
	if melee != null:
		melee.connect("hit_landed", func(_ab: String, t: Node3D, amount: int) -> void:
			if t != null and is_instance_valid(t):
				pop(str(amount), t.global_position + Vector3(0, 2.0, 0), Color(1.0, 0.86, 0.45)))
	if graves != null:
		graves.connect("damaged", func(amount: int) -> void:
			var p: Node3D = player_fn.call() if player_fn.is_valid() else null
			pop("-%d" % amount, (p.global_position if p != null else Vector3.ZERO) + Vector3(0, 2.0, 0), Color(0.95, 0.3, 0.25)))


func pop(text: String, at: Vector3, colour: Color) -> void:
	var l := Style.label(22, colour)
	l.text = text
	add_child(l)
	live.append({"label": l, "at": at, "t": 0.0})
	popped += 1
	last_text = text
	while live.size() > MAX_LIVE:
		(live.pop_front().label as Label).queue_free()
	_place(live[-1])


func _place(e: Dictionary) -> void:
	var l: Label = e.label
	var cam := get_viewport().get_camera_3d() if get_viewport() != null else null
	var k := float(e.t) / LIFE_S
	var w: Vector3 = e.at + Vector3(0, RISE_M * k, 0)
	if cam != null and not cam.is_position_behind(w):
		l.position = cam.unproject_position(w) - l.size * 0.5
		l.visible = true
	else:
		l.visible = false
	l.modulate.a = 1.0 - k * k


func _process(delta: float) -> void:
	for i: int in range(live.size() - 1, -1, -1):
		var e: Dictionary = live[i]
		e.t = float(e.t) + delta
		if float(e.t) >= LIFE_S:
			(e.label as Label).queue_free()
			live.remove_at(i)
		else:
			_place(e)
