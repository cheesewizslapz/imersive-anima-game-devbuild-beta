extends Control
## A small modal box on the menu stack (menus_v1, Oct 11, 2026): a title, a line of text and a row of buttons, with
## an optional countdown (the "keep these settings?" box reverts by itself when it runs out).
## Made by MenuStack.dialog(). Every button closes the box first, then runs its action. Esc / B = the last button.

const Kit := preload("res://scripts/ui/ui_kit.gd")

var stack: Node
var seconds_left: float = 0.0
var _title: String = ""
var _text: String = ""
var _buttons: Array = []
var _on_timeout: Callable = Callable()
var _body: Label
var _first: Button
var _done: bool = false


func setup(title: String, text: String, buttons: Array, seconds: float = 0.0, on_timeout: Callable = Callable()) -> void:
	_title = title
	_text = text
	_buttons = buttons
	seconds_left = seconds
	_on_timeout = on_timeout


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var parts := Kit.centred_panel(Vector2(620, 0))
	var root: Control = parts[0]
	var box: VBoxContainer = parts[1]
	add_child(root)
	box.add_child(Kit.label(_title, "MenuHeading"))
	_body = Kit.label(_text, "", true)
	_body.custom_minimum_size.x = 560
	box.add_child(_body)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)
	for b: Array in _buttons:
		var cb: Callable = b[1] if b.size() > 1 else Callable()
		var btn := Kit.button(str(b[0]), _press.bind(cb), str(b[2]) if b.size() > 2 else "", 130.0)
		row.add_child(btn)
		if _first == null:
			_first = btn
	_refresh_text()


func first_focus() -> Control:
	return _first


func _press(cb: Callable) -> void:
	if _done:
		return
	_done = true
	if stack:
		stack.call("pop")
	if cb.is_valid():
		cb.call()


## Esc / B: the last button (Cancel, Revert...).
func back() -> bool:
	if not _buttons.is_empty():
		var last: Array = _buttons[_buttons.size() - 1]
		_press(last[1] if last.size() > 1 else Callable())
		return true
	return false


func _process(delta: float) -> void:
	if seconds_left <= 0.0 or _done:
		return
	seconds_left -= delta
	_refresh_text()
	if seconds_left <= 0.0:
		_press(_on_timeout)


func _refresh_text() -> void:
	if _body == null:
		return
	_body.text = _text if seconds_left <= 0.0 else "%s\n\nGoing back in %d s." % [_text, ceili(seconds_left)]
