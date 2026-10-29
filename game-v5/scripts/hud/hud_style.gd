extends RefCounted
## First-playable S4 (2026-10-29): one local look for the rough HUD widgets. Dark iron panels with a thin worn-brass
## edge, square-ish corners, plain bold numbers. No theme resource and no autoload (the v4.3 HudColors theme and
## UiState are not ported). STAND-IN look: the real HUD art pass replaces these colours.

const PANEL := Color(0.05, 0.055, 0.06, 0.82)
const EDGE := Color(0.55, 0.45, 0.28, 0.9)
const TEXT := Color(0.92, 0.9, 0.85)
const DIM := Color(0.5, 0.5, 0.5)
const HP := Color(0.62, 0.12, 0.1)
const RESOLVE := Color(0.78, 0.55, 0.16)
const XP := Color(0.62, 0.5, 0.2)
const TRACK := Color(0.1, 0.1, 0.1, 0.9)
const DISABLED := Color(0.18, 0.18, 0.19, 0.85)
const READY := Color(0.2, 0.24, 0.27, 0.95)


static func panel(bg: Color = PANEL, edge: Color = EDGE, margin: int = 8) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = edge
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(2)
	sb.set_content_margin_all(margin)
	return sb


static func label(size: int = 15, colour: Color = TEXT) -> Label:
	var l := Label.new()
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", colour)
	l.add_theme_constant_override("outline_size", 4)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	return l


static func bar(fill: Color, height: float = 14.0) -> ProgressBar:
	var b := ProgressBar.new()
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.show_percentage = false
	b.custom_minimum_size = Vector2(0, height)
	var bg := StyleBoxFlat.new()
	bg.bg_color = TRACK
	bg.border_color = Color(0, 0, 0, 0.9)
	bg.set_border_width_all(1)
	var fg := StyleBoxFlat.new()
	fg.bg_color = fill
	b.add_theme_stylebox_override("background", bg)
	b.add_theme_stylebox_override("fill", fg)
	return b


## 12345 -> "12,345"
static func num(v: int) -> String:
	var s := str(absi(v))
	var out := ""
	var n := 0
	for i: int in range(s.length() - 1, -1, -1):
		out = s[i] + out
		n += 1
		if n % 3 == 0 and i > 0:
			out = "," + out
	return ("-" if v < 0 else "") + out


## Copper -> "1g 20s 5c" (100 c = 1 s, 100 s = 1 g, 44:109).
static func coins(copper: int) -> String:
	@warning_ignore("integer_division")
	var g := copper / 10000
	@warning_ignore("integer_division")
	var s := (copper / 100) % 100
	var c := copper % 100
	var parts: Array[String] = []
	if g > 0:
		parts.append("%dg" % g)
	if s > 0 or g > 0:
		parts.append("%ds" % s)
	parts.append("%dc" % c)
	return " ".join(parts)
