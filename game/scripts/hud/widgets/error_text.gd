extends Label
## The error line (hud-build, Oct 14, 2026): "Not ready yet", "Not enough mana", "No target"... in red at the top
## centre, fading after two seconds. The same message twice in a row only restarts the fade.

var _tween: Tween
var _preview: bool = false


func _ready() -> void:
	theme_type_variation = "HudError"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	custom_minimum_size = Vector2(600, 30)
	modulate.a = 0.0
	UiState.error_text.connect(show_text)


func show_text(t: String) -> void:
	text = t
	modulate.a = 1.0
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_interval(1.6)
	_tween.tween_property(self, "modulate:a", 0.0, 0.6)


func set_edit_preview(on: bool) -> void:
	_preview = on
	if on:
		text = "Error messages"
		modulate.a = 1.0
	else:
		modulate.a = 0.0
