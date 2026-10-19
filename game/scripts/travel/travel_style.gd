class_name TravelStyle
extends RefCounted
## The travel screens' look in one place (travel helper, Oct 11, 2026): colours, fonts, boxes.
## Clean anime game UI: navy glass panels with a slanted cut, teal (#3ff0d8) and violet (#b45cff) accents,
## bold slanted headings with an ink outline. Fonts are Godot's built-in font made bolder/slanted with a
## FontVariation (no font files, nothing downloaded). Screens are laid out at 1920x1080 and scaled to fit.

const TEAL := Color(0.247, 0.941, 0.847)
const VIOLET := Color(0.706, 0.361, 1.0)
const INK := Color(0.02, 0.03, 0.08)
const GLASS := Color(0.035, 0.05, 0.11, 0.88)
const PAPER := Color(0.97, 0.96, 0.92)
const MUTED := Color(0.64, 0.72, 0.82)
const REF_SIZE := Vector2(1920.0, 1080.0)

static var _fonts: Dictionary = {}


## The built-in font, `weight` 0..1.2 bolder, `slant` 0..0.3 italic, `spacing` extra pixels between letters.
static func font(weight: float = 0.0, slant: float = 0.0, spacing: int = 0) -> Font:
	var key := "%.2f/%.2f/%d" % [weight, slant, spacing]
	if _fonts.has(key):
		return _fonts[key]
	var fv := FontVariation.new()
	fv.base_font = ThemeDB.fallback_font
	fv.variation_embolden = weight
	if slant != 0.0:
		fv.variation_transform = Transform2D(Vector2(1.0, 0.0), Vector2(slant, 1.0), Vector2.ZERO)
	fv.spacing_glyph = spacing
	_fonts[key] = fv
	return fv


static func label(text: String, font_size: int, colour: Color, weight: float = 0.0, slant: float = 0.0, spacing: int = 0, outline: int = 0) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", font(weight, slant, spacing))
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", colour)
	if outline > 0:
		l.add_theme_constant_override("outline_size", outline)
		l.add_theme_color_override("font_outline_color", INK)
	l.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.55))
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 2)
	return l


## A flat box: corners are [top-left, top-right, bottom-right, bottom-left] radii; skew slants it like a card.
static func box(bg: Color, border: Color = Color(0, 0, 0, 0), border_width: int = 0, corners: Array[int] = [0, 0, 0, 0], skew_x: float = 0.0, margin: float = 0.0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_width)
	sb.corner_radius_top_left = corners[0]
	sb.corner_radius_top_right = corners[1]
	sb.corner_radius_bottom_right = corners[2]
	sb.corner_radius_bottom_left = corners[3]
	sb.corner_detail = 6
	sb.skew = Vector2(skew_x, 0.0)
	sb.set_content_margin_all(margin)
	sb.anti_aliasing = true
	return sb


## A horizontal teal-to-violet bar texture.
static func accent_gradient(alpha: float = 1.0) -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, Color(TEAL, alpha))
	g.set_color(1, Color(VIOLET, alpha * 0.85))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 256
	t.height = 4
	return t


## Scale that fits the 1920x1080 layout into the window (keeps its shape).
static func ui_scale(viewport_size: Vector2) -> float:
	return minf(viewport_size.x / REF_SIZE.x, viewport_size.y / REF_SIZE.y)


## Lays a 1920x1080 design Control into the window: scaled to fit and centred.
static func fit(design: Control, viewport_size: Vector2) -> void:
	var s := ui_scale(viewport_size)
	design.size = REF_SIZE
	design.scale = Vector2(s, s)
	design.position = (viewport_size - REF_SIZE * s) * 0.5
