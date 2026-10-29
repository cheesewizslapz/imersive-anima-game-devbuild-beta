extends VBoxContainer
## First-playable S4 (2026-10-29): the action bar, after v4.3 hud/widgets/action_bar.gd but fed directly by
## player_melee.gd slot_state(). Layout, bottom centre:
##   companion row  - 6 command slots (no companion exists in the opening: all drawn disabled, "unavailable")
##   secondary row  - 12 slots on Shift+1..0,-,=
##   main row       - 4 stance pips, then 12 slots on 1..0,-,=
## A slot that is empty or holds an action the player does not own (not unlocked / not built) is drawn disabled and
## reports "unavailable" (OPEN_EXTRA_17: no fake XP, damage or items). Display only: the keys themselves are read by
## player_melee.gd, so this bar never takes the mouse and cannot double-fire an action.

const Style := preload("res://scripts/hud/hud_style.gd")
const KEYS: Array[String] = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "-", "="]
const SLOT := 42.0
const STANCES := 4
const COMMANDS := 6
const POLL_S := 0.1

var melee: Node = null        ## player_melee.gd
var names: Dictionary = {}    ## ability -> short name
var main_slots: Array = []    ## PanelContainer x12
var second_slots: Array = []
var stance_pips: Array = []
var command_slots: Array = []
var _poll: float = 0.0
var _sb_off: StyleBoxFlat = Style.panel(Style.DISABLED, Color(0.3, 0.3, 0.3), 2)
var _sb_ready: StyleBoxFlat = Style.panel(Style.READY, Style.EDGE, 2)
var _sb_wait: StyleBoxFlat = Style.panel(Style.READY, Color(0.35, 0.3, 0.2), 2)


func _init() -> void:
	name = "ActionBar"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 4)
	alignment = BoxContainer.ALIGNMENT_END


func _ready() -> void:
	var cmd_row := _row()
	for i: int in COMMANDS:
		command_slots.append(_slot(cmd_row, "C%d" % (i + 1), Vector2(SLOT * 0.8, SLOT * 0.6)))
	var sec_row := _row()
	for i: int in 12:
		second_slots.append(_slot(sec_row, "S" + KEYS[i], Vector2(SLOT, SLOT)))
	var main_row := _row()
	var pips := VBoxContainer.new()
	pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pips.add_theme_constant_override("separation", 2)
	main_row.add_child(pips)
	for i: int in STANCES:
		var p := PanelContainer.new()
		p.name = "Stance%d" % (i + 1)
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.custom_minimum_size = Vector2(12, SLOT / 4.0 - 2.0)
		p.add_theme_stylebox_override("panel", Style.panel(Style.DISABLED, Color(0.3, 0.3, 0.3), 0))
		p.tooltip_text = "Stance %d: unavailable" % (i + 1)
		pips.add_child(p)
		stance_pips.append(p)
	for i: int in 12:
		main_slots.append(_slot(main_row, KEYS[i], Vector2(SLOT, SLOT)))
	refresh()


func bind(p_melee: Node, p_names: Dictionary) -> void:
	melee = p_melee
	names = p_names
	refresh()


func _row() -> HBoxContainer:
	var r := HBoxContainer.new()
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	r.add_theme_constant_override("separation", 4)
	add_child(r)
	return r


func _slot(row: HBoxContainer, key: String, sz: Vector2) -> PanelContainer:
	var p := PanelContainer.new()
	p.name = "Slot_" + key.replace("-", "Minus").replace("=", "Equal")
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.custom_minimum_size = sz
	p.add_theme_stylebox_override("panel", _sb_off)
	var l := Style.label(10)
	l.name = "Text"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.clip_text = true
	p.add_child(l)
	p.set_meta("key", key)
	p.set_meta("state", {"available": false, "reason": "unavailable"})
	row.add_child(p)
	return p


## What one slot reports. row: "main" | "secondary" | "stance" | "command".
func slot_report(row: String, i: int) -> Dictionary:
	match row:
		"main", "secondary":
			if melee == null or i < 0 or i >= 12:
				return {"ability": "", "available": false, "reason": "unavailable"}
			return melee.call("slot_state", i, row == "secondary")
		"stance":
			return {"ability": "", "available": false, "reason": "unavailable"}   # stances are not built in the opening
		"command":
			return {"ability": "", "available": false, "reason": "unavailable"}   # no companion in the opening
	return {"ability": "", "available": false, "reason": "unavailable"}


func _process(delta: float) -> void:
	_poll -= delta
	if _poll <= 0.0:
		_poll = POLL_S
		refresh()


func refresh() -> void:
	if main_slots.is_empty():
		return
	for i: int in 12:
		_paint(main_slots[i], slot_report("main", i))
		_paint(second_slots[i], slot_report("secondary", i))
	for i: int in COMMANDS:
		_paint(command_slots[i], slot_report("command", i))


func _paint(p: PanelContainer, st: Dictionary) -> void:
	p.set_meta("state", st)
	var l: Label = p.get_node("Text")
	var key := str(p.get_meta("key"))
	var ab := str(st.get("ability", ""))
	if not bool(st.get("available", false)):
		p.add_theme_stylebox_override("panel", _sb_off)
		l.add_theme_color_override("font_color", Style.DIM)
		l.text = key if ab == "" else "%s\n%s" % [key, str(names.get(ab, ab))]
		p.tooltip_text = "unavailable"
		return
	var wait := maxf(float(st.get("cooldown", 0.0)), float(st.get("gcd", 0.0)))
	p.add_theme_stylebox_override("panel", _sb_ready if wait <= 0.0 else _sb_wait)
	l.add_theme_color_override("font_color", Style.TEXT if wait <= 0.0 else Style.DIM)
	l.text = "%s\n%s" % [key, str(names.get(ab, ab))] + ("\n%.1f" % wait if wait > 0.0 else "")
	p.tooltip_text = str(names.get(ab, ab))
