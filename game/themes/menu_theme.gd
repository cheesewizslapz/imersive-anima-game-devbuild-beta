extends RefCounted
## The menus' one Theme (menus_v1, Oct 11, 2026): every menu screen takes its look from here, nothing is styled
## node by node. The same look as the game's HUD and map: dark glass panels with a thin teal rim, teal headings,
## gold values, Godot's built-in font (made bolder for titles; no font files). build() makes the Theme for a text
## size and the high-contrast option; named variations: MenuTitle, MenuHeading, MenuDim, MenuValue, MenuTag,
## MenuPanel, MenuRow, MenuCard, SlotButton, DangerButton, TabButton.
## A later skin pass (glow borders, a holo overlay, tweens) only has to change this file.

const TEAL := Color(0.25, 0.94, 0.85)
const VIOLET := Color(0.71, 0.36, 1.0)
const GOLD := Color(1.0, 0.83, 0.42)
const INK := Color(0.02, 0.03, 0.08)
const TEXT := Color(0.93, 0.93, 0.9)
const MUTED := Color(0.64, 0.72, 0.82)
const GLASS := Color(0.06, 0.065, 0.09, 0.9)
const BUTTON := Color(0.12, 0.16, 0.25, 0.95)
const HOVER := Color(0.16, 0.42, 0.45, 0.98)
const DANGER := Color(0.55, 0.16, 0.2, 0.98)
const BASE_SIZE := 20                      ## body text px at 1080p (the Xbox guideline asks for at least 18)


