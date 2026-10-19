extends Control
## The experience bar (hud-build, Oct 14, 2026): full screen width at the bottom, a dark track with 20 gold
## segment ticks, the XP fill, a lighter "rested" band ahead of it and the numbers in the middle.

var _bar: ProgressBar
var _rest: ProgressBar
var _text: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(400, 14)
	_rest = ProgressBar.new()
	_rest.theme_type_variation = "HudXPRested"
	_rest.show_percentage = false
	_rest.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_rest)
	_bar = ProgressBar.new()
	_bar.theme_type_variation = "HudXP"
	_bar.show_percentage = false
	_bar.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_bar)
	_text = Label.new()
	_text.theme_type_variation = "HudSmall"
	_text.set_anchors_preset(Control.PRESET_FULL_RECT)
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_text)
	UiState.xp_changed.connect(refresh)
	refresh()


func refresh() -> void:
	var x: Dictionary = UiState.xp
	var mx := maxf(float(x.get("max", 1.0)), 1.0)
	var cur := float(x.get("cur", 0.0))
	_bar.max_value = mx
	_bar.value = cur
	_rest.max_value = mx
	_rest.value = minf(cur + float(x.get("rested", 0.0)), mx)
	_text.text = "Level %d   ·   %s / %s XP   (%d%%)" % [int(x.get("level", 1)), _num(cur), _num(mx), roundi(cur / mx * 100.0)]
	queue_redraw()


static func _num(v: float) -> String:
	var s := str(int(v))
	var out := ""
	var n := 0
	for i: int in range(s.length() - 1, -1, -1):
		out = s[i] + out
		n += 1
		if n % 3 == 0 and i > 0:
			out = "," + out
	return out


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()
		_ticks.call_deferred()


var _tick_layer: Control


func _ticks() -> void:
	if _tick_layer == null:
		_tick_layer = Control.new()
		_tick_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tick_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
		_tick_layer.draw.connect(func() -> void:
			var gold := get_theme_color("border_gold", "HudColors")
			for i: int in range(1, 20):
				var xx := roundf(size.x * float(i) / 20.0)
				_tick_layer.draw_line(Vector2(xx, 2), Vector2(xx, size.y - 2), Color(gold, 0.55), 1.0))
		add_child(_tick_layer)
		move_child(_tick_layer, 2)
	_tick_layer.queue_redraw()
