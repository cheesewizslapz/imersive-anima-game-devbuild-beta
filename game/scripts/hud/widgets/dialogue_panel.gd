extends Control
## The conversation widget (build-1-40 B2, 2026-10-20, PROVISIONAL; ui-ux skill). Scene: scenes/hud/dialogue_panel.tscn.
## Made by the dialogue runner (scripts/campaign/dialogue_runner.gd) on its own CanvasLayer, so it shows with the old
## HUD and with the new one. It never pauses the game: the world, enemies and the player keep running.
## Where am I: the speaker's name (and role) on top, coloured AND marked by kind (a person, you, the journal).
## What can I do: the line, then either Continue (E or the button) or numbered choices (click, or keys 1-9 while the
## choices show). What just happened: each choice's result plays as the next line. Escape (or x) pauses the talk;
## the exchange resumes later at the next undelivered line.
## The panel sits low in the centre, above the action bars, and keeps the middle of the screen clear.

signal continue_pressed
signal choice_pressed(index: int)
signal close_pressed

const WIDTH := 640.0
const BOTTOM_GAP := 196.0
const KIND_COLOUR := {"npc": Color(0.55, 1.0, 0.55), "player": Color(1.0, 0.83, 0.42), "journal": Color(0.62, 0.86, 1.0)}
const KIND_MARK := {"npc": "", "player": "(you) ", "journal": "~ "}

var _box: PanelContainer
var _name: Label
var _role: Label
var _line: Label
var _choices: VBoxContainer
var _continue: Button
var _close: Button
var _keys: Label
var _kind: String = "npc"
var _choice_count: int = 0
var text_size: int = 18


func _ready() -> void:
	name = "DialoguePanel"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var hs := get_node_or_null(^"/root/HudService")
	if hs and hs.get("theme") is Theme:
		theme = hs.get("theme") as Theme
	_box = PanelContainer.new()
	_box.name = "Box"
	_box.theme_type_variation = "HudPanelPlain"
	_box.mouse_filter = Control.MOUSE_FILTER_STOP
	_box.anchor_left = 0.5
	_box.anchor_right = 0.5
	_box.anchor_top = 1.0
	_box.anchor_bottom = 1.0
	_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_box.offset_left = -WIDTH * 0.5
	_box.offset_right = WIDTH * 0.5
	_box.offset_bottom = -BOTTOM_GAP
	_box.offset_top = -BOTTOM_GAP - 10.0
	_box.custom_minimum_size = Vector2(WIDTH, 0)
	if theme == null:   # no HUD theme (tests, tools): a plain dark box with a gold edge
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.05, 0.06, 0.1, 0.88)
		sb.border_color = Color(1.0, 0.83, 0.42, 0.7)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(6)
		sb.set_content_margin_all(12)
		_box.add_theme_stylebox_override("panel", sb)
	add_child(_box)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	_box.add_child(col)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	col.add_child(head)
	_name = Label.new()
	_name.name = "Speaker"
	_name.theme_type_variation = "HudTitle"
	_name.add_theme_font_size_override("font_size", text_size + 2)
	_name.add_theme_constant_override("outline_size", 4)
	_name.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	head.add_child(_name)
	_role = Label.new()
	_role.name = "Role"
	_role.theme_type_variation = "HudDim"
	_role.add_theme_font_size_override("font_size", text_size - 4)
	_role.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_role.clip_text = true
	_role.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head.add_child(_role)
	_close = Button.new()
	_close.name = "Close"
	_close.text = "x"
	_close.tooltip_text = "Pause the conversation (Esc)"
	_close.focus_mode = Control.FOCUS_NONE
	_close.theme_type_variation = "HudMicro"
	_close.custom_minimum_size = Vector2(26, 26)
	_close.pressed.connect(func() -> void: close_pressed.emit())
	head.add_child(_close)
	_line = Label.new()
	_line.name = "Line"
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line.custom_minimum_size = Vector2(WIDTH - 32.0, 0)
	_line.add_theme_font_size_override("font_size", text_size)
	_line.add_theme_constant_override("outline_size", 3)
	_line.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	col.add_child(_line)
	_choices = VBoxContainer.new()
	_choices.name = "Choices"
	_choices.add_theme_constant_override("separation", 4)
	col.add_child(_choices)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 10)
	col.add_child(foot)
	_keys = Label.new()
	_keys.name = "Keys"
	_keys.theme_type_variation = "HudDim"
	_keys.add_theme_font_size_override("font_size", text_size - 5)
	_keys.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_keys.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	foot.add_child(_keys)
	_continue = Button.new()
	_continue.name = "Continue"
	_continue.text = "Continue"
	_continue.focus_mode = Control.FOCUS_NONE
	_continue.custom_minimum_size = Vector2(120, 30)
	_continue.pressed.connect(func() -> void: continue_pressed.emit())
	foot.add_child(_continue)
	visible = false


