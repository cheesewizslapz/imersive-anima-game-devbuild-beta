extends PanelContainer
## The quest tracker (hud-build, Oct 14, 2026): under the minimap, the tracked quests and their objectives
## ("4 / 8 Thornback Boars slain"); finished objectives turn dim. Reads UiState.quests only.

var _box: VBoxContainer


const QuestText := preload("res://scripts/campaign/quest_text.gd")

var _where: Dictionary = {}      ## quest id -> "120 m north-east" (nearest pin of that quest)
var _where_t: float = 0.0


func _ready() -> void:
	theme_type_variation = "HudChat"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(290, 0)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 2)
	add_child(_box)
	UiState.quests_changed.connect(refresh)
	UiState.minimap_changed.connect(_on_minimap)
	refresh()


## 2026-10-23: each objective says what to do, where it is (distance and direction to the nearest marker of that quest,
## the same gold marker as on the minimap) and a short description, so the player always knows the next step.
func _on_minimap() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - _where_t < 1.0:
		return
	_where_t = now
	var m: Dictionary = UiState.minimap
	var pl: Array = m.get("player", [])
	var pins: Variant = m.get("pins", [])
	if pl.size() != 2 or not (pins is Array):
		return
	var from := Vector3(float(pl[0]), 0.0, float(pl[1]))
	var best: Dictionary = {}
	var best_d: Dictionary = {}
	for v: Variant in pins:
		var p: Dictionary = v
		var q := str(p.get("quest", ""))
		if q == "" or (str(p.get("kind", "")) == "offer" and not _tracked(q)):
			continue
		var to := Vector3(float(p.get("x", 0.0)), 0.0, float(p.get("z", 0.0)))
		var d := from.distance_to(to)
		if not best_d.has(q) or d < float(best_d[q]):
			best_d[q] = d
			best[q] = QuestText.where_text(from, to)
	if best != _where:
		_where = best
		refresh()


func _tracked(q: String) -> bool:
	for v: Variant in UiState.quests:
		if str((v as Dictionary).get("id", "")) == q:
			return true
	return false


func refresh() -> void:
	for c: Node in _box.get_children():
		_box.remove_child(c)
		c.queue_free()
	var head := Label.new()
	head.theme_type_variation = "HudTitle"
	head.text = "Quests"
	_box.add_child(head)
	if UiState.quests.is_empty():
		_box.add_child(_label("No tracked quests. Look for a gold ! over people: they have work for you.", "HudDim"))
		return
	for q: Variant in UiState.quests:
		var qd: Dictionary = q
		var main := str(qd.get("kind", "")) == "main"
		_box.add_child(_label(("★ " if main else "") + str(qd.get("title", "")), "HudName"))
		for o: Variant in qd.get("objectives", []):
			var od: Dictionary = o
			var cur := int(od.get("cur", 0))
			var mx := int(od.get("max", 1))
			var act := str(od.get("action", ""))
			var line := act if act != "" else str(od.get("text", ""))
			var txt := ("  %d / %d  %s" % [cur, mx, line]) if mx > 1 else "  ▸ %s" % line
			_box.add_child(_label(txt, "HudDim" if cur >= mx else "HudSmall"))
			var w := str(_where.get(str(qd.get("id", "")), ""))
			if w != "":
				_box.add_child(_label("     ◆ %s (gold marker on the map)" % w, "HudDim"))
			var tip := str(od.get("tip", ""))
			if tip != "":
				_box.add_child(_label("     " + tip, "HudDim"))


func _label(text: String, v: String) -> Label:
	var l := Label.new()
	l.text = text
	l.theme_type_variation = v
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 270
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l