static func _box(bg: Color, border: Color = Color(0, 0, 0, 0), width: int = 0, radius: int = 6, margin: float = 8.0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(width)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(margin)
	sb.anti_aliasing = true
	return sb


static func _bold() -> Font:
	var fv := FontVariation.new()
	fv.base_font = ThemeDB.fallback_font
	fv.variation_embolden = 0.9
	return fv


static func build(text_scale: float = 1.0, high_contrast: bool = false) -> Theme:
	var t := Theme.new()
	var fs := func(px: float) -> int: return maxi(roundi(px * text_scale), 10)
	var outline := 6 if high_contrast else 0
	var glass := Color(0.02, 0.025, 0.04, 1.0) if high_contrast else GLASS
	t.default_font = ThemeDB.fallback_font
	t.default_font_size = fs.call(BASE_SIZE)
	var bold := _bold()

	# labels
	t.set_color("font_color", "Label", TEXT)
	t.set_color("font_outline_color", "Label", INK)
	t.set_constant("outline_size", "Label", outline)
	t.set_color("font_shadow_color", "Label", Color(0, 0, 0, 0.6))
	t.set_constant("shadow_offset_x", "Label", 1)
	t.set_constant("shadow_offset_y", "Label", 1)
	for v: Array in [["MenuTitle", 36, TEAL, true], ["MenuHeading", 23, TEAL, true], ["MenuDim", 16, MUTED, false],
			["MenuValue", 19, GOLD, false], ["MenuTag", 14, VIOLET, false]]:
		t.set_type_variation(v[0], "Label")
		t.set_font_size("font_size", v[0], fs.call(float(v[1])))
		t.set_color("font_color", v[0], v[2])
		if v[3]:
			t.set_font("font", v[0], bold)
		t.set_constant("outline_size", v[0], maxi(outline, 4 if v[0] == "MenuTitle" else 0))

	# panels
	t.set_stylebox("panel", "PanelContainer", _box(glass, Color(TEAL, 0.55), 1, 10, 18))
	t.set_type_variation("MenuPanel", "PanelContainer")
	t.set_stylebox("panel", "MenuPanel", _box(glass, Color(TEAL, 0.65), 2, 12, 22))
	t.set_type_variation("MenuRow", "PanelContainer")
	t.set_stylebox("panel", "MenuRow", _box(Color(1, 1, 1, 0.035), Color(0, 0, 0, 0), 0, 6, 6))
	t.set_type_variation("MenuCard", "PanelContainer")
	t.set_stylebox("panel", "MenuCard", _box(Color(0.09, 0.11, 0.17, 0.95), Color(TEAL, 0.35), 1, 8, 10))
	t.set_stylebox("panel", "Panel", _box(glass, Color(TEAL, 0.55), 1, 10, 0))

	# buttons (focus = a bright teal rim, so keyboard and gamepad always show where they are)
	var normal := _box(BUTTON, Color(TEAL, 0.0), 0, 6, 8)
	normal.content_margin_left = 14
	normal.content_margin_right = 14
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = HOVER
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.1, 0.55, 0.52, 1.0)
	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color(0.1, 0.12, 0.17, 0.7)
	var focus := _box(Color(0, 0, 0, 0), TEAL, 2, 6, 8)
	focus.draw_center = false
	focus.expand_margin_left = 2
	focus.expand_margin_right = 2
	focus.expand_margin_top = 2
	focus.expand_margin_bottom = 2
	for ty: String in ["Button", "OptionButton", "CheckButton", "CheckBox"]:
		t.set_stylebox("normal", ty, normal)
		t.set_stylebox("hover", ty, hover)
		t.set_stylebox("pressed", ty, pressed)
		t.set_stylebox("hover_pressed", ty, pressed)
		t.set_stylebox("disabled", ty, disabled)
		t.set_stylebox("focus", ty, focus)
		t.set_color("font_color", ty, TEXT)
		t.set_color("font_hover_color", ty, Color.WHITE)
		t.set_color("font_pressed_color", ty, Color.WHITE)
		t.set_color("font_focus_color", ty, Color.WHITE)
		t.set_color("font_hover_pressed_color", ty, Color.WHITE)
		t.set_color("font_disabled_color", ty, Color(MUTED, 0.6))
		t.set_color("font_outline_color", ty, INK)
		t.set_constant("outline_size", ty, outline)
	var check_bg := normal.duplicate() as StyleBoxFlat
	check_bg.bg_color = Color(0, 0, 0, 0)
	for st: String in ["normal", "hover", "pressed", "hover_pressed"]:
		t.set_stylebox(st, "CheckButton", check_bg if st == "normal" else hover)
	# the on / off switch: drawn here so "off" reads clearly on the dark rows
	var sw_on := _switch(true)
	var sw_off := _switch(false)
	for nm: String in ["checked", "checked_mirrored", "checked_disabled", "checked_disabled_mirrored"]:
		t.set_icon(nm, "CheckButton", sw_on)
	for nm: String in ["unchecked", "unchecked_mirrored", "unchecked_disabled", "unchecked_disabled_mirrored"]:
		t.set_icon(nm, "CheckButton", sw_off)
	t.set_type_variation("SlotButton", "Button")
	var slot := normal.duplicate() as StyleBoxFlat
	slot.bg_color = Color(0.07, 0.09, 0.14, 1.0)
	slot.border_color = Color(TEAL, 0.35)
	slot.set_border_width_all(1)
	t.set_stylebox("normal", "SlotButton", slot)
	t.set_color("font_color", "SlotButton", GOLD)
	t.set_type_variation("DangerButton", "Button")
	var danger := hover.duplicate() as StyleBoxFlat
	danger.bg_color = DANGER
	t.set_stylebox("hover", "DangerButton", danger)
	t.set_stylebox("pressed", "DangerButton", danger)
	t.set_type_variation("TabButton", "Button")
	var tab := normal.duplicate() as StyleBoxFlat
	tab.bg_color = Color(0.08, 0.1, 0.16, 0.9)
	t.set_stylebox("normal", "TabButton", tab)
	var tab_on := tab.duplicate() as StyleBoxFlat
	tab_on.bg_color = Color(0.12, 0.3, 0.33, 1.0)
	tab_on.border_color = TEAL
	tab_on.border_width_bottom = 3
	t.set_stylebox("pressed", "TabButton", tab_on)
	t.set_stylebox("hover_pressed", "TabButton", tab_on)
	t.set_font_size("font_size", "TabButton", fs.call(21.0))

	# sliders
	var track := _box(Color(0.1, 0.13, 0.2, 1.0), Color(0, 0, 0, 0), 0, 4, 0)
	track.content_margin_top = 4
	track.content_margin_bottom = 4
	var fill := _box(Color(TEAL, 0.85), Color(0, 0, 0, 0), 0, 4, 0)
	fill.content_margin_top = 4
	fill.content_margin_bottom = 4
	t.set_stylebox("slider", "HSlider", track)
	t.set_stylebox("grabber_area", "HSlider", fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", fill)
	t.set_icon("grabber", "HSlider", _dot(18, TEXT))
	t.set_icon("grabber_highlight", "HSlider", _dot(20, GOLD))

	# popups (the dropdown lists), line edits, scroll bars, tooltips
	t.set_stylebox("panel", "PopupMenu", _box(Color(0.05, 0.06, 0.1, 0.98), Color(TEAL, 0.6), 1, 6, 6))
	t.set_stylebox("hover", "PopupMenu", _box(HOVER, Color(0, 0, 0, 0), 0, 4, 4))
	t.set_color("font_color", "PopupMenu", TEXT)
	t.set_color("font_hover_color", "PopupMenu", Color.WHITE)
	t.set_font_size("font_size", "PopupMenu", fs.call(19.0))
	t.set_stylebox("normal", "LineEdit", _box(Color(0.05, 0.07, 0.11, 1.0), Color(TEAL, 0.5), 1, 6, 8))
	t.set_stylebox("focus", "LineEdit", focus)
	t.set_color("font_color", "LineEdit", TEXT)
	t.set_stylebox("scroll", "VScrollBar", _box(Color(1, 1, 1, 0.04), Color(0, 0, 0, 0), 0, 4, 2))
	t.set_stylebox("grabber", "VScrollBar", _box(Color(TEAL, 0.45), Color(0, 0, 0, 0), 0, 4, 2))
	t.set_stylebox("grabber_highlight", "VScrollBar", _box(Color(TEAL, 0.8), Color(0, 0, 0, 0), 0, 4, 2))
	t.set_stylebox("grabber_pressed", "VScrollBar", _box(TEAL, Color(0, 0, 0, 0), 0, 4, 2))
	t.set_stylebox("panel", "TooltipPanel", _box(Color(0.03, 0.04, 0.07, 0.97), Color(TEAL, 0.6), 1, 6, 8))
	t.set_color("font_color", "TooltipLabel", TEXT)
	t.set_font_size("font_size", "TooltipLabel", fs.call(17.0))
	return t


static func _dot(px: int, c: Color) -> ImageTexture:
	var img := Image.create(px, px, false, Image.FORMAT_RGBA8)
	var r := float(px) * 0.5
	for y in px:
		for x in px:
			var d := Vector2(float(x) + 0.5 - r, float(y) + 0.5 - r).length()
			var a := clampf(r - d, 0.0, 1.0)
			var edge := clampf(r - 2.0 - d, 0.0, 1.0)
			img.set_pixel(x, y, Color(INK.lerp(c, edge), a))
	return ImageTexture.create_from_image(img)


## A 48x26 switch: on = teal with the knob right, off = a slate outline with the knob left.
## v4.0: `colours` = [on fill, on rim, off fill, off rim, off knob] for another look (character_screen_style's menus).
static func _switch(on: bool, colours: Array = []) -> ImageTexture:
	var w := 48
	var h := 26
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var r := float(h) * 0.5
	var fill := Color(TEAL, 0.95) if on else Color(0.16, 0.2, 0.3, 1.0)
	var rim := TEAL if on else Color(0.55, 0.62, 0.75, 1.0)
	var off_knob := Color(0.62, 0.68, 0.78)
	if colours.size() >= 5:
		fill = colours[0] if on else colours[2]
		rim = colours[1] if on else colours[3]
		off_knob = colours[4]
	var knob_x := float(w) - r if on else r
	for y in h:
		for x in w:
			var px := Vector2(float(x) + 0.5, float(y) + 0.5)
			# distance to the pill's centre line
			var cx := clampf(px.x, r, float(w) - r)
			var d := px.distance_to(Vector2(cx, r))
			var a := clampf(r - d, 0.0, 1.0)
			if a <= 0.0:
				continue
			var c := rim if d > r - 2.0 else fill
			var kd := px.distance_to(Vector2(knob_x, r))
			if kd < r - 4.0:
				c = Color.WHITE if on else off_knob
			elif kd < r - 3.0:
				c = c.lerp(Color.WHITE if on else off_knob, r - 3.0 - kd)
			img.set_pixel(x, y, Color(c, a))
	return ImageTexture.create_from_image(img)
