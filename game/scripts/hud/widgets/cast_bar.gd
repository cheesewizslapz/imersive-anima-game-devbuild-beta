extends PanelContainer
## The cast bar (hud-build, Oct 14, 2026): shows while a unit is casting: the spell's name, a filling bar and the
## seconds left. Flashes the HudCastFail colour for half a second when a cast is stopped. Updates on the HUD clock.

var unit_id: String = "player"
var _bar: ProgressBar
var _name: Label
var _time: Label
var _icon: TextureRect
var _preview: bool = false
var _fail_until: float = -1.0


func setup(opts: Dictionary) -> void:
	unit_id = str(opts.get("unit", "player"))


func _ready() -> void:
	theme_type_variation = "HudPanel"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	add_child(row)
	_icon = TextureRect.new()
	_icon.custom_minimum_size = Vector2(26, 26)
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(_icon)
	_bar = ProgressBar.new()
	_bar.theme_type_variation = "HudCast"
	_bar.show_percentage = false
	_bar.custom_minimum_size = Vector2(300, 22)
	_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_bar)
	_name = Label.new()
	_name.theme_type_variation = "HudSmall"
	_name.set_anchors_preset(Control.PRESET_FULL_RECT)
	_name.offset_left = 8
	_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_bar.add_child(_name)
	_time = Label.new()
	_time.theme_type_variation = "HudNumber"
	_time.set_anchors_preset(Control.PRESET_FULL_RECT)
	_time.offset_right = -8
	_time.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_time.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_bar.add_child(_time)
	UiState.cast_started.connect(_on_start)
	UiState.cast_ended.connect(_on_end)
	HudService.tick.connect(_on_tick)
	refresh()


func _on_start(u: String, _spell: String, _start: float, _dur: float) -> void:
	if u == unit_id:
		refresh()


func _on_tick(_t: float) -> void:
	refresh()


func _on_end(u: String, ok: bool) -> void:
	if u != unit_id:
		return
	if not ok:
		_fail_until = UiState.now() + 0.6
	refresh()


func set_edit_preview(on: bool) -> void:
	_preview = on
	refresh()


func refresh() -> void:
	if _bar == null:
		return
	var c: Dictionary = UiState.cast_of(unit_id)
	if c.is_empty():
		if UiState.now() < _fail_until:
			visible = true
			_bar.theme_type_variation = "HudCastFail"
			_bar.value = _bar.max_value
			_time.text = ""
			_name.text = "Interrupted"
			return
		visible = _preview
		_bar.theme_type_variation = "HudCast"
		_name.text = "Cast bar"
		_time.text = ""
		_bar.value = 60.0
		_bar.max_value = 100.0
		return
	visible = true
	_bar.theme_type_variation = "HudCast"
	var sid := str(c["spell_id"])
	var dur := maxf(float(c["duration"]), 0.01)
	var done := clampf(UiState.now() - float(c["start"]), 0.0, dur)
	_bar.max_value = dur
	_bar.value = done
	_name.text = str(UiContent.get_def("spell", sid).get("name", sid))
	_time.text = "%.1f" % (dur - done)
	_icon.texture = UiContent.icon("spell", sid)
