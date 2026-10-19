extends PanelContainer
## The chat box (hud-build, Oct 14, 2026), local only for now: tabs (General, Combat, Party), the log (newest at the
## bottom, kept to the last 500 lines), and a line to type in. What you type goes through UiActions (it shows as
## "say" in your own chat; a server can take it later). Colours per channel come from the theme.
## While you type, the game bridge pauses the character's movement keys so typing "w" doesn't walk.

const TABS: Array[Array] = [["General", ["say", "system", "party", "whisper"]], ["Combat", ["combat", "system"]], ["Party", ["party"]]]

var _log: RichTextLabel
var _input: LineEdit
var _tab: int = 0
var _tab_buttons: Array[Button] = []


func _ready() -> void:
	theme_type_variation = "HudChat"
	mouse_filter = Control.MOUSE_FILTER_PASS
	custom_minimum_size = Vector2(440, 0)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	add_child(box)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 3)
	box.add_child(tabs)
	var group := ButtonGroup.new()
	for i: int in TABS.size():
		var b := Button.new()
		b.text = str(TABS[i][0])
		b.theme_type_variation = "HudTab"
		b.toggle_mode = true
		b.button_group = group
		b.focus_mode = Control.FOCUS_NONE
		b.button_pressed = i == 0
		b.pressed.connect(func() -> void: _set_tab(i))
		tabs.add_child(b)
		_tab_buttons.append(b)
	_log = RichTextLabel.new()
	_log.bbcode_enabled = true
	_log.scroll_following = true
	_log.custom_minimum_size = Vector2(430, 170)
	_log.selection_enabled = false
	_log.mouse_filter = Control.MOUSE_FILTER_PASS
	box.add_child(_log)
	_input = LineEdit.new()
	_input.theme_type_variation = "HudChatInput"
	_input.placeholder_text = "Click here to chat"
	_input.max_length = 200
	_input.text_submitted.connect(_on_submit)
	_input.focus_entered.connect(func() -> void: _typing(true))
	_input.focus_exited.connect(func() -> void: _typing(false))
	box.add_child(_input)
	UiState.chat_added.connect(_on_added)
	_rebuild()


func _typing(on: bool) -> void:
	if UiActions.bridge != null and UiActions.bridge.has_method("set_typing"):
		UiActions.bridge.call("set_typing", on)


func _on_submit(t: String) -> void:
	UiActions.request_send_chat(t)
	_input.text = ""
	_input.release_focus()


func _set_tab(i: int) -> void:
	_tab = i
	_rebuild()


func _shows(channel: String) -> bool:
	return channel in (TABS[_tab][1] as Array)


func _line(e: Dictionary) -> String:
	var ch := str(e.get("channel", "say"))
	var c := get_theme_color("chat_" + ch, "HudColors") if has_theme_color("chat_" + ch, "HudColors") else get_theme_color("text", "HudColors")
	var prefix := {"party": "[Party] ", "system": "", "combat": "", "whisper": "", "say": ""}.get(ch, "") as String
	return "[color=#%s]%s%s[/color]" % [c.to_html(false), prefix, str(e.get("text", "")).replace("[", "[lb]")]


func _on_added(e: Dictionary) -> void:
	if not _shows(str(e.get("channel", ""))):
		return
	if _log.get_paragraph_count() > UiState.CHAT_CAP:
		_rebuild()
		return
	_log.append_text(("\n" if _log.get_parsed_text() != "" else "") + _line(e))


func _rebuild() -> void:
	var parts: Array[String] = []
	for e: Variant in UiState.chat:
		var ed: Dictionary = e
		if _shows(str(ed.get("channel", ""))):
			parts.append(_line(ed))
	_log.clear()
	_log.append_text("\n".join(parts))


func line_count() -> int:
	return _log.get_paragraph_count() if _log else 0
