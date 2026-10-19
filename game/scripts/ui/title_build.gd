extends Label
## A short decorative title assembly. Menus stay usable throughout.
## Reduce motion reveals the full title immediately and skips Echo's sweep.
const BUILD_SECONDS := 2.4
const RETURN_SECONDS := 0.8
var elapsed := 0.0
var reduced_motion := false
var scan_ratio := 0.0
var _intro_started_msec := 0

func _ready() -> void:
	_intro_started_msec = Time.get_ticks_msec()
	var face := load("res://assets/ui/fonts/KenneyFutureNarrow.ttf") as FontFile
	add_theme_font_override("font", face)
	add_theme_font_size_override("font_size", 68)
	add_theme_constant_override("outline_size", 1)
	add_theme_color_override("font_outline_color", Color(0.11, 0.07, 0.25, 0.8))
	visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	var settings := get_node_or_null("/root/SettingsRegistry")
	reduced_motion = settings != null and bool(settings.call("get_value", "reduce_motion"))
	visible_characters = -1 if reduced_motion else 0
	set_process(not reduced_motion)

func _process(_dt: float) -> void:
	elapsed = float(Time.get_ticks_msec() - _intro_started_msec) / 1000.0
	scan_ratio = clampf(elapsed / BUILD_SECONDS, 0.0, 1.0)
	visible_characters = int(ceil(scan_ratio * text.length()))
	queue_redraw()
	if elapsed >= BUILD_SECONDS + RETURN_SECONDS:
		visible_characters = -1
		set_process(false)

func text_bounds() -> Vector2:
	var width := get_theme_font("font").get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, get_theme_font_size("font_size")).x
	return Vector2((size.x - width) * 0.5, (size.x + width) * 0.5)

func _draw() -> void:
	if reduced_motion or elapsed >= BUILD_SECONDS:
		return
	var bounds := text_bounds()
	var x := lerpf(bounds.x, bounds.y, scan_ratio)
	draw_line(Vector2(x, 4), Vector2(x, size.y - 5), Color(0.4, 0.86, 1.0, 0.85), 2.0, true)
	draw_line(Vector2(bounds.x, size.y - 4), Vector2(x, size.y - 4), Color(0.45, 0.5, 1.0, 0.5), 1.0, true)
