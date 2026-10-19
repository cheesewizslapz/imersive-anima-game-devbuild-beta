extends Control
## One ability bar slot (skills helper, Oct 12, 2026): a gold-framed kit slot with the ability's icon, its key number
## under it, a cooldown sweep and a dim veil when it can't be used right now. Used by the HUD bar
## (scripts/skills/ability_bar.gd) and the Skills tab's bar editor. Drop an ability on it to place it; right-click
## clears it. A slot holding a macro shows an "M" (macros run later).

signal dropped(index: int, ability_id: String)
signal cleared(index: int)
signal pressed(index: int)

const Style := preload("res://scripts/character/character_screen_style.gd")

var index: int = 0
var key_text: String = ""
var ability_id: String = ""
var macro: bool = false
var cooldown_frac: float = 0.0        ## 0 = ready, 1 = just used
var dim: bool = false
var size_px: float = 64.0
var _icon: TextureRect
var _num: Label
var _frame: Panel


func _ready() -> void:
	custom_minimum_size = Vector2(size_px, size_px + 18)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_frame = Panel.new()
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.size = Vector2(size_px, size_px)
	var sb := Style._kit("item_slot", [18, 28, 18, 16], [8, 4, 8, 8])
	_frame.add_theme_stylebox_override("panel", sb)
	add_child(_frame)
	_icon = TextureRect.new()
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.position = Vector2(size_px * 0.14, size_px * 0.14)
	_icon.size = Vector2(size_px * 0.72, size_px * 0.72)
	add_child(_icon)
	_num = Label.new()
	_num.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_num.position = Vector2(0, size_px - 2)
	_num.size = Vector2(size_px, 18)
	_num.add_theme_font_size_override("font_size", 14)
	_num.add_theme_color_override("font_color", Style.CREAM)
	_num.add_theme_constant_override("outline_size", 5)
	_num.add_theme_color_override("font_outline_color", Color(0.2, 0.08, 0.04))
	add_child(_num)
	refresh()


func set_ability(id: String, is_macro: bool = false) -> void:
	ability_id = id
	macro = is_macro
	refresh()


func refresh() -> void:
	if _icon == null:
		return
	var ads := get_node_or_null(^"/root/AdventureSkills")
	_icon.texture = ads.call("ability_icon", ability_id) if ads and ability_id != "" else null
	_num.text = key_text
	tooltip_text = str((ads.call("ability", ability_id) as Dictionary).get("name", "")) if ads and ability_id != "" else ("Macro (later)" if macro else "")
	queue_redraw()


func _draw() -> void:
	var r := Rect2(Vector2(size_px * 0.12, size_px * 0.12), Vector2(size_px * 0.76, size_px * 0.76))
	if macro and ability_id == "":
		draw_string(get_theme_default_font(), Vector2(size_px * 0.36, size_px * 0.62), "M", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Style.GOLD_B)
	if dim:
		draw_rect(r, Color(0.08, 0.05, 0.03, 0.55))
	if cooldown_frac > 0.001:
		var c := r.get_center()
		var rad := r.size.x * 0.75
		var pts := PackedVector2Array([c])
		var steps := 24
		var a0 := -PI * 0.5
		var a1 := a0 + TAU * cooldown_frac
		for i: int in steps + 1:
			var a := lerpf(a0, a1, float(i) / steps)
			pts.append(c + Vector2(cos(a), sin(a)) * rad)
		# clip the sweep to the icon square
		var clipped := Geometry2D.intersect_polygons(pts, PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]))
		for poly: PackedVector2Array in clipped:
			draw_colored_polygon(poly, Color(0.05, 0.03, 0.02, 0.62))


func _get_drag_data(_at: Vector2) -> Variant:
	return null


func _can_drop_data(_at: Vector2, data: Variant) -> bool:
	return data is Dictionary and (data as Dictionary).has("adventure_ability")


func _drop_data(_at: Vector2, data: Variant) -> void:
	dropped.emit(index, str((data as Dictionary)["adventure_ability"]))


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			cleared.emit(index)
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			pressed.emit(index)
			accept_event()
