extends Control
## The Settings screen (menus_v1, Oct 11, 2026): one tab per registry category, one row per setting, all built from
## SettingsRegistry.defs (nothing here knows a particular setting). Most options apply live as you change them; the
## risky ones ("confirm": window mode, window size, UI scale) wait for Apply, then a "keep these settings?" box counts
## down 15 s and reverts by itself. Reset tab / Reset all go back to the defaults. Options nothing uses yet say so.
## Keyboard and gamepad: arrows / stick move, left / right change a slider or list, Enter / A presses, PageUp /
## PageDown or the shoulder buttons switch tabs, Esc / B goes back (unapplied display changes are dropped).

const Kit := preload("res://scripts/ui/ui_kit.gd")
const KEEP_SECONDS := 15.0
const PANEL_SIZE := Vector2(1120, 780)

var stack: Node
## The tab shown now (a registry category id).
var tab: String = "display"
## Confirm-type options changed but not applied yet: id -> value.
var pending: Dictionary = {}

var _tabs: Dictionary = {}
var _rows_box: VBoxContainer
var _scroll: ScrollContainer
var _controls: Dictionary = {}
var _buttons: Dictionary = {}                    ## SaveMirror method -> its button row (tests)
var _value_labels: Dictionary = {}
var _tags: Dictionary = {}
var _desc: Label
var _apply: Button
var _first: Control
var _panel: PanelContainer
var _syncing: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var parts := Kit.centred_panel(PANEL_SIZE)
	add_child(parts[0])
	var box: VBoxContainer = parts[1]
	_panel = parts[2]
	box.add_child(Kit.label("SETTINGS", "MenuTitle"))
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 6)
	for c: Array in SettingsRegistry.CATEGORIES:
		var b := Kit.button(str(c[1]), _show_tab.bind(str(c[0])), "TabButton", 160.0)
		b.toggle_mode = true
		tabs.add_child(b)
		_tabs[c[0]] = b
	box.add_child(tabs)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	_scroll.custom_minimum_size.y = 200   # the panel's own height (fitted to the window) gives it the rest
	box.add_child(_scroll)
	_rows_box = VBoxContainer.new()
	_rows_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows_box.add_theme_constant_override("separation", 6)
	_scroll.add_child(_rows_box)
	_desc = Kit.label("", "MenuDim", true)
	_desc.custom_minimum_size = Vector2(0, 50)
	box.add_child(_desc)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 10)
	foot.add_child(Kit.button("Reset tab", _reset_tab))
	foot.add_child(Kit.button("Reset all", _reset_all, "DangerButton"))
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(gap)
	_apply = Kit.button("Apply", _apply_pending, "", 140.0)
	_apply.disabled = true
	foot.add_child(_apply)
	foot.add_child(Kit.button("Back", func() -> void: stack.call("back"), "", 140.0))
	box.add_child(foot)
	SettingsRegistry.setting_changed.connect(_on_setting_changed)
	get_viewport().size_changed.connect(_fit)
	_fit.call_deferred()
	_show_tab(tab)


func _fit() -> void:
	if is_instance_valid(_panel):
		Kit.fit_panel(_panel, PANEL_SIZE)


func first_focus() -> Control:
	return _first if _first else _tabs.get(tab) as Control


## Esc / B: unapplied display changes are dropped, then the stack goes back.
func back() -> bool:
	pending.clear()
	return false


func _show_tab(cat: String) -> void:
	tab = cat
	for c: String in _tabs:
		(_tabs[c] as Button).set_pressed_no_signal(c == cat)
	_build_rows()
	if _first:
		_first.grab_focus.call_deferred()


