extends HBoxContainer
## A row of buffs or debuffs (hud-build, Oct 14, 2026) for one unit: each aura's icon with its time left under it
## (none for auras without an end). Debuffs get a red rim. Hover shows the aura's tooltip. Updates when auras change
## and once a second for the timers (from the HUD clock).

const U := preload("res://scripts/hud/widgets/hud_util.gd")

var unit_id: String = "player"
var kind: String = "buff"
var _last: float = 0.0
var _preview: bool = false


func setup(opts: Dictionary) -> void:
	unit_id = str(opts.get("unit", "player"))
	kind = str(opts.get("kind", "buff"))


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	alignment = BoxContainer.ALIGNMENT_END
	add_theme_constant_override("separation", 4)
	custom_minimum_size = Vector2(36, 54)
	UiState.auras_changed.connect(_on_auras)
	HudService.tick.connect(_on_tick)
	refresh()


func _on_auras(u: String) -> void:
	if u == unit_id:
		refresh()


func _on_tick(t: float) -> void:
	if t - _last >= 0.5:
		_last = t
		_update_times()


func set_edit_preview(on: bool) -> void:
	_preview = on
	queue_redraw()


func refresh() -> void:
	for c: Node in get_children():
		remove_child(c)
		c.queue_free()
	for a: Variant in UiState.auras_of(unit_id, kind):
		var ad: Dictionary = a
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", 0)
		cell.mouse_filter = Control.MOUSE_FILTER_STOP
		cell.set_meta(&"aura", ad)
		var icon := TextureRect.new()
		icon.texture = UiContent.icon("aura", str(ad["aura_id"]))
		icon.custom_minimum_size = Vector2(36, 36)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var rim := Control.new()
		rim.set_anchors_preset(Control.PRESET_FULL_RECT)
		rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rim.draw.connect(func() -> void:
			rim.draw_rect(Rect2(Vector2.ZERO, rim.size), get_theme_color("hostile" if kind == "debuff" else "border_gold", "HudColors"), false, 2.0))
		icon.add_child(rim)
		cell.add_child(icon)
		var t := Label.new()
		t.theme_type_variation = "HudSmall"
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t.custom_minimum_size = Vector2(36, 16)
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(t)
		var aid := str(ad["aura_id"])
		cell.mouse_entered.connect(func() -> void: U.show_tip(cell, "aura", aid))
		cell.mouse_exited.connect(func() -> void: U.hide_tip(cell))
		add_child(cell)
	_update_times()


func _update_times() -> void:
	var now := UiState.now()
	for c: Node in get_children():
		var ad: Dictionary = c.get_meta(&"aura", {})
		var dur := float(ad.get("duration", 0.0))
		var lbl := c.get_child(1) as Label
		if lbl:
			lbl.text = U.short_time(maxf(float(ad.get("start", 0.0)) + dur - now, 0.0)) if dur > 0.0 else ""


func _draw() -> void:
	if _preview and get_child_count() == 0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(get_theme_color("edit_outline", "HudColors"), 0.2), true)
		draw_string(get_theme_font("font", "HudDim"), Vector2(4, 30), kind.capitalize() + "s", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, get_theme_color("text_dim", "HudColors"))
