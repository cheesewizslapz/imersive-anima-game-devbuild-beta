extends PanelContainer
## One unit frame (hud-build, Oct 14, 2026), used for the player, the target, the focus and party members: a round
## portrait, the name and level, a health bar and a power bar (mana / energy / rage), each with its numbers.
## It binds to a unit id ("player", "target"...), never to a 3D object: it only listens to UiState.
## Options: unit, mirrored (portrait on the right, for the target), compact (smaller, for focus and party).
## Low health (under 35 %) swaps the bar to the theme's HudHealthLow. Left-click asks UiActions to target it.

const Portrait := preload("res://scripts/hud/widgets/portrait.gd")

var unit_id: String = "player"
var mirrored: bool = false
var compact: bool = false
var _portrait: Control
var _name: Label
var _hp: ProgressBar
var _hp_text: Label
var _pw: ProgressBar
var _pw_text: Label
var _preview: bool = false


func setup(opts: Dictionary) -> void:
	unit_id = str(opts.get("unit", "player"))
	mirrored = bool(opts.get("mirrored", false))
	compact = bool(opts.get("compact", false))


func _ready() -> void:
	theme_type_variation = "HudPanel"
	mouse_filter = Control.MOUSE_FILTER_STOP
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(row)
	_portrait = Portrait.new()
	_portrait.set("px", 44.0 if compact else 66.0)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 3)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	var w := 150.0 if compact else 210.0
	_name = Label.new()
	_name.theme_type_variation = "HudSmall" if compact else "HudName"
	_name.clip_text = true
	_name.custom_minimum_size.x = w
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if mirrored else HORIZONTAL_ALIGNMENT_LEFT
	_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(_name)
	var bh := float(get_theme_constant("bar_height", "HudColors"))
	var a := _bar("HudHealth", Vector2(w, bh + (0.0 if compact else 4.0)))
	_hp = a[0]
	_hp_text = a[1]
	col.add_child(_hp)
	var b := _bar("HudMana", Vector2(w, maxf(bh - 4.0, 8.0)))
	_pw = b[0]
	_pw_text = b[1]
	col.add_child(_pw)
	if mirrored:
		row.add_child(col)
		row.add_child(_portrait)
	else:
		row.add_child(_portrait)
		row.add_child(col)
	UiState.unit_changed.connect(_on_unit)
	HudService.theme_changed.connect(refresh)
	refresh()


func _bar(variation: String, sz: Vector2) -> Array:
	var p := ProgressBar.new()
	p.theme_type_variation = variation
	p.show_percentage = false
	p.custom_minimum_size = sz
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := Label.new()
	l.theme_type_variation = "HudNumber"
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(l)
	return [p, l]


func _on_unit(id: String) -> void:
	if id == unit_id:
		refresh()


func set_edit_preview(on: bool) -> void:
	_preview = on
	refresh()


func refresh() -> void:
	if _hp == null:
		return
	var u: Dictionary = UiState.unit(unit_id)
	if u.is_empty():
		self_modulate.a = 1.0
		visible = _preview
		u = {"name": unit_id.capitalize(), "level": 1, "hp": 1, "hp_max": 1, "power": 0, "power_max": 1, "power_kind": "mana"}
	else:
		visible = true
	var lvl := int(u.get("level", 1))
	var nm := str(u.get("name", ""))
	var rank := str(u.get("rank", "normal"))
	var tag := "  (Elite)" if rank == "elite" else ("  (Boss)" if rank == "boss" else "")
	_name.text = ("%s%s" % [nm, tag]) if compact else ("%s%s   %d" % [nm, tag, lvl] if not mirrored else "%d   %s%s" % [lvl, nm, tag])
	var base := "HudSmall" if compact else "HudName"
	_name.theme_type_variation = base if unit_id == "player" else "%s_%s" % [base, str(u.get("reaction", "friendly"))]
	var hp := float(u.get("hp", 0.0))
	var hm := maxf(float(u.get("hp_max", 1.0)), 1.0)
	_hp.max_value = hm
	_hp.value = hp
	_hp.theme_type_variation = "HudHealthLow" if hp < hm * 0.35 else "HudHealth"
	_hp_text.text = "Dead" if bool(u.get("dead", false)) else ("%d%%" % roundi(hp / hm * 100.0) if compact else "%d / %d" % [int(hp), int(hm)])
	var pm := float(u.get("power_max", 0.0))
	_pw.visible = pm > 0.0
	_pw.max_value = maxf(pm, 1.0)
	_pw.value = float(u.get("power", 0.0))
	var kind := str(u.get("power_kind", "mana"))
	_pw.theme_type_variation = {"mana": "HudMana", "energy": "HudEnergy", "rage": "HudRage"}.get(kind, "HudMana")
	_pw_text.text = "" if compact else "%d / %d" % [int(_pw.value), int(pm)]
	_portrait.call("set_from", u)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		UiActions.request_target(unit_id)
		accept_event()