## One spoken line. kind_id: the speaker id (PLAYER, JOURNAL, ROLE_*, NPC###); cont: the button text.
func show_line(speaker_name: String, role: String, text: String, kind_id: String, cont: String = "Continue") -> void:
	_set_head(speaker_name, role, kind_id)
	_line.text = text
	_clear_choices()
	_continue.visible = true
	_continue.text = cont
	_keys.text = "%s: %s    Esc: pause" % [_use_key(), cont.to_lower()]
	visible = true


## A choice: the prompt line and one numbered button per option.
func show_choices(speaker_name: String, role: String, text: String, kind_id: String, labels: Array[String]) -> void:
	_set_head(speaker_name, role, kind_id)
	_line.text = text
	_clear_choices()
	for i: int in labels.size():
		var b := Button.new()
		b.text = "%d.  %s" % [i + 1, labels[i]]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(0, 30)
		b.add_theme_font_size_override("font_size", text_size - 1)
		var idx := i
		b.pressed.connect(func() -> void: choice_pressed.emit(idx))
		_choices.add_child(b)
	_choice_count = labels.size()
	_continue.visible = false
	_keys.text = "Click a choice or press 1-%d    Esc: pause" % maxi(labels.size(), 1)
	visible = true


func hide_panel() -> void:
	_clear_choices()
	visible = false


func _set_head(speaker_name: String, role: String, kind_id: String) -> void:
	_kind = "player" if kind_id == "PLAYER" else ("journal" if kind_id == "JOURNAL" else "npc")
	_name.text = str(KIND_MARK[_kind]) + speaker_name
	_name.add_theme_color_override("font_color", KIND_COLOUR[_kind])
	_role.text = ("<%s>" % role) if role != "" and _kind == "npc" else ""


func _clear_choices() -> void:
	for c: Node in _choices.get_children():
		_choices.remove_child(c)
		c.queue_free()
	_choice_count = 0


func _use_key() -> String:
	var kb := get_node_or_null(^"/root/Keybinds")
	if kb and kb.has_method("key_text"):
		var k := str(kb.call("key_text", "use"))
		if k != "":
			return k
	return "E"


## Keys 1-9 pick a choice while the choices show; Escape pauses the conversation. Nothing else is taken.
func _input(event: InputEvent) -> void:
	if not visible:
		return
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	if k.keycode == KEY_ESCAPE:
		close_pressed.emit()
		get_viewport().set_input_as_handled()
		return
	if _choice_count > 0 and k.keycode >= KEY_1 and k.keycode <= KEY_9:
		var i := int(k.keycode - KEY_1)
		if i < _choice_count:
			choice_pressed.emit(i)
			get_viewport().set_input_as_handled()


# --- read-back for tests and tools --------------------------------------------------------------------------------

func shown_name() -> String:
	return _name.text if _name else ""


func shown_text() -> String:
	return _line.text if _line else ""


func choice_count() -> int:
	return _choice_count


func choice_text(i: int) -> String:
	if _choices == null or i < 0 or i >= _choices.get_child_count():
		return ""
	var b := _choices.get_child(i) as Button
	return b.text if b else ""


func continue_text() -> String:
	return _continue.text if _continue and _continue.visible else ""
