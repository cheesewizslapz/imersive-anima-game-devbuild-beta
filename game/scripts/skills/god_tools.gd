extends PanelContainer
## God mode's test buttons (skills helper, Oct 12, 2026): a small look-B card at the top left, shown only while god
## mode flies (G). "Drop a boss chest" puts a chest (scripts/skills/boss_chest.gd) on the ground at your feet.

const Style := preload("res://scripts/character/character_screen_style.gd")
const CHEST := preload("res://scripts/skills/boss_chest.gd")

var skills: Node
var chests_made: int = 0


func _ready() -> void:
	name = "GodTools"
	position = Vector2(24, 300)
	theme = Style.theme()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Style.PAPER_BG
	sb.border_color = Style.GOLD_B
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(10)
	add_theme_stylebox_override("panel", sb)
	var box := VBoxContainer.new()
	add_child(box)
	var l := Label.new()
	l.text = "God mode tools"
	l.theme_type_variation = "CharHeading"
	box.add_child(l)
	var b := Button.new()
	b.name = "DropChest"
	b.text = "Drop a boss chest"
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(drop_chest)
	box.add_child(b)
	visible = false


func _process(_d: float) -> void:
	var p: Node = skills.get("player") if skills and is_instance_valid(skills) else null
	var god := p.get_node_or_null(^"god_mode") if p else null
	visible = god != null and bool(god.get("flying"))


## Spawns a chest on the ground below the player. Returns it.
func drop_chest() -> Node3D:
	var p: Node3D = skills.get("player")
	var god := p.get_node_or_null(^"god_mode")
	var at := p.global_position
	if god and god.has_method("_ground_below"):
		var y := float(god.call("_ground_below", at))
		if not is_nan(y):
			at.y = y
	var c: Node3D = CHEST.new()
	var scene := get_tree().current_scene
	(scene if scene else get_tree().root).add_child(c)
	c.global_position = at + (-p.global_transform.basis.z) * 1.6
	c.rotation.y = p.rotation.y
	chests_made += 1
	return c
