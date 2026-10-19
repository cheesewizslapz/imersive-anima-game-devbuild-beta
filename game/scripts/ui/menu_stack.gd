extends CanvasLayer
## The menu stack (menus_v1, Oct 11, 2026): every menu screen opens on top of the one before and Esc / gamepad B goes
## back one step; the last step back resumes the game. The HUD owns one (scripts/hud.gd); the scene pauses the world
## (hub_main.gd / region_shell.gd set_menu) and this layer keeps working while paused (process mode Always).
##   open_pause()            the pause menu (Resume, Continue, Save, Load, Settings, Controls, Quit)
##   open_screen("settings") a screen by name: "settings", "controls", "save", "load"
##   push(screen) / pop() / clear() / is_open() / top_name()
##   dialog(title, text, buttons, seconds, on_timeout)   a small modal box on the stack (confirm, countdown, swap)
## Keyboard, mouse and gamepad all work: each screen gives focus to its first control when it opens, the theme draws
## a teal rim on the focused control, and Godot's ui_* actions (arrows, stick, d-pad, Enter / A) move and press.
## Gamepad Start closes the whole menu.

signal closed
signal screen_changed(screen_name: String)

const MenuTheme := preload("res://themes/menu_theme.gd")
const LookB := preload("res://scripts/character/character_screen_style.gd")
const Kit := preload("res://scripts/ui/ui_kit.gd")
const SCREENS: Dictionary = {
	"pause": "res://scripts/ui/pause_menu.gd",
	"settings": "res://scripts/ui/settings_screen.gd",
	"controls": "res://scripts/ui/controls_screen.gd",
	"save": "res://scripts/ui/save_load_screen.gd",
	"load": "res://scripts/ui/save_load_screen.gd",
}

## The scene's HUD (resume / quit go through its signals so the scene's own menu code runs).
var hud: Node
var screens: Array[Control] = []
var root_control: Control
var _dim: ColorRect
var _focus_memory: Dictionary = {}   ## screen instance id -> the control that had focus when another opened on top


func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	root_control = Control.new()
	root_control.name = "MenuRoot"
	root_control.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_control.mouse_filter = Control.MOUSE_FILTER_STOP
	root_control.visible = false
	add_child(root_control)
	_dim = ColorRect.new()
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.color = Color(0.02, 0.03, 0.06, 0.55)
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_control.add_child(_dim)
	_apply_theme()
	SettingsRegistry.setting_changed.connect(_on_setting)


func _on_setting(id: String, _v: Variant) -> void:
	if id == "text_size" or id == "high_contrast":
		_apply_theme()


func _apply_theme() -> void:
	# v4.0 (bugs40): look B (parchment and gold, like the Character and start screens); the old teal glass is MenuTheme
	root_control.theme = LookB.menu_theme(SettingsRegistry.text_scale(), bool(SettingsRegistry.get_value("high_contrast")))


func is_open() -> bool:
	return not screens.is_empty()


func top() -> Control:
	return screens[screens.size() - 1] if not screens.is_empty() else null


func top_name() -> String:
	var t := top()
	return str(t.get_meta(&"screen_name", t.name)) if t else ""


func depth() -> int:
	return screens.size()


func open_pause() -> Control:
	clear()
	return open_screen("pause")


## Opens a named screen on top ("settings", "controls", "save", "load", "pause").
func open_screen(screen_name: String) -> Control:
	if not SCREENS.has(screen_name):
		push_warning("MenuStack: no screen '%s'" % screen_name)
		return null
	var s: Control = (load(SCREENS[screen_name]) as GDScript).new()
	s.name = screen_name.capitalize().replace(" ", "")
	s.set_meta(&"screen_name", screen_name)
	if "mode" in s:
		s.set("mode", screen_name)
	return push(s)


func push(screen: Control) -> Control:
	var below := top()
	if below:
		var f := get_viewport().gui_get_focus_owner()
		if f and below.is_ancestor_of(f):
			_focus_memory[below.get_instance_id()] = f
		below.visible = false
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	if "stack" in screen:
		screen.set("stack", self)
	screens.append(screen)
	root_control.add_child(screen)
	root_control.visible = true
	_focus_first.call_deferred(screen)
	screen_changed.emit(top_name())
	return screen


