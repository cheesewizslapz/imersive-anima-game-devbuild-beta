extends RefCounted
## The start screen's void glass look (build lead, Oct 14, 2026; Tyler: "everything made the same" as the HUD).
## Takes the start screen's own Theme (character_screen_style.gd theme()) and swaps its frames, buttons and text
## colours for the HUD's void glass ones (HudService.theme + data/hud/theme_tokens.json). The page code is unchanged.
## Turn it off with VOID_LOOK := false in scripts/ui/start_screen.gd (the old parchment and gold look comes back).

const HudTheme := preload("res://themes/hud_theme.gd")
const GLASS := preload("res://shaders/ui/void_glass_ui.gdshader")


static func _root_type(t: Theme, ty: String) -> String:
	var b: String = ty
	for _i: int in 6:
		var nb: String = str(t.get_type_variation_base(b))
		if nb == "":
			return b
		b = nb
	return b


static func void_theme(t: Theme, hud: Theme) -> Theme:
	if hud == null or t == null:
		return t
	var tok: Dictionary = HudTheme.load_tokens()
	var win: StyleBox = hud.get_stylebox("panel", "HudWindow")
	if win == null:
		return t
	var b_n: StyleBox = hud.get_stylebox("normal", "HudMicro")
	var b_h: StyleBox = hud.get_stylebox("hover", "HudMicro")
	var b_p: StyleBox = hud.get_stylebox("pressed", "HudMicro")
	var text: Color = HudTheme.col(tok, "text", Color(0.85, 0.87, 0.94))
	var dim: Color = HudTheme.col(tok, "text_dim", Color(0.55, 0.56, 0.67))
	var title: Color = HudTheme.col(tok, "title_gold", Color(0.72, 0.77, 0.96))
	var bright: Color = HudTheme.col(tok, "proc_glow", Color(0.62, 0.88, 1.0))
	var danger: Color = HudTheme.col(tok, "hostile", Color(0.82, 0.35, 0.3))
	var ink := Color(0.02, 0.01, 0.06, 0.9)
	var types: Array[String] = []
	for ty: String in t.get_type_list():
		types.append(ty)
	for extra: String in ["Button", "Label", "LineEdit"]:
		if not types.has(extra):
			types.append(extra)
	for ty: String in types:
		var root: String = _root_type(t, ty)
		if root == "Button" or root == "OptionButton" or root == "CheckBox":   # Oct 15: the menus' dropdowns and ticks too
			t.set_stylebox("normal", ty, b_n)
			t.set_stylebox("hover", ty, b_h)
			t.set_stylebox("pressed", ty, b_p)
			t.set_stylebox("hover_pressed", ty, b_p)
			t.set_stylebox("focus", ty, b_h)
			t.set_stylebox("disabled", ty, b_n)
			t.set_color("font_color", ty, title)
			t.set_color("font_hover_color", ty, bright)
			t.set_color("font_focus_color", ty, bright)
			t.set_color("font_pressed_color", ty, text)
			t.set_color("font_hover_pressed_color", ty, text)
			t.set_color("font_disabled_color", ty, dim)
			t.set_color("font_outline_color", ty, ink)
		elif root == "Label":
			var c: Color = text
			if ty.contains("Title") or ty.contains("Heading") or ty.contains("Name"):
				c = title
			elif ty.contains("Dim") or ty.contains("Hint"):
				c = dim
			elif ty.contains("Danger"):
				c = danger
			t.set_color("font_color", ty, c)
			t.set_color("font_outline_color", ty, ink)
			t.set_color("font_shadow_color", ty, Color(0, 0, 0, 0.6))
		elif root == "PanelContainer":
			if t.has_stylebox("panel", ty) and not (t.get_stylebox("panel", ty) is StyleBoxEmpty):
				t.set_stylebox("panel", ty, win)
		elif root == "LineEdit":
			if hud.has_stylebox("normal", "HudChatInput"):
				t.set_stylebox("normal", ty, hud.get_stylebox("normal", "HudChatInput"))
				t.set_stylebox("focus", ty, hud.get_stylebox("focus", "HudChatInput"))
			t.set_color("font_color", ty, text)
			t.set_color("caret_color", ty, bright)
	return t


## The full-screen void behind everything: the HUD's glass shader on a near-black rect, plus a soft violet glow.
static func backdrop(parent: Control) -> void:
	var bg := ColorRect.new()
	bg.name = "Void"
	bg.color = Color(0.025, 0.02, 0.05)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = GLASS
	m.set_shader_parameter("lattice_amount", 0.18)
	m.set_shader_parameter("nebula_amount", 1.0)
	bg.material = m
	parent.add_child(bg)
	var glow := TextureRect.new()
	glow.name = "VoidGlow"
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(0.45, 0.32, 1.0, 0.28), Color(0.25, 0.6, 0.9, 0.08), Color(0.2, 0.3, 0.8, 0.0)])
	g.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 256
	gt.height = 256
	glow.texture = gt
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.stretch_mode = TextureRect.STRETCH_SCALE
	glow.set_anchors_preset(Control.PRESET_CENTER_TOP)
	glow.offset_left = -640
	glow.offset_right = 640
	glow.offset_top = -330
	glow.offset_bottom = 550
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(glow)


## The big card buttons (Continue, saves): [normal, hot, disabled] in void glass.
static func card_boxes(hud: Theme) -> Array[StyleBox]:
	var out: Array[StyleBox] = []
	if hud == null:
		return out
	var tok: Dictionary = HudTheme.load_tokens()
	var win: StyleBox = hud.get_stylebox("panel", "HudWindow")
	var normal: StyleBox = win.duplicate() as StyleBox
	var hot: StyleBox = win.duplicate() as StyleBox
	HudTheme._set_rim(hot, HudTheme.col(tok, "proc_glow", Color(0.62, 0.88, 1.0)))
	var off: StyleBox = win.duplicate() as StyleBox
	out.append(normal)
	out.append(hot)
	out.append(off)
	return out
