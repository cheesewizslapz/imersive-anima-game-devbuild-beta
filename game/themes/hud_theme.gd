extends RefCounted
## The HUD's one Theme (hud-build, Oct 14, 2026). build(tokens) turns data/hud/theme_tokens.json into a Godot Theme:
## every HUD colour, border, frame, bar fill and text size comes from here, so a reskin is one file (the tokens) and
## nothing in a HUD widget is styled node by node. It sits on the HUD's root only, so the game's menus
## (themes/menu_theme.gd) keep their own look.
## Named parts:
##  - colours: type "HudColors" (every token colour by its name, plus rarity_0..rarity_5)
##  - numbers: type "HudColors" constants (slot_px, slot_small_px, bar_height, ornament_px, fs_title, fs_body...)
##  - frames: type "HudParts" styleboxes (slot, slot_small, slot_hover, ring, bar_frame, chat_bg)
##  - variations: HudPanel, HudPanelPlain, HudTooltip (PanelContainer); HudTitle, HudName, HudBody, HudDim, HudSmall,
##    HudNumber, HudError, HudKey (Label); HudHealth, HudHealthLow, HudMana, HudEnergy, HudRage, HudXP, HudXPRested,
##    HudCast, HudCastFail (ProgressBar); HudMicro, HudTab (Button); HudChatInput (LineEdit).

const OrnateBox := preload("res://scripts/hud/ornate_box.gd")
const VoidBox := preload("res://scripts/hud/void_box.gd")   # Oct 14 evening: the void glass frame (tokens frame_style "void")
const TOKENS_PATH := "res://data/hud/theme_tokens.json"


static func load_tokens(path: String = TOKENS_PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}


static func col(tokens: Dictionary, key: String, fallback: Color = Color.MAGENTA) -> Color:
	var cs: Dictionary = tokens.get("colors", {})
	if not cs.has(key):
		return fallback
	return Color.from_string(str(cs[key]), fallback)


static func rarity_color(tokens: Dictionary, tier: int) -> Color:
	var r: Array = tokens.get("rarity", [])
	if r.is_empty():
		return Color.WHITE
	var e: Dictionary = r[clampi(tier, 0, r.size() - 1)]
	return Color.from_string(str(e.get("color", "#ffffff")), Color.WHITE)


static func rarity_name(tokens: Dictionary, tier: int) -> String:
	var r: Array = tokens.get("rarity", [])
	if r.is_empty():
		return ""
	var e: Dictionary = r[clampi(tier, 0, r.size() - 1)]
	return str(e.get("name", ""))


static func _flat(bg: Color, border: Color, w: int, radius: int, margin: float) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(w)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(margin)
	sb.anti_aliasing = true
	return sb


static func _ornate(tokens: Dictionary, bg_key: String, margin: float, corners: bool = true, top_gem: bool = false) -> StyleBox:
	if str(tokens.get("frame_style", "ornate")) == "void":
		var v: StyleBox = VoidBox.new()
		v.set("bg", col(tokens, bg_key))
		v.set("rim_dark", col(tokens, "border_dark"))
		v.set("rim", col(tokens, "border_gold"))
		v.set("rim_inner", col(tokens, "border_gold_bright"))
		v.set("glow", col(tokens, "ornament"))
		v.set("width", int(tokens.get("border_width", 2)))
		v.set("radius", int(tokens.get("corner_radius", 10)))
		v.set("glow_px", int(tokens.get("glow_px", 6)))
		v.set("sheen", float(tokens.get("sheen", 0.03)))
		v.set("nodes", corners)   # crystal nodes on the big frames only, not on every slot
		v.set_content_margin_all(margin)
		return v
	var o: StyleBox = OrnateBox.new()
	o.set("bg", col(tokens, bg_key))
	o.set("border", col(tokens, "border_gold"))
	o.set("border_bright", col(tokens, "border_gold_bright"))
	o.set("dark", col(tokens, "border_dark"))
	o.set("ornament", col(tokens, "ornament"))
	o.set("width", int(tokens.get("border_width", 2)))
	o.set("ornament_px", float(tokens.get("ornament_px", 7)))
	o.set("corners", corners)
	o.set("top_gem", top_gem)
	o.set_content_margin_all(margin)
	return o


