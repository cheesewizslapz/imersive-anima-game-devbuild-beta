extends Control
## Where Layout B pins the tooltip (hud-build, Oct 14, 2026): an empty spot; in Edit Mode it shows a box so it can
## be moved like any other module. The tooltip grows up and to the left from this spot's bottom-right corner.

var _preview: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(300, 60)


func set_edit_preview(on: bool) -> void:
	_preview = on
	queue_redraw()


func _draw() -> void:
	if not _preview:
		return
	draw_style_box(get_theme_stylebox("panel", "HudTooltip"), Rect2(Vector2.ZERO, size))
	draw_string(get_theme_font("font", "HudDim"), Vector2(0, size.y * 0.5 + 5), "Tooltip appears here", HORIZONTAL_ALIGNMENT_CENTER, size.x,
		get_theme_constant("fs_small", "HudColors"), get_theme_color("text_dim", "HudColors"))
