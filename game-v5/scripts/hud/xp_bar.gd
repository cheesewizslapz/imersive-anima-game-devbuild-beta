extends Control
## First-playable S4 (2026-10-29): the experience bar, ported from v4.3 hud/widgets/xp_bar.gd (full width at the
## bottom, a dark track with 20 segment ticks, the fill and the numbers in the middle) but fed directly by
## class_progress.gd signals instead of the v4.3 UiState autoload. The rested band is dropped (canon has no rested XP
## in the opening). Shows XP inside the current level, e.g. "Level 3 · 120 / 321 XP".

const Style := preload("res://scripts/hud/hud_style.gd")

var progress: Node = null     ## class_progress.gd
var _bar: ProgressBar
var _text: Label
var _ticks: Control
var shown_text: String = ""   ## what the label says (tests read it)


func _init() -> void:
	name = "XPBar"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(400, 16)


func _ready() -> void:
	_bar = Style.bar(Style.XP, 16.0)
	_bar.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_bar)
	_ticks = Control.new()
	_ticks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ticks.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ticks.draw.connect(_draw_ticks)
	add_child(_ticks)
	_text = Style.label(12)
	_text.set_anchors_preset(Control.PRESET_FULL_RECT)
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_text)
	refresh()


func bind(p_progress: Node) -> void:
	progress = p_progress
	if progress != null:
		progress.connect("class_xp_gained", func(_a: int, _r: String) -> void: refresh())
		progress.connect("class_level_up", func(_l: int) -> void: refresh())
	refresh()


## Returns {level, into, need, at_cap}: XP gained inside the current level and the size of that level.
func values() -> Dictionary:
	if progress == null:
		return {"level": 1, "into": 0, "need": 1, "at_cap": false}
	var lv := int(progress.call("level"))
	var total := int(progress.get("xp"))
	var at_cap := lv >= int(progress.call("cap"))
	var base := int(progress.call("xp_for_level", lv))
	var nxt := base if at_cap else int(progress.call("xp_for_level", lv + 1))
	return {"level": lv, "into": total - base, "need": maxi(nxt - base, 1), "at_cap": at_cap}


func refresh() -> void:
	if _bar == null:
		return
	var v := values()
	_bar.max_value = float(v.need)
	_bar.value = float(v.need) if bool(v.at_cap) else float(v.into)
	if bool(v.at_cap):
		shown_text = "Level %d   ·   level cap" % int(v.level)
	else:
		shown_text = "Level %d   ·   %s / %s XP   (%d%%)" % [int(v.level), Style.num(int(v.into)), Style.num(int(v.need)), roundi(float(v.into) / float(v.need) * 100.0)]
	_text.text = shown_text
	_ticks.queue_redraw()


func _draw_ticks() -> void:
	for i: int in range(1, 20):
		var xx := roundf(size.x * float(i) / 20.0)
		_ticks.draw_line(Vector2(xx, 2), Vector2(xx, size.y - 2), Color(Style.EDGE, 0.5), 1.0)
