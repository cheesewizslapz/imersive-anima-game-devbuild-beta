extends PanelContainer
## The HUD target frame (skills helper, Oct 12, 2026), look B: a small parchment card at the top left showing the
## current target's kind, the level a node needs (red when yours is lower), a health bar for a creature and the
## distance (red past reach). Notify's "hint" lane ("Too far", "Bite!") sits right under it. Hidden with no target.

const Style := preload("res://scripts/character/character_screen_style.gd")
const BAR_W := 230.0

var skills: Node
var _icon: TextureRect
var _kind: Label
var _need: Label
var _dist: Label
var _hp: ProgressBar
var _t := 0.0


func _ready() -> void:
	name = "TargetFrame"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = Vector2(24, 96)
	custom_minimum_size = Vector2(340, 0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Style.PAPER_BG
	sb.border_color = Style.GOLD_B
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(10)
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 4
	add_theme_stylebox_override("panel", sb)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	add_child(row)
	_icon = TextureRect.new()
	_icon.custom_minimum_size = Vector2(56, 56)
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(_icon)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	row.add_child(col)
	_kind = _label(19, Style.INK_B)
	col.add_child(_kind)
	_need = _label(15, Style.INK_DIM)
	col.add_child(_need)
	_hp = ProgressBar.new()
	_hp.custom_minimum_size = Vector2(BAR_W, 12)
	_hp.show_percentage = false
	var bg := StyleBoxFlat.new()
	bg.bg_color = Style.BAR_BG
	bg.set_corner_radius_all(4)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Style.HP_FILL
	fill.set_corner_radius_all(4)
	_hp.add_theme_stylebox_override("background", bg)
	_hp.add_theme_stylebox_override("fill", fill)
	col.add_child(_hp)
	_dist = _label(14, Style.INK_DIM)
	col.add_child(_dist)
	visible = false


func _label(sz: int, c: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", c)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _process(delta: float) -> void:
	_t -= delta
	if _t > 0.0:
		return
	_t = 0.1
	if skills == null or not is_instance_valid(skills) or not bool(skills.call("target_valid")):
		visible = false
		return
	visible = true
	var t: Node3D = skills.get("target")
	var ads := get_node_or_null(^"/root/AdventureSkills")
	var kind := str(skills.call("target_kind"))
	_hp.visible = false
	_need.visible = false
	_icon.texture = null
	match kind:
		"gather":
			var info: Dictionary = t.call("target_info")
			_kind.text = str(info.get("kind", ""))
			var sk := str(info.get("skill", ""))
			var need := int(info.get("level", 1))
			var mine := int(ads.call("level", sk)) if ads else 1
			_need.visible = true
			_need.text = "%s level %d%s" % [str(info.get("skill_label", sk)), need, "  (grows back soon)" if bool(info.get("depleted", false)) else ""]
			_need.add_theme_color_override("font_color", Style.RED if mine < need else Style.INK_DIM)
			_icon.texture = ads.call("skill_icon", sk) if ads else null
		"creature":
			_kind.text = _creature_kind(t)
			if t.get("hp") != null and t.get("max_hp") != null:
				_hp.visible = true
				_hp.max_value = float(t.get("max_hp"))
				_hp.value = float(t.get("hp"))
			_icon.texture = ads.call("skill_icon", "attack") if ads else null
		"chest":
			_kind.text = "Boss chest"
		"pickup":
			_kind.text = "Dropped item"
			var inv := get_node_or_null(^"/root/Inventory")
			if inv:
				_icon.texture = inv.call("picture", {"id": str(t.get("item_id"))})
		_:
			_kind.text = "Something"
	var d := float(skills.call("distance_to_target"))
	var ok := bool(skills.call("in_reach"))
	_dist.text = "%d m%s" % [int(round(d)), "" if ok or kind == "thing" else "   out of reach"]
	_dist.add_theme_color_override("font_color", Style.INK_DIM if ok else Style.RED)


static func _creature_kind(t: Node) -> String:
	var k := str(t.get("kind")) if t.get("kind") != null else ""
	var sec := str(t.get("section_name")) if t.get("section_name") != null else ""
	if sec == "dummy":
		return "Training dummy"
	if sec == "construct":
		return "Crystal construct"
	if k != "":
		return k.capitalize()
	return sec.capitalize() if sec != "" else "Creature"