func pop() -> void:
	if screens.is_empty():
		return
	var s: Control = screens.pop_back()
	if s.has_method("on_close"):
		s.call("on_close")
	s.queue_free()
	if screens.is_empty():
		root_control.visible = false
		resume()
		closed.emit()
		return
	var t := top()
	t.visible = true
	if t.has_method("on_return"):
		t.call("on_return")
	_restore_focus.call_deferred(t, _focus_memory.get(t.get_instance_id()))
	screen_changed.emit(top_name())


## Pops until the named screen is on top (or the stack is empty).
func pop_to(screen_name: String) -> void:
	while not screens.is_empty() and top_name() != screen_name:
		pop()


func clear() -> void:
	for s: Control in screens:
		if s.has_method("on_close"):
			s.call("on_close")
		s.queue_free()
	screens.clear()
	_focus_memory.clear()
	root_control.visible = false


## Back on a screen: the control that had focus before, if it still exists (a screen may have rebuilt its rows).
func _restore_focus(screen: Control, f: Variant) -> void:
	if is_instance_valid(f) and f is Control and (f as Control).is_inside_tree() and (f as Control).is_visible_in_tree():
		(f as Control).grab_focus()
	else:
		_focus_first(screen)


func _focus_first(screen: Control) -> void:
	if not is_instance_valid(screen) or not screen.is_inside_tree():
		return
	var c: Control = screen.call("first_focus") if screen.has_method("first_focus") else null
	if c == null:
		c = _find_focusable(screen)
	if c:
		c.grab_focus()


func _find_focusable(n: Node) -> Control:
	for k: Node in n.get_children():
		if k is Control and (k as Control).focus_mode == Control.FOCUS_ALL and (k as Control).is_visible_in_tree():
			if not (k is BaseButton and (k as BaseButton).disabled):
				return k as Control
		var deeper := _find_focusable(k)
		if deeper:
			return deeper
	return null


## Back one step (what Esc and gamepad B do). A screen may take it first (a key capture, an unsaved choice).
func back() -> void:
	var t := top()
	if t and t.has_method("back") and bool(t.call("back")):
		return
	pop()


## Resumes the game: through the HUD when the scene listens (it unpauses and closes the menu), else directly.
func resume() -> void:
	var via_hud := hud != null and hud.has_signal("resume_pressed") and not hud.get_signal_connection_list("resume_pressed").is_empty()
	if via_hud:
		if hud.has_method("request_resume"):
			hud.call("request_resume")
		else:
			hud.emit_signal("resume_pressed")
	clear()
	if get_tree().paused and not via_hud:
		get_tree().paused = false


func quit_game() -> void:
	if hud and hud.has_signal("quit_pressed") and hud.get_signal_connection_list("quit_pressed").size() > 0:
		if hud.has_method("request_quit"):
			hud.call("request_quit")
		else:
			hud.emit_signal("quit_pressed")
	else:
		get_tree().quit()


func _unhandled_input(event: InputEvent) -> void:
	if not is_open():
		return
	if event.is_action_pressed("ui_cancel"):
		back()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("menu"):
		resume()   # gamepad Start (Esc is ui_cancel too, so it went back above)
		get_viewport().set_input_as_handled()


# --- dialogs ------------------------------------------------------------------------------------------------------

## A small modal box on the stack. buttons: [[text, Callable, variation], ...] (each button closes the box, then runs
## its Callable). seconds > 0 shows a countdown and runs on_timeout when it ends. Esc runs the last button.
func dialog(title: String, text: String, buttons: Array, seconds: float = 0.0, on_timeout: Callable = Callable()) -> Control:
	var d: Control = (load("res://scripts/ui/menu_dialog.gd") as GDScript).new()
	d.set_meta(&"screen_name", "dialog")
	d.call("setup", title, text, buttons, seconds, on_timeout)
	return push(d)
