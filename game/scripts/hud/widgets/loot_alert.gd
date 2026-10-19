extends PanelContainer
## The loot alert (hud-build, Layout A, Oct 14, 2026): "You receive: <item>" with its icon, the name in its rarity
## colour; slides in on UiState.loot_event and fades after four seconds.

var _icon: TextureRect
var _name: Label
var _tween: Tween
var _preview: bool = false


func _ready() -> void:
	theme_type_variation = "HudPanel"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	add_child(row)
	_icon = TextureRect.new()
	_icon.custom_minimum_size = Vector2(40, 40)
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	row.add_child(_icon)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	row.add_child(col)
	var head := Label.new()
	head.theme_type_variation = "HudDim"
	head.text = "You receive"
	col.add_child(head)
	_name = Label.new()
	_name.theme_type_variation = "HudTitle"
	_name.custom_minimum_size.x = 200
	col.add_child(_name)
	modulate.a = 0.0
	UiState.loot_event.connect(show_loot)


func show_loot(ev: Dictionary) -> void:
	var id := str(ev.get("item", ""))
	var def: Dictionary = UiContent.get_def("item", id)
	if def.is_empty():
		return
	var n := int(ev.get("count", 1))
	_name.text = str(def.get("name", id)) + (" x%d" % n if n > 1 else "")
	_name.theme_type_variation = "HudTitle_r%d" % clampi(int(def.get("rarity", 1)), 0, 5)
	_icon.texture = UiContent.icon("item", id)
	if _tween:
		_tween.kill()
	modulate.a = 1.0
	_tween = create_tween()
	_tween.tween_interval(4.0)
	_tween.tween_property(self, "modulate:a", 0.0, 0.8)


func set_edit_preview(on: bool) -> void:
	_preview = on
	if on:
		_name.text = "Loot alert"
		modulate.a = 1.0
	else:
		modulate.a = 0.0