func _build_rows() -> void:
	for c: Node in _rows_box.get_children():
		_rows_box.remove_child(c)
		c.queue_free()
	_controls.clear()
	_buttons.clear()
	_value_labels.clear()
	_tags.clear()
	_first = null
	for d: Dictionary in SettingsRegistry.defs_in(tab):
		var id := str(d["id"])
		var row := PanelContainer.new()
		row.theme_type_variation = "MenuRow"
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 14)
		row.add_child(h)
		var name_l := Kit.label(str(d["label"]))
		name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(name_l)
		var tag := Kit.label("" if bool(d["wired"]) else "not used yet", "MenuTag")
		h.add_child(tag)
		_tags[id] = tag
		var ctl := _make_control(d, h)
		ctl.focus_entered.connect(_describe.bind(d))
		ctl.mouse_entered.connect(_describe.bind(d))
		ctl.tooltip_text = str(d["desc"])
		_controls[id] = ctl
		_rows_box.add_child(row)
		if _first == null:
			_first = ctl
	for bd: Array in SettingsRegistry.BUTTONS.get(tab, []):
		var brow := PanelContainer.new()
		brow.theme_type_variation = "MenuRow"
		var bh := HBoxContainer.new()
		brow.add_child(bh)
		var gap := Control.new()
		gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bh.add_child(gap)
		var bb := Kit.button(str(bd[0]), _press_button.bind(str(bd[1])), "", 320.0)
		bb.tooltip_text = str(bd[2])
		bb.mouse_entered.connect(func() -> void: _desc.text = str(bd[2]))
		bb.focus_entered.connect(func() -> void: _desc.text = str(bd[2]))
		bh.add_child(bb)
		_buttons[str(bd[1])] = bb
		_rows_box.add_child(brow)
		if _first == null:
			_first = bb
	if _first:
		for b: Variant in _tabs.values():
			(b as Control).focus_neighbor_bottom = (b as Control).get_path_to(_first)
		_first.focus_neighbor_top = _first.get_path_to(_tabs[tab] as Control)
	_describe({})


## A button row (SettingsRegistry.BUTTONS): calls the SaveMirror method; a text it returns is the reason it could not.
func _press_button(method: String) -> void:
	var sm := get_node_or_null(^"/root/SaveMirror")
	if sm == null or not sm.has_method(method):
		return
	var why: Variant = sm.call(method)
	if why is String and why != "":
		_desc.text = why


func _make_control(d: Dictionary, row: HBoxContainer) -> Control:
	var id := str(d["id"])
	var v: Variant = pending.get(id, SettingsRegistry.get_value(id))
	match str(d["type"]):
		"toggle":
			var cb := CheckButton.new()
			cb.button_pressed = bool(v)
			cb.focus_mode = Control.FOCUS_ALL
			cb.toggled.connect(func(on: bool) -> void: _changed(id, on))
			row.add_child(cb)
			return cb
		"slider":
			var sl := HSlider.new()
			sl.min_value = float(d["min"])
			sl.max_value = float(d["max"])
			sl.step = float(d["step"])
			sl.value = float(v)
			sl.custom_minimum_size = Vector2(320, 28)
			sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			sl.focus_mode = Control.FOCUS_ALL
			var vl := Kit.label(SettingsRegistry.format_value(id, v), "MenuValue")
			vl.custom_minimum_size.x = 86
			vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			_value_labels[id] = vl
			sl.value_changed.connect(func(x: float) -> void:
				vl.text = SettingsRegistry.format_value(id, x)
				_changed(id, x))
			row.add_child(sl)
			row.add_child(vl)
			return sl
	var ob := OptionButton.new()
	ob.custom_minimum_size.x = 320
	ob.focus_mode = Control.FOCUS_ALL
	var opts: Array = d.get("options", [])
	for i in opts.size():
		ob.add_item(str((opts[i] as Array)[1]), i)
		ob.set_item_metadata(i, (opts[i] as Array)[0])
		if _same(opts[i][0], v):
			ob.select(i)
	ob.item_selected.connect(func(i: int) -> void: _changed(id, ob.get_item_metadata(i)))
	row.add_child(ob)
	return ob


func _same(a: Variant, b: Variant) -> bool:
	if (a is float or a is int) and (b is float or b is int):
		return absf(float(a) - float(b)) < 0.0001
	return str(a) == str(b)


