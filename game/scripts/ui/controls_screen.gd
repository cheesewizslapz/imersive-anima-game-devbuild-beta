extends Control
## The Controls & keys screen (menus_v1, Oct 11, 2026): every rebindable action (Keybinds.ACTIONS) with its two
## slots. Click a slot (or Enter / A on it), then press a key or a mouse button: it is bound by where the key sits
## (physical keycode), so the layout of your keyboard doesn't matter. Hold Shift first for a Shift chord (Shift+1).
## Esc cancels the capture, Delete clears the slot. A key another action uses asks "swap?". Reserved keys (Esc, M,
## T, G) and the camera's mouse buttons are refused with the reason. Reset per action (the ↺ button) or all.
## Changes are saved at once (settings.cfg [input]) and the F1 help shows the new keys.

const Kit := preload("res://scripts/ui/ui_kit.gd")
const PANEL_SIZE := Vector2(1120, 800)
## Frames after a capture starts in which input is ignored (the press that started it never becomes the bind).
const CAPTURE_GRACE_FRAMES := 2

var stack: Node
## [action, slot] while waiting for a key, else [].
var capturing: Array = []
var _slots: Dictionary = {}                     ## "action/slot" -> Button
var _status: Label
var _first: Control
var _panel: PanelContainer
var _capture_frame: int = 0
var _shift_held: bool = false
var _list: VBoxContainer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var parts := Kit.centred_panel(PANEL_SIZE)
	add_child(parts[0])
	var box: VBoxContainer = parts[1]
	_panel = parts[2]
	box.add_child(Kit.label("CONTROLS & KEYS", "MenuTitle"))
	box.add_child(Kit.label("Two keys per action. Keys trigger slots (attack, special, skills 1-4), so stances can change what a slot does later.", "MenuDim", true))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.custom_minimum_size.y = 200   # the panel's own height (fitted to the window) gives it the rest
	box.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 4)
	scroll.add_child(_list)
	_build_list()
	_status = Kit.label("", "MenuValue", true)
	_status.custom_minimum_size.y = 50
	box.add_child(_status)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 10)
	foot.add_child(Kit.button("Reset all keys", _reset_all, "DangerButton"))
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(gap)
	foot.add_child(Kit.button("Back", func() -> void: stack.call("back"), "", 140.0))
	box.add_child(foot)
	_idle_status()
	Keybinds.changed.connect(_refresh)
	get_viewport().size_changed.connect(_fit)
	_fit.call_deferred()


func _fit() -> void:
	if is_instance_valid(_panel):
		Kit.fit_panel(_panel, PANEL_SIZE)


func first_focus() -> Control:
	return _first


func _build_list() -> void:
	var group := ""
	for a: Array in Keybinds.ACTIONS:
		var id := str(a[0])
		if str(a[2]) != group:
			group = str(a[2])
			var hl := Kit.label(group.to_upper(), "MenuHeading")
			_list.add_child(hl)
		var row := PanelContainer.new()
		row.theme_type_variation = "MenuRow"
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		row.add_child(h)
		var name_l := Kit.label(str(a[1]))
		name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(name_l)
		if str(a[3]) != "":
			h.add_child(Kit.label(str(a[3]), "MenuTag"))
		for i in Keybinds.SLOTS:
			var b := Kit.button("", _start_capture.bind(id, i), "SlotButton", 200.0)
			b.gui_input.connect(_slot_gui_input.bind(id, i))
			b.tooltip_text = "Click, then press a key or mouse button. Right-click clears."
			h.add_child(b)
			_slots["%s/%d" % [id, i]] = b
			if _first == null:
				_first = b
		var r := Kit.button("↺", Keybinds.reset_action.bind(id), "", 48.0)
		r.tooltip_text = "Back to the default keys"
		h.add_child(r)
		_list.add_child(row)
	_list.add_child(Kit.spacer(6))
	_list.add_child(Kit.label("FIXED FOR NOW", "MenuHeading"))
	for f: Array in Keybinds.FIXED:
		var row := PanelContainer.new()
		row.theme_type_variation = "MenuRow"
		var h := HBoxContainer.new()
		row.add_child(h)
		var name_l := Kit.label(str(f[0]))
		name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(name_l)
		h.add_child(Kit.label(str(f[1]), "MenuDim"))
		_list.add_child(row)
	_refresh()


func _refresh() -> void:
	for key: String in _slots:
		var parts := key.split("/")
		var b: Button = _slots[key]
		if not is_instance_valid(b):
			continue
		var r: Variant = (Keybinds.binds.get(parts[0], [null, null]) as Array)[int(parts[1])]
		b.text = Keybinds.record_text(r) if r != null else "—"
	if not capturing.is_empty():
		var cb: Button = _slots.get("%s/%d" % [capturing[0], capturing[1]])
		if cb:
			cb.text = "Shift + ..." if _shift_held else "press a key..."


