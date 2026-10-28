extends PanelContainer
## The quest tracker (hud-build, Oct 14, 2026): under the minimap, the tracked quests and their objectives
## ("4 / 8 Thornback Boars slain"); finished objectives turn dim. Reads UiState.quests only.

var _box: VBoxContainer


func _ready() -> void:
	theme_type_variation = "HudChat"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(270, 0)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 2)
	add_child(_box)
	UiState.quests_changed.connect(refresh)
	refresh()


func refresh() -> void:
	for c: Node in _box.get_children():
		_box.remove_child(c)
		c.queue_free()
	var head := Label.new()
	head.theme_type_variation = "HudTitle"
	head.text = "Quests"
	_box.add_child(head)
	if UiState.quests.is_empty():
		_box.add_child(_label("No tracked quests", "HudDim"))
		return
	for q: Variant in UiState.quests:
		var qd: Dictionary = q
		var t := _label(str(qd.get("title", "")), "HudName")
		_box.add_child(t)
		for o: Variant in qd.get("objectives", []):
			var od: Dictionary = o
			var cur := int(od.get("cur", 0))
			var mx := int(od.get("max", 1))
			var txt := ("   %d / %d  %s" % [cur, mx, str(od.get("text", ""))]) if mx > 1 else "   - %s" % str(od.get("text", ""))
			_box.add_child(_label(txt, "HudDim" if cur >= mx else "HudSmall"))


func _label(text: String, v: String) -> Label:
	var l := Label.new()
	l.text = text
	l.theme_type_variation = v
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 250
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l
