extends Control
## Conversation panel (first-playable S2, 2026-10-29). Ported from v4.3 scripts/hud/widgets/dialogue_panel.gd, cut
## down: a local StyleBoxFlat theme (no HudService), subtitles only (no voice), and it never pauses the game.
## Where am I: speaker name on top, coloured AND marked by kind (person, "(you)", "~ " journal). What can I do: the line,
## then Continue (E / Enter / button) or numbered choices (click or keys 1-9). Esc or x pauses the talk; a paused
## exchange resumes later at the next undelivered line. Sits low in the centre, above where the action bars go.

signal continue_pressed
signal choice_pressed(index: int)
signal close_pressed

const WIDTH := 660.0
const BOTTOM_GAP := 190.0
const KIND_COLOUR := {"npc": Color(0.62, 0.95, 0.62), "player": Color(1.0, 0.83, 0.42), "journal": Color(0.66, 0.84, 1.0), "prompt": Color(0.92, 0.92, 0.92)}
const KIND_MARK := {"npc": "", "player": "(you) ", "journal": "~ ", "prompt": ""}

var box: PanelContainer
var speaker: Label
var line: Label
var choices: VBoxContainer
var cont: Button
var keys: Label
var choice_count: int = 0


func _ready() -> void:
	name = "DialoguePanel"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)   # whole screen (the plain preset left it 0x0, 2026-10-29)
	box = PanelContainer.new()
	box.name = "Box"
	box.mouse_filter = Control.MOUSE_FILTER_STOP
	box.anchor_left = 0.5
	box.anchor_right = 0.5
	box.anchor_top = 1.0
	box.anchor_bottom = 1.0
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	box.offset_left = -WIDTH * 0.5
	box.offset_right = WIDTH * 0.5
	box.offset_bottom = -BOTTOM_GAP
	box.offset_top = -BOTTOM_GAP - 10.0
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.05, 0.06, 0.9)
	sb.border_color = Color(0.78, 0.62, 0.32, 0.8)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(4)
	sb.set_content_margin_all(14)
	box.add_theme_stylebox_override("panel", sb)
	add_child(box)
	# Click controls (2026-10-29): a left click anywhere on a plain line continues, like the Continue button.
	box.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and choice_count == 0:
			continue_pressed.emit())
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	box.add_child(col)
	var head := HBoxContainer.new()
	col.add_child(head)
	speaker = Label.new()
	speaker.name = "Speaker"
	speaker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	speaker.add_theme_font_size_override("font_size", 20)
	speaker.add_theme_constant_override("outline_size", 4)
	speaker.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	head.add_child(speaker)
	var close := Button.new()
	close.name = "Close"
	close.text = "x"
	close.tooltip_text = "Pause the conversation (Esc)"
	close.focus_mode = Control.FOCUS_NONE
	close.custom_minimum_size = Vector2(28, 28)
	close.pressed.connect(func() -> void: close_pressed.emit())
	head.add_child(close)
	line = Label.new()
	line.name = "Line"
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.custom_minimum_size = Vector2(WIDTH - 32.0, 0)
	line.add_theme_font_size_override("font_size", 18)
	col.add_child(line)
	choices = VBoxContainer.new()
	choices.name = "Choices"
	col.add_child(choices)
	var foot := HBoxContainer.new()
	col.add_child(foot)
	keys = Label.new()
	keys.name = "Keys"
	keys.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	keys.add_theme_font_size_override("font_size", 13)
	keys.modulate = Color(1, 1, 1, 0.7)
	foot.add_child(keys)
	cont = Button.new()
	cont.name = "Continue"
	cont.text = "Continue"
	cont.focus_mode = Control.FOCUS_NONE
	cont.custom_minimum_size = Vector2(120, 30)
	cont.pressed.connect(func() -> void: continue_pressed.emit())
	foot.add_child(cont)
	visible = false


## Shows one line. options: Array of strings (empty = a Continue line).
func show_line(who: String, kind: String, text: String, options: Array = []) -> void:
	visible = true
	speaker.text = str(KIND_MARK.get(kind, "")) + who
	speaker.add_theme_color_override("font_color", KIND_COLOUR.get(kind, Color.WHITE))
	line.text = text
	for c: Node in choices.get_children():
		choices.remove_child(c)
		c.queue_free()
	choice_count = options.size()
	for i: int in options.size():
		var b := Button.new()
		b.text = "%d. %s" % [i + 1, str(options[i])]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		var idx := i
		b.pressed.connect(func() -> void: choice_pressed.emit(idx))
		choices.add_child(b)
	cont.visible = options.is_empty()
	keys.text = ("1-%d or click: choose  ·  Esc: close (nothing is chosen)" % options.size()) if not options.is_empty() else "Click, E or Space: continue  ·  Esc: pause"


func close_panel() -> void:
	visible = false
