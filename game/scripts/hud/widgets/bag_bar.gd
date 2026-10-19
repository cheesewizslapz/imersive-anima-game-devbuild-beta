extends PanelContainer
## The bag slots (hud-build, Layout A, Oct 14, 2026): the backpack plus four bag slots (from UiState.bags). Hover
## shows the bag's tooltip; a click asks UiActions to open the bags (the bag window is a later phase).

const U := preload("res://scripts/hud/widgets/hud_util.gd")

var _row: HBoxContainer


func _ready() -> void:
	theme_type_variation = "HudPanel"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row = HBoxContainer.new()
	_row.add_theme_constant_override("separation", 3)
	add_child(_row)
	UiState.bags_changed.connect(refresh)
	refresh()


func refresh() -> void:
	for c: Node in _row.get_children():
		_row.remove_child(c)
		c.queue_free()
	var px := float(get_theme_constant("slot_small_px", "HudColors"))
	var list: Array = ["backpack"] + UiState.bags
	for i: int in list.size():
		var id := str(list[i])
		var b := Button.new()
		b.theme_type_variation = "HudMicro"
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(px, px)
		b.expand_icon = true
		if id == "backpack":
			b.icon = UiContent.icon("item", "pouch")
			b.tooltip_text = "Backpack"
		elif id != "":
			b.icon = UiContent.icon("item", id)
			b.mouse_entered.connect(func() -> void: U.show_tip(b, "item", id))
			b.mouse_exited.connect(func() -> void: U.hide_tip(b))
		else:
			b.modulate.a = 0.5
			b.tooltip_text = "Empty bag slot"
		b.pressed.connect(func() -> void: UiActions.request_open("bags"))
		_row.add_child(b)
