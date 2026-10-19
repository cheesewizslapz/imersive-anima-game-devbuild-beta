extends Control
## Edit Mode (hud-build, Oct 14, 2026): dims the screen, draws an 8 px grid and the centre lines under the HUD
## modules, and shows a small panel: which layout, how to move things, switch layout, reset, health colour, the
## game's UI scale (the same setting as Settings > Interface > UI scale) and Done. Changes save by themselves
## (user://layouts/layout_<preset>.json) every time a module is dropped.

var root: Control
var _scale_label: Label


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel := PanelContainer.new()
	panel.theme_type_variation = "HudPanel"
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	# centred on the screen, a little above the middle (the frames sit around the edges)
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -330
	panel.offset_right = 330
	panel.offset_top = -210
	panel.offset_bottom = -210
	panel.grow_vertical = Control.GROW_DIRECTION_END
	panel.custom_minimum_size = Vector2(660, 0)
	add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)
	var title := Label.new()
	title.theme_type_variation = "HudTitle"
	title.text = "Edit Mode: %s" % str(root.get("layout").get("name", "")) if root else "Edit Mode"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var hint := Label.new()
	hint.theme_type_variation = "HudDim"
	hint.text = "Drag a frame to move it (hold Shift: no snapping)  ·  Mouse wheel: size  ·  Right-click: hide / show\nEvery change saves by itself. F8 or Done to finish."
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(hint)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	box.add_child(row)
	row.add_child(_button("Reset this layout", func() -> void: HudService.reset_layout(HudService.preset if root == null else str(root.get("preset")))))
	var hs := _button("Health: %s" % HudService.health_style.capitalize(), Callable())
	hs.pressed.connect(func() -> void:
		HudService.set_health_style("palette" if HudService.health_style == "green" else "green")
		hs.text = "Health: %s" % HudService.health_style.capitalize())
	row.add_child(hs)
	row.add_child(_button("Done", func() -> void: HudService.set_edit_mode(false)))
	var srow := HBoxContainer.new()
	srow.alignment = BoxContainer.ALIGNMENT_CENTER
	srow.add_theme_constant_override("separation", 8)
	box.add_child(srow)
	var sl := Label.new()
	sl.theme_type_variation = "HudBody"
	sl.text = "UI scale"
	srow.add_child(sl)
	var slider := HSlider.new()
	slider.min_value = 0.75
	slider.max_value = 2.0
	slider.step = 0.05
	slider.custom_minimum_size = Vector2(260, 20)
	var reg := get_node_or_null(^"/root/SettingsRegistry")
	slider.value = float(reg.call("get_value", "ui_scale")) if reg else 1.0
	srow.add_child(slider)
	_scale_label = Label.new()
	_scale_label.theme_type_variation = "HudNumber"
	_scale_label.text = "%d%%" % roundi(slider.value * 100.0)
	srow.add_child(_scale_label)
	slider.drag_ended.connect(func(_changed: bool) -> void:
		var r := get_node_or_null(^"/root/SettingsRegistry")
		if r:
			r.call("set_value", "ui_scale", slider.value)
		else:
			get_tree().root.content_scale_factor = slider.value)
	slider.value_changed.connect(func(v: float) -> void: _scale_label.text = "%d%%" % roundi(v * 100.0))


func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.theme_type_variation = "HudMicro"
	b.custom_minimum_size = Vector2(0, 32)
	b.focus_mode = Control.FOCUS_NONE
	if cb.is_valid():
		b.pressed.connect(cb)
	return b


func _draw() -> void:
	var dim := get_theme_color("dim_overlay", "HudColors")
	draw_rect(Rect2(Vector2.ZERO, size), dim, true)
	var line := Color(get_theme_color("edit_outline", "HudColors"), 0.07)
	var strong := Color(get_theme_color("edit_outline", "HudColors"), 0.16)
	var step := 8.0
	var x := 0.0
	while x < size.x:
		draw_line(Vector2(x, 0), Vector2(x, size.y), strong if int(x) % 64 == 0 else line, 1.0)
		x += step * 4.0
	var y := 0.0
	while y < size.y:
		draw_line(Vector2(0, y), Vector2(size.x, y), strong if int(y) % 64 == 0 else line, 1.0)
		y += step * 4.0
	var mid := get_theme_color("edit_outline_hot", "HudColors")
	draw_line(Vector2(size.x * 0.5, 0), Vector2(size.x * 0.5, size.y), Color(mid, 0.35), 1.0)
	draw_line(Vector2(0, size.y * 0.5), Vector2(size.x, size.y * 0.5), Color(mid, 0.35), 1.0)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()
