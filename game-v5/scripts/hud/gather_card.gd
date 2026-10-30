extends PanelContainer
## Gather card (2026-10-29, Tyler approved mockup docs/specs/rebuild/hud/gather-card/gather-card-v1.png; DECISION-LOG 32
## option A as amended: click only, NO E). Click a tree or ore (interaction.gd "chop"/"mine" Interactable) -> this card:
## name, kind and band, what it gives, skill and tool checks, yield / time / XP, then [Chop] [Examine] [Open Tools] [x].
## Chop starts ONE gather (3 swings, +1 item and a third of the XP each, starter_resources.gd); moving, combat or a
## dialogue stops it (ch60). Out of reach -> "Walk closer" (no auto-walk). Depleted -> stump and regrow timer.
## HUD round-4 look: near-black panel, warm edge (#8a6738), gold for numbers, green/red for checks.

const EDGE := Color(0.541, 0.404, 0.220)
const GOLD := "#ffd100"
const OK := "#1eff00"
const BAD := "#ff2020"
const MUTE := "#a59a8a"
const REACH_M := 2.8

var sr: Node = null           ## starter_resources.gd
var node: Dictionary = {}     ## the work target (never the enemy target)
var examine := false
var title: Label
var body: RichTextLabel
var bar: ProgressBar
var chop_btn: Button
var tools_btn: Button
var exam_btn: Button
var pop: Label
var pop_left := 0.0


func _init(p_sr: Node) -> void:
	sr = p_sr
	name = "GatherCard"
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	anchor_left = 1.0
	anchor_right = 1.0
	offset_left = -460
	offset_right = -24
	offset_top = 300
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.05, 0.035, 0.96)
	sb.border_color = EDGE
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(5)
	sb.content_margin_left = 15
	sb.content_margin_right = 15
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	add_theme_stylebox_override("panel", sb)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	add_child(col)
	title = Label.new()
	title.add_theme_font_size_override("font_size", 24)
	col.add_child(title)
	body = RichTextLabel.new()
	body.bbcode_enabled = true
	body.fit_content = true
	body.scroll_active = false
	body.custom_minimum_size = Vector2(400, 0)
	body.add_theme_font_size_override("normal_font_size", 16)
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(body)
	bar = ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 12)
	bar.max_value = 1.0
	col.add_child(bar)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	col.add_child(row)
	chop_btn = _button(row, "Chop", _on_chop)
	exam_btn = _button(row, "Examine", func() -> void: examine = not examine)
	tools_btn = _button(row, "Open Tools", func() -> void:
		if sr.has_method("_toggle_tools"):
			sr.call("_toggle_tools"))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	_button(row, "x", close)
	pop = Label.new()
	pop.add_theme_font_size_override("font_size", 22)
	pop.add_theme_constant_override("outline_size", 6)
	pop.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	pop.add_theme_color_override("font_color", Color(1.0, 0.86, 0.45))
	pop.visible = false