## Sets a frame's main rim colour on either frame style (ornate calls it "border", void calls it "rim").
static func _set_rim(box: StyleBox, c: Color) -> void:
	box.set("border", c)
	box.set("rim", c)


static func _bar(tokens: Dictionary, fill_key: String) -> Array[StyleBox]:
	var r := int(tokens.get("corner_radius", 4))
	var br := int(r / 2.0) if str(tokens.get("frame_style", "ornate")) == "void" else mini(r, 3)
	var back := _flat(col(tokens, "bar_back"), col(tokens, "border_dark"), 1, br, 0.0)
	var fill := _flat(col(tokens, fill_key), Color(1, 1, 1, 0.0), 0, maxi(br - 1, 0), 0.0)
	fill.border_width_top = 1
	fill.border_color = Color(col(tokens, fill_key).lightened(0.45), 0.9)   # a light top edge: a little shine
	return [back, fill]


static func build(tokens: Dictionary) -> Theme:
	var t := Theme.new()
	var fsz: Dictionary = tokens.get("font_sizes", {})
	var fs := func(k: String, d: int) -> int: return int(fsz.get(k, d))
	t.default_font = ThemeDB.fallback_font
	t.default_font_size = fs.call("body", 15)
	var bold := FontVariation.new()
	bold.base_font = ThemeDB.fallback_font
	bold.variation_embolden = 0.8

	# colours and numbers anyone can read: get_theme_color("health", "HudColors")
	var cs: Dictionary = tokens.get("colors", {})
	for k: String in cs.keys():
		t.set_color(k, "HudColors", col(tokens, k))
	var hs_map: Dictionary = tokens.get("health_styles", {})
	var hkey := str(hs_map.get(str(tokens.get("health_style", "green")), "health"))
	t.set_color("health_now", "HudColors", col(tokens, hkey))
	var rar: Array = tokens.get("rarity", [])
	for i: int in rar.size():
		t.set_color("rarity_%d" % i, "HudColors", rarity_color(tokens, i))
	for k: String in ["slot_px", "slot_small_px", "bar_height", "ornament_px", "border_width", "corner_radius"]:
		t.set_constant(k, "HudColors", int(tokens.get(k, 0)))
	for k: String in ["title", "body", "small", "number", "big", "key"]:
		t.set_constant("fs_" + k, "HudColors", fs.call(k, 14))

	# frames
	t.set_type_variation("HudPanel", "PanelContainer")
	t.set_stylebox("panel", "HudPanel", _ornate(tokens, "panel_bg", 10.0))
	t.set_type_variation("HudPanelPlain", "PanelContainer")
	var plain := _flat(col(tokens, "panel_bg"), Color(col(tokens, "border_gold"), 0.75), 1, int(tokens.get("corner_radius", 4)), 8.0)
	t.set_stylebox("panel", "HudPanelPlain", plain)
	# windows (Oct 14 evening): the window itself is void glass with crystal nodes; sections inside it are a faint
	# darker glass the window's galaxy shows through; HudSlot is a picture slot (bags, gear, collections)
	t.set_type_variation("HudWindow", "PanelContainer")
	t.set_stylebox("panel", "HudWindow", _ornate(tokens, "panel_bg", 16.0))
	t.set_type_variation("HudSection", "PanelContainer")
	var sec := _flat(Color(col(tokens, "panel_inner"), 0.42), Color(col(tokens, "border_gold"), 0.35), 1, maxi(int(int(tokens.get("corner_radius", 4)) / 2.0), 3), 10.0)
	t.set_stylebox("panel", "HudSection", sec)
	t.set_type_variation("HudSlot", "PanelContainer")
	var sl := _ornate(tokens, "panel_inner", 4.0, false)
	t.set_stylebox("panel", "HudSlot", sl)
	t.set_type_variation("HudTooltip", "PanelContainer")
	t.set_stylebox("panel", "HudTooltip", _ornate(tokens, "panel_inner", 12.0, true, true))
	var slot := _ornate(tokens, "panel_inner", 0.0, false)
	t.set_stylebox("slot", "HudParts", slot)
	var slot_hover := _ornate(tokens, "panel_inner", 0.0, false)
	_set_rim(slot_hover, Color(col(tokens, "border_gold_bright"), 1.0))
	t.set_stylebox("slot_hover", "HudParts", slot_hover)
	var ring := _ornate(tokens, "panel_inner", 0.0, false)
	ring.set("round_rim", true)
	ring.set("width", int(tokens.get("border_width", 2)) + 2)
	t.set_stylebox("ring", "HudParts", ring)
	t.set_stylebox("bar_frame", "HudParts", _ornate(tokens, "panel_bg", 6.0, true, true))
	t.set_stylebox("chat_bg", "HudParts", _flat(Color(col(tokens, "panel_inner"), 0.86), Color(col(tokens, "border_gold"), 0.45), 1, int(tokens.get("corner_radius", 4)), 6.0))

	# text
	t.set_color("font_color", "Label", col(tokens, "text"))
	t.set_color("font_shadow_color", "Label", Color(0, 0, 0, 0.75))
	t.set_constant("shadow_offset_x", "Label", 1)
	t.set_constant("shadow_offset_y", "Label", 1)
	t.set_color("font_outline_color", "Label", Color(0, 0, 0, 0.9))
	for v: Array in [["HudTitle", "title", "title_gold", true, 3], ["HudName", "body", "text", true, 3],
			["HudBody", "body", "text", false, 0], ["HudDim", "small", "text_dim", false, 0], ["HudSmall", "small", "text", false, 2],
			["HudNumber", "number", "text", true, 3], ["HudError", "big", "error_text", true, 4], ["HudKey", "key", "key_label", true, 3], ["HudCombat", "big", "text", true, 5]]:
		var nm: String = v[0]
		t.set_type_variation(nm, "Label")
		t.set_font_size("font_size", nm, fs.call(str(v[1]), 14))
		t.set_color("font_color", nm, col(tokens, str(v[2])))
		if bool(v[3]):
			t.set_font("font", nm, bold)
		t.set_constant("outline_size", nm, int(v[4]))
	# name colours by reaction (target, focus, party): HudName_hostile, HudSmall_friendly...
	for base: String in ["HudName", "HudSmall"]:
		for r: String in ["hostile", "friendly", "neutral"]:
			var vn := "%s_%s" % [base, r]
			t.set_type_variation(vn, base)
			t.set_color("font_color", vn, col(tokens, r))
	# tooltip titles in each rarity's colour: HudTitle_r0 .. HudTitle_r5
	for i: int in rar.size():
		var rn := "HudTitle_r%d" % i
		t.set_type_variation(rn, "HudTitle")
		t.set_color("font_color", rn, rarity_color(tokens, i))
	# a chat panel: lighter than the other frames so the world shows through
	t.set_type_variation("HudChat", "PanelContainer")
	t.set_stylebox("panel", "HudChat", _flat(Color(col(tokens, "panel_inner"), 0.86), Color(col(tokens, "border_gold"), 0.45), 1, int(tokens.get("corner_radius", 4)), 6.0))
	t.set_color("default_color", "RichTextLabel", col(tokens, "text"))
	t.set_font_size("normal_font_size", "RichTextLabel", fs.call("body", 15))
	t.set_font_size("bold_font_size", "RichTextLabel", fs.call("body", 15))
	t.set_font("bold_font", "RichTextLabel", bold)
	t.set_color("font_shadow_color", "RichTextLabel", Color(0, 0, 0, 0.7))
	t.set_constant("shadow_offset_x", "RichTextLabel", 1)
	t.set_constant("shadow_offset_y", "RichTextLabel", 1)

	# bars
	for v: Array in [["HudHealth", hkey], ["HudHealthLow", "health_low"], ["HudMana", "mana"], ["HudEnergy", "energy"],
			["HudRage", "rage"], ["HudXP", "xp"], ["HudXPRested", "xp_rested"], ["HudCast", "cast"], ["HudCastFail", "cast_fail"]]:
		var nm: String = v[0]
		t.set_type_variation(nm, "ProgressBar")
		var sbs := _bar(tokens, str(v[1]))
		t.set_stylebox("background", nm, sbs[0])
		t.set_stylebox("fill", nm, sbs[1])

	# the XP bar is two bars on top of each other: the rested band draws the gold-edged track, the XP fill has none
	t.set_stylebox("background", "HudXP", StyleBoxEmpty.new())
	t.set_stylebox("background", "HudXPRested", _flat(col(tokens, "bar_back"), col(tokens, "border_gold"), 1, 2, 0.0))

	# buttons
	var bn := _ornate(tokens, "panel_inner", 4.0, false)
	var bh := _ornate(tokens, "panel_bg_light", 4.0, false)
	_set_rim(bh, Color(col(tokens, "border_gold_bright"), 1.0))
	var bp := _ornate(tokens, "panel_bg_light", 4.0, false)
	_set_rim(bp, Color(col(tokens, "ornament"), 1.0))
	bp.set("bg", col(tokens, "border_dark"))
	for nm: String in ["HudMicro", "HudTab"]:
		t.set_type_variation(nm, "Button")
		t.set_stylebox("normal", nm, bn)
		t.set_stylebox("hover", nm, bh)
		t.set_stylebox("pressed", nm, bp)
		t.set_stylebox("hover_pressed", nm, bp)
		t.set_stylebox("focus", nm, StyleBoxEmpty.new())
		t.set_color("font_color", nm, col(tokens, "title_gold"))
		t.set_color("font_hover_color", nm, col(tokens, "border_gold_bright"))
		t.set_color("font_pressed_color", nm, col(tokens, "text"))
		t.set_font("font", nm, bold)
		t.set_font_size("font_size", nm, fs.call("small", 12))
	var tab_off := _flat(Color(col(tokens, "panel_inner"), 0.6), Color(col(tokens, "border_gold"), 0.4), 1, maxi(int(int(tokens.get("corner_radius", 4)) / 2.0), 3), 3.0)
	tab_off.content_margin_left = 10
	tab_off.content_margin_right = 10
	t.set_stylebox("normal", "HudTab", tab_off)
	var tab_on := tab_off.duplicate() as StyleBoxFlat
	tab_on.bg_color = col(tokens, "border_dark")
	tab_on.border_color = col(tokens, "border_gold_bright")
	t.set_stylebox("pressed", "HudTab", tab_on)
	t.set_stylebox("hover_pressed", "HudTab", tab_on)
	t.set_type_variation("HudChatInput", "LineEdit")
	t.set_stylebox("normal", "HudChatInput", _flat(Color(col(tokens, "panel_inner"), 0.85), Color(col(tokens, "border_gold"), 0.6), 1, maxi(int(int(tokens.get("corner_radius", 4)) / 2.0), 3), 5.0))
	t.set_stylebox("focus", "HudChatInput", _flat(Color(col(tokens, "panel_inner"), 0.95), Color(col(tokens, "border_gold_bright"), 1.0), 1, maxi(int(int(tokens.get("corner_radius", 4)) / 2.0), 3), 5.0))
	t.set_color("font_color", "HudChatInput", col(tokens, "text"))
	t.set_font_size("font_size", "HudChatInput", fs.call("body", 15))
	# sliders and checkboxes used by the Edit Mode panel
	t.set_stylebox("slider", "HSlider", _flat(col(tokens, "bar_back"), col(tokens, "border_dark"), 1, 3, 3.0))
	t.set_stylebox("grabber_area", "HSlider", _flat(col(tokens, "border_gold"), Color(0, 0, 0, 0), 0, 3, 3.0))
	t.set_stylebox("grabber_area_highlight", "HSlider", _flat(col(tokens, "border_gold_bright"), Color(0, 0, 0, 0), 0, 3, 3.0))
	for st: String in ["normal", "hover", "pressed", "hover_pressed"]:
		t.set_stylebox(st, "CheckBox", StyleBoxEmpty.new())
	t.set_color("font_color", "CheckBox", col(tokens, "text"))
	t.set_color("font_hover_color", "CheckBox", col(tokens, "border_gold_bright"))
	for st: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		t.set_stylebox(st, "Button", bn if st == "normal" else (bp if st.contains("pressed") else bh))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", col(tokens, "title_gold"))
	t.set_color("font_hover_color", "Button", col(tokens, "border_gold_bright"))
	return t
