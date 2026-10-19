extends Control
## Enemy nameplates (hud-build, Layout A, Oct 14, 2026): a small name and health bar floating over a unit, for the
## target and the focus. A fixed pool of plates; one loop moves them to UiState.screen_pos (the game bridge writes
## the target's screen spot each frame; the demo writes a fixed spot). Hidden for units with no screen spot.

const UNITS: Array[String] = ["target", "focus"]

var _plates: Dictionary = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for u: String in UNITS:
		var p := VBoxContainer.new()
		p.add_theme_constant_override("separation", 1)
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.visible = false
		var n := Label.new()
		n.theme_type_variation = "HudSmall_hostile"
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		n.custom_minimum_size = Vector2(150, 0)
		p.add_child(n)
		var bar := ProgressBar.new()
		bar.theme_type_variation = "HudHealth"
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(150, 9)
		p.add_child(bar)
		add_child(p)
		_plates[u] = p
	UiState.unit_changed.connect(_on_unit)
	for u: String in UNITS:
		_on_unit(u)


func _on_unit(uid: String) -> void:
	if not _plates.has(uid):
		return
	var p: VBoxContainer = _plates[uid]
	var un: Dictionary = UiState.unit(uid)
	if un.is_empty():
		p.visible = false
		return
	var n := p.get_child(0) as Label
	n.text = "%s  %d" % [str(un.get("name", "")), int(un.get("level", 1))]
	n.theme_type_variation = "HudSmall_%s" % str(un.get("reaction", "hostile"))
	var bar := p.get_child(1) as ProgressBar
	bar.max_value = maxf(float(un.get("hp_max", 1.0)), 1.0)
	bar.value = float(un.get("hp", 0.0))
	bar.theme_type_variation = "HudHealthLow" if bar.value < bar.max_value * 0.35 else "HudHealth"


func _process(_delta: float) -> void:
	if not is_visible_in_tree():
		return
	for uid: String in _plates.keys():
		var p: VBoxContainer = _plates[uid]
		var sp: Variant = UiState.screen_pos.get(uid, null)
		var ok := sp is Vector2 and UiState.has_unit(uid)
		p.visible = ok
		if ok:
			p.position = ((sp as Vector2) - Vector2(p.size.x * 0.5, p.size.y + 6.0)).round()


func plate_visible(uid: String) -> bool:
	return _plates.has(uid) and (_plates[uid] as Control).visible