func _button(row: HBoxContainer, text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	row.add_child(b)
	return b


func _ready() -> void:
	get_parent().add_child.call_deferred(pop)


func open(p_node: Dictionary) -> void:
	node = p_node
	examine = false
	visible = true
	_refresh()


func close() -> void:
	if not node.is_empty() and str(sr.get("chop_id")) == str(node.id):
		sr.call("stop_chop")
	node = {}
	visible = false


## +1 popup over the player (called by starter_resources on each swing).
func show_gain(text: String) -> void:
	pop.text = text
	pop.visible = true
	pop_left = 1.6
	var vp := get_viewport().get_visible_rect().size
	pop.position = Vector2(vp.x * 0.5 - 170, vp.y * 0.36)


func _on_chop() -> void:
	if not node.is_empty():
		sr.call("start_chop", node)


func _player_dist() -> float:
	var p: Node3D = sr.host.get("player")
	return p.global_position.distance_to((node.root as Node3D).global_position) if p != null else 999.0


func _process(delta: float) -> void:
	if pop_left > 0.0:
		pop_left -= delta
		pop.modulate.a = clampf(pop_left / 0.5, 0.0, 1.0)
		pop.position.y -= delta * 18.0
		if pop_left <= 0.0:
			pop.visible = false
	if not visible or node.is_empty():
		return
	if _player_dist() > 25.0:   # walked well away: the card goes
		close()
		return
	_refresh()


func _refresh() -> void:
	var c: Dictionary = node.contract
	var nm := str(sr.catalog.names[node.item].name)
	var is_tree := str(node.item) == "M_WOODCUTTING_01"
	var skill := "Woodcutting" if str(c.gathering_skill) == "SK08" else "Mining"
	var lvl := int(sr.levels.get(c.gathering_skill, 1))
	var tool: Dictionary = sr.call("_tool_for", node)
	var depleted := bool(sr.depleted.has(node.id))
	var chopping := str(sr.get("chop_id")) == str(node.id)
	title.text = nm
	var kind := ("TREE" if is_tree else "ORE") + " · BAND %d" % int(c.material_tier)
	var t := "[color=%s]%s[/color]\n" % [MUTE, kind]
	var paid := int((sr.get("swings_paid") as Dictionary).get(node.id, 0))
	var total := int(c.yield_count)
	bar.visible = false
	chop_btn.text = "Chop" if is_tree else "Mine"
	tools_btn.visible = false
	exam_btn.text = "Back" if examine else "Examine"
	if examine:
		t += "[i]%s[/i]" % str(sr.catalog.names[node.item].description)
		body.text = t
		chop_btn.visible = false
		return
	chop_btn.visible = true
	if depleted:
		var left := maxf(float(c.renewal_seconds) - (Time.get_unix_time_from_system() - float(sr.depleted[node.id])), 0.0)
		t += "Cut back. The young growth returns in [color=%s]%d:%02d[/color]." % [GOLD, int(left) / 60, int(left) % 60] if is_tree \
			else "Worked out. The seam is exposed again in [color=%s]%d:%02d[/color]." % [GOLD, int(left) / 60, int(left) % 60]
		body.text = t
		chop_btn.visible = false
		return
	t += "%s · gives %s\n" % ["Young growth" if is_tree else "Exposed seam", nm + (" Wood" if is_tree else "")]
	var lvl_ok := lvl >= int(c.minimum_skill_level)
	t += "%s %d    [color=%s]%s your level %d[/color]\n" % [skill, int(c.minimum_skill_level), OK if lvl_ok else BAD, "✓" if lvl_ok else "✗", lvl]
	var fam := "Axe" if is_tree else "Pick"
	var tool_ok := not tool.is_empty() and int(tool.band) >= int(c.tool_rule.minimum_band)
	t += "%s    [color=%s]%s[/color]\n" % [fam, OK if tool_ok else BAD, ("✓ " + str(tool.definition.name)) if tool_ok else "✗ none equipped"]
	t += "[color=%s]Yield %d · about %d s · %d XP[/color]   [color=%s]%d swings[/color]" % [GOLD, total, int(c.seconds), int(c.xp) * total, MUTE, total]
	if paid > 0:
		t += "\n[color=%s]%d of %d already cut from this one[/color]" % [MUTE, paid, total]
	tools_btn.visible = not tool_ok
	var dist := _player_dist()
	if chopping:
		bar.visible = true
		var dur := float(sr.call("gather_duration", node))
		bar.value = (paid + float(sr.get("progress")) / maxf(dur / total, 0.01)) / float(total) if dur > 0.0 else 0.0
		t += "\n[color=%s]Swing %d of %d…  (moving stops it)[/color]" % [MUTE, mini(paid + 1, total), total]
		chop_btn.text = "Stop"
		chop_btn.disabled = false
		if not chop_btn.pressed.is_connected(_on_stop):
			chop_btn.pressed.disconnect(_on_chop)
			chop_btn.pressed.connect(_on_stop)
	else:
		if chop_btn.pressed.is_connected(_on_stop):
			chop_btn.pressed.disconnect(_on_stop)
			chop_btn.pressed.connect(_on_chop)
		chop_btn.disabled = not (lvl_ok and tool_ok) or dist > REACH_M
		if dist > REACH_M and lvl_ok and tool_ok:
			chop_btn.text = "Walk closer (%d m)" % int(ceil(dist - REACH_M + 0.5))
	body.text = t


func _on_stop() -> void:
	sr.call("stop_chop")