func _changed(id: String, v: Variant) -> void:
	if _syncing:
		return
	var d := SettingsRegistry.get_def(id)
	if bool(d.get("confirm", false)):
		pending[id] = v
		(_tags[id] as Label).text = "press Apply"
		_apply.disabled = false
		return
	SettingsRegistry.set_value(id, v)


## Keeps the rows in step when values change elsewhere (a preset writes its members, Reset, a revert).
func _on_setting_changed(id: String, v: Variant) -> void:
	if not _controls.has(id) or pending.has(id):
		return
	var c: Control = _controls[id]
	if not is_instance_valid(c):
		return
	_syncing = true
	if c is CheckButton:
		(c as CheckButton).set_pressed_no_signal(bool(v))
	elif c is HSlider:
		(c as HSlider).set_value_no_signal(float(v))
		if _value_labels.has(id):
			(_value_labels[id] as Label).text = SettingsRegistry.format_value(id, v)
	elif c is OptionButton:
		var ob := c as OptionButton
		for i in ob.item_count:
			if _same(ob.get_item_metadata(i), v):
				ob.select(i)
	_syncing = false


func _describe(d: Dictionary) -> void:
	if d.is_empty():
		_desc.text = "Changes apply as you make them, except the ones marked \"press Apply\". Saved to settings.cfg, never inside a save."
		return
	var t := str(d["desc"])
	if bool(d["confirm"]):
		t += ("  " if t != "" else "") + "Needs Apply: you then have %d s to keep it, or it goes back by itself." % int(KEEP_SECONDS)
	if not bool(d["wired"]):
		t += "  (Stored now; nothing in the game uses it yet.)"
	_desc.text = "%s: %s" % [d["label"], t] if t != "" else str(d["label"])


func _apply_pending() -> void:
	if pending.is_empty():
		return
	var old := {}
	for id: String in pending:
		old[id] = SettingsRegistry.get_value(id)
	var chosen := pending.duplicate()
	pending.clear()
	for id: String in chosen:
		SettingsRegistry.set_value(id, chosen[id])
		if _tags.has(id):
			(_tags[id] as Label).text = ""
	_apply.disabled = true
	stack.call("dialog", "Keep these settings?", "The new display settings are on. Keep them?",
		[["Keep", Callable()], ["Revert", _revert.bind(old)]], KEEP_SECONDS, _revert.bind(old))


func _revert(old: Dictionary) -> void:
	for id: String in old:
		SettingsRegistry.set_value(id, old[id])
	if is_inside_tree():
		_build_rows()


func _reset_tab() -> void:
	pending.clear()
	_apply.disabled = true
	SettingsRegistry.reset_category(tab)
	_build_rows()
	if _first:
		_first.grab_focus.call_deferred()


func _reset_all() -> void:
	stack.call("dialog", "Reset every setting?", "All tabs go back to their defaults. Your keys stay (Controls has its own reset).",
		[["Reset all", func() -> void:
			pending.clear()
			_apply.disabled = true
			SettingsRegistry.reset_all()
			_build_rows(), "DangerButton"], ["Cancel", Callable()]])


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var step := 0
	if event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed:
		var jb := (event as InputEventJoypadButton).button_index
		step = -1 if jb == JOY_BUTTON_LEFT_SHOULDER else (1 if jb == JOY_BUTTON_RIGHT_SHOULDER else 0)
	elif event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		var k := (event as InputEventKey).keycode
		step = -1 if k == KEY_PAGEUP else (1 if k == KEY_PAGEDOWN else 0)
	if step == 0:
		return
	var ids: Array[String] = []
	for c: Array in SettingsRegistry.CATEGORIES:
		ids.append(str(c[0]))
	_show_tab(ids[(ids.find(tab) + step + ids.size()) % ids.size()])
	get_viewport().set_input_as_handled()


## Shows a tab and returns the row control for an option (tests and screenshots).
func control_for(id: String) -> Control:
	var d := SettingsRegistry.get_def(id)
	if d.is_empty():
		return null
	if str(d["category"]) != tab:
		_show_tab(str(d["category"]))
	return _controls.get(id) as Control
