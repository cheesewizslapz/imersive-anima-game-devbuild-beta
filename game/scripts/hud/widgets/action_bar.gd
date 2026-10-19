extends PanelContainer
## An action bar (hud-build, Oct 14, 2026): a row of action buttons for one bar id in UiState ("main", "bar2",
## "stance", "pet"). Options: bar, slots, small (smaller buttons), keys ("main" = keys 1-0, - and =; "none").
## The main bar's keys use the game's own skill_1..skill_10 actions (so rebinding in Controls changes them too);
## slots 11 and 12 use two new actions, hud_slot_11 (-) and hud_slot_12 (=). In the real game, keys 1-0 are still
## run by the game's own ability system (the bridge mirrors it), so one key press never fires twice.
## One redraw per HUD clock tick while something is cooling down; nothing runs every frame.

const ActionButton := preload("res://scripts/hud/widgets/action_button.gd")

var bar_id: String = "main"
var count: int = 12
var small: bool = false
var keys: String = "none"
var buttons: Array[Control] = []


func setup(opts: Dictionary) -> void:
	bar_id = str(opts.get("bar", "main"))
	count = int(opts.get("slots", 12))
	small = bool(opts.get("small", false))
	keys = str(opts.get("keys", "none"))


static func ensure_actions() -> void:
	for pair: Array in [["hud_slot_11", KEY_MINUS], ["hud_slot_12", KEY_EQUAL]]:
		var a: String = pair[0]
		if InputMap.has_action(a):
			continue
		InputMap.add_action(a, 0.2)
		var ev := InputEventKey.new()
		ev.physical_keycode = pair[1]
		InputMap.action_add_event(a, ev)


func _key_action(i: int) -> String:
	if keys != "main":
		return ""
	if i < 10:
		return "skill_%d" % (i + 1)
	return "hud_slot_%d" % (i + 1) if i < 12 else ""


func _key_text(i: int) -> String:
	var a := _key_action(i)
	if a == "":
		return ""
	var kb := get_node_or_null(^"/root/Keybinds")
	if kb and a.begins_with("skill_"):
		return str(kb.call("key_text", a))
	return ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "-", "="][i]


func _ready() -> void:
	theme_type_variation = "HudPanel"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	ensure_actions()
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3 if small else 4)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(row)
	var px := float(get_theme_constant("slot_small_px" if small else "slot_px", "HudColors"))
	for i: int in count:
		var b: Control = ActionButton.new()
		b.set("bar_id", bar_id)
		b.set("index", i)
		b.set("px", px)
		b.set("key_text", _key_text(i))
		b.name = "Slot%d" % (i + 1)
		row.add_child(b)
		buttons.append(b)
	# methods, not lambdas: Godot drops a method's connection when this bar is freed (a lambda's would linger)
	UiState.bar_changed.connect(_on_bar_changed)
	UiState.cooldown_started.connect(_on_cooldown)
	UiState.gcd_started.connect(_on_gcd)
	UiState.unit_changed.connect(_on_unit)
	HudService.tick.connect(_on_tick)
	var kb := get_node_or_null(^"/root/Keybinds")
	if kb and kb.has_signal("changed"):
		kb.connect("changed", _relabel)


func _on_bar_changed(id: String) -> void:
	if id == bar_id:
		_redraw()


func _on_cooldown(_id: String, _start: float, _dur: float) -> void:
	_redraw()


func _on_gcd(_start: float, _dur: float) -> void:
	_redraw()


func _on_unit(_u: String) -> void:
	_redraw()


func _on_tick(_t: float) -> void:
	_redraw()


func _relabel() -> void:
	for i: int in buttons.size():
		buttons[i].set("key_text", _key_text(i))
	_redraw()


func _redraw() -> void:
	for b: Control in buttons:
		b.queue_redraw()


func button(i: int) -> Control:
	return buttons[i] if i >= 0 and i < buttons.size() else null


func _unhandled_input(event: InputEvent) -> void:
	if keys != "main" or not is_visible_in_tree() or HudService.edit_mode:
		return
	if event is InputEventKey and ((event as InputEventKey).echo or Input.is_key_pressed(KEY_ALT)):
		return
	for i: int in count:
		var a := _key_action(i)
		if a == "" or not InputMap.has_action(a):
			continue
		# in the real game the game's own system already runs keys 1-0 (the bridge mirrors that bar here)
		if i < 10 and UiActions.bridge != null:
			continue
		if event.is_action_pressed(a):
			UiActions.request_slot(bar_id, i)
			get_viewport().set_input_as_handled()
			return