func _idle_status() -> void:
	_status.text = "Click a slot, then press a key or mouse button (hold Shift first for a chord). Esc cancels, Delete clears, right-click clears."


func _slot_gui_input(event: InputEvent, id: String, slot: int) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT and capturing.is_empty():
		Keybinds.clear_slot(id, slot)
		_status.text = "Cleared %s, slot %d." % [Keybinds.action_label(id), slot + 1]
		accept_event()


func _start_capture(id: String, slot: int) -> void:
	capturing = [id, slot]
	_capture_frame = Engine.get_process_frames()
	_shift_held = false
	_status.text = "%s, slot %d: press a key or mouse button (Esc cancels, Delete clears)." % [Keybinds.action_label(id), slot + 1]
	_refresh()


func _end_capture(message: String = "") -> void:
	var was := capturing
	capturing = []
	_shift_held = false
	_refresh()
	if message != "":
		_status.text = message
	else:
		_idle_status()
	if not was.is_empty():
		var b: Button = _slots.get("%s/%d" % [was[0], was[1]])
		if b:
			b.grab_focus.call_deferred()


## While capturing, Esc cancels the capture instead of leaving the screen.
func back() -> bool:
	if not capturing.is_empty():
		_end_capture("Cancelled.")
		return true
	return false


func _input(event: InputEvent) -> void:
	if capturing.is_empty() or not is_visible_in_tree():
		return
	if Engine.get_process_frames() - _capture_frame < CAPTURE_GRACE_FRAMES:
		if event is InputEventKey or event is InputEventMouseButton:
			get_viewport().set_input_as_handled()
		return
	if event is InputEventKey:
		var k := event as InputEventKey
		get_viewport().set_input_as_handled()
		if k.echo:
			return
		var code := int(k.physical_keycode) if int(k.physical_keycode) != 0 else int(k.keycode)
		if k.pressed and code == KEY_ESCAPE:
			_end_capture("Cancelled.")
			return
		if k.pressed and code == KEY_DELETE:
			Keybinds.clear_slot(str(capturing[0]), int(capturing[1]))
			_end_capture("Cleared.")
			return
		if code == KEY_SHIFT:
			if k.pressed:
				_shift_held = true
				_refresh()
			elif _shift_held:
				_offer({"t": "key", "code": KEY_SHIFT})   # Shift on its own
			return
		if not k.pressed:
			return
		var r: Dictionary = Keybinds.record_from_event(k)
		if _shift_held and not r.is_empty() and not Keybinds.MODIFIERS.has(int(r["code"])):
			r["s"] = true
		elif r.has("s") and not _shift_held:
			r.erase("s")
		_offer(r)
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		get_viewport().set_input_as_handled()
		_offer(Keybinds.record_from_event(event))
	elif event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed:
		get_viewport().set_input_as_handled()
		_status.text = "Controller buttons get their own column later; keyboard and mouse for now. (Esc cancels.)"


## A key or button was pressed for the slot being captured: refuse it, bind it, or ask about a swap.
func _offer(r: Dictionary) -> void:
	if r.is_empty():
		return
	var action := str(capturing[0])
	var slot := int(capturing[1])
	var why := Keybinds.reserved_reason(r)
	if why != "":
		_status.text = "%s can't be used: %s. Try another (Esc cancels)." % [Keybinds.record_text(r), why]
		_shift_held = false
		_refresh()
		return
	var c: Array = Keybinds.find_conflict(action, slot, r)
	_end_capture()
	if c.is_empty():
		var err := Keybinds.rebind(action, slot, r)
		_status.text = err if err != "" else "%s: %s." % [Keybinds.action_label(action), Keybinds.record_text(r)]
		return
	var other := Keybinds.action_label(str(c[0]))
	stack.call("dialog", "%s is already used" % Keybinds.record_text(r),
		"%s is bound to \"%s\". Swap them (that action gets this slot's old key), or cancel?" % [Keybinds.record_text(r), other],
		[["Swap", func() -> void:
			Keybinds.rebind(action, slot, r, true)
			_status.text = "Swapped: %s is now %s." % [Keybinds.record_text(r), Keybinds.action_label(action)], ""],
		["Cancel", func() -> void: _status.text = "Kept the old keys."]])


func _reset_all() -> void:
	stack.call("dialog", "Reset every key?", "All actions go back to their default keys.",
		[["Reset keys", func() -> void:
			Keybinds.reset_all()
			_status.text = "All keys are back to the defaults.", "DangerButton"], ["Cancel", Callable()]])


## The slot button for an action (tests and screenshots).
func slot_button(id: String, slot: int) -> Button:
	return _slots.get("%s/%d" % [id, slot]) as Button
