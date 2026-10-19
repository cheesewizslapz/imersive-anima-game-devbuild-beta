extends RefCounted
## Small builders the menu screens share (menus_v1, Oct 11, 2026): labels, buttons, a centred panel, a row.
## Styling comes from the menu Theme (themes/menu_theme.gd) through type variations; nothing here sets colours.


static func label(text: String, variation: String = "", wrapped: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	if variation != "":
		l.theme_type_variation = variation
	if wrapped:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func button(text: String, on_press: Callable = Callable(), variation: String = "", min_w: float = 0.0) -> Button:
	var b := Button.new()
	b.text = text
	if variation != "":
		b.theme_type_variation = variation
	if min_w > 0.0:
		b.custom_minimum_size.x = min_w
	b.focus_mode = Control.FOCUS_ALL
	if on_press.is_valid():
		b.pressed.connect(on_press)
	return b


## A full-screen Control holding one centred MenuPanel; returns [screen_root, content VBox].
static func centred_panel(min_size: Vector2, max_fraction: Vector2 = Vector2(0.92, 0.9)) -> Array:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var centre := CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(centre)
	var panel := PanelContainer.new()
	panel.theme_type_variation = "MenuPanel"
	panel.custom_minimum_size = min_size
	panel.set_meta(&"max_fraction", max_fraction)
	centre.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	return [root, box, panel]


## Keeps a panel inside the visible area (UI scale and small windows): shrinks its minimum size to fit.
static func fit_panel(panel: Control, want: Vector2) -> void:
	var vp := panel.get_viewport()
	if vp == null:
		return
	var vis := vp.get_visible_rect().size
	var frac: Vector2 = panel.get_meta(&"max_fraction", Vector2(0.92, 0.9))
	panel.custom_minimum_size = Vector2(minf(want.x, vis.x * frac.x), minf(want.y, vis.y * frac.y))


static func hsep() -> HSeparator:
	var s := HSeparator.new()
	s.add_theme_constant_override("separation", 6)
	return s


static func spacer(h: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size.y = h
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


## "1 h 05 m" / "12 m" / "40 s".
static func playtime_text(seconds: float) -> String:
	var s := int(seconds)
	if s >= 3600:
		return "%d h %02d m" % [floori(s / 3600.0), floori((s % 3600) / 60.0)]
	if s >= 60:
		return "%d m" % floori(s / 60.0)
	return "%d s" % s
