extends PanelContainer
## First-playable S4 (2026-10-29): a unit frame (name and level, health bar, resource bar, one status line), after
## v4.3 hud/widgets/unit_frame.gd but fed directly: `source` is a Callable that returns
## {name, level, hp, max_hp, res, res_max, res_name, status} or {} (frame hidden). The player frame and the target
## frame are two of these. Polled at 10 Hz; no autoload, no theme file.

const Style := preload("res://scripts/hud/hud_style.gd")
const POLL_S := 0.1

var source: Callable = Callable()
var _name: Label
var _hp: ProgressBar
var _hp_text: Label
var _res: ProgressBar
var _res_text: Label
var _status: Label
var _poll: float = 0.0
var data: Dictionary = {}     ## last values shown (tests read it)


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", Style.panel())


func _ready() -> void:
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.custom_minimum_size = Vector2(250, 0)
	box.add_theme_constant_override("separation", 3)
	add_child(box)
	_name = Style.label(15)
	box.add_child(_name)
	_hp = Style.bar(Style.HP, 16.0)
	box.add_child(_hp)
	_hp_text = Style.label(12)
	_hp_text.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hp_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hp_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hp.add_child(_hp_text)
	_res = Style.bar(Style.RESOLVE, 10.0)
	box.add_child(_res)
	_res_text = Style.label(10)
	_res_text.set_anchors_preset(Control.PRESET_FULL_RECT)
	_res_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_res_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_res.add_child(_res_text)
	_status = Style.label(12, Style.DIM)
	box.add_child(_status)
	refresh()


func bind(p_source: Callable) -> void:
	source = p_source
	refresh()


func _process(delta: float) -> void:
	_poll -= delta
	if _poll <= 0.0:
		_poll = POLL_S
		refresh()


func refresh() -> void:
	if _name == null:
		return
	data = source.call() if source.is_valid() else {}
	visible = not data.is_empty()
	if data.is_empty():
		return
	var lv := int(data.get("level", 0))
	_name.text = ("%s   L%d" % [str(data.get("name", "?")), lv]) if lv > 0 else str(data.get("name", "?"))
	var mx := maxi(int(data.get("max_hp", 1)), 1)
	_hp.max_value = float(mx)
	_hp.value = float(clampi(int(data.get("hp", 0)), 0, mx))
	_hp_text.text = "%s / %s" % [Style.num(int(data.get("hp", 0))), Style.num(mx)]
	var rmx := int(data.get("res_max", 0))
	_res.visible = rmx > 0
	if rmx > 0:
		_res.max_value = float(rmx)
		_res.value = float(clampi(int(data.get("res", 0)), 0, rmx))
		_res_text.text = "%s %d / %d" % [str(data.get("res_name", "")), int(data.get("res", 0)), rmx]
	var st := str(data.get("status", ""))
	_status.text = st
	_status.visible = st != ""
