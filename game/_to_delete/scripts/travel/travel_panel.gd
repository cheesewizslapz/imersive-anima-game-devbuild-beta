class_name TravelPanel
extends CanvasLayer
## The holotable's travel panel (travel helper, Oct 11, 2026): a navy glass panel on the right of the screen that
## lists every walkable region (AnimaTravelPoints.list_regions()) as a card with its name, alien name and Earth
## match, plus how far it is. Choose one (the hologram globe turns to it), pick it, then confirm to travel.
##
## Keys:        W / S or Up / Down choose, E / Enter / Space pick and confirm, A / D or Left / Right move between
##              the confirm buttons, Esc back (confirm -> list -> closed).
## Mouse:       hover a card to choose it, click to pick; click TRAVEL or BACK.
## Controller:  D-pad or left stick choose, A pick / confirm, B back.
## The panel reads input in _input and marks it handled, so the player, the HUD's Esc menu and the use key stay
## quiet while it is open. Built in code; laid out at 1920x1080 and scaled to the window (TravelStyle).

signal selection_changed(region_id: String)
signal confirmed(region_id: String)
signal cancelled

const PANEL_POS := Vector2(1096.0, 96.0)
const PANEL_SIZE := Vector2(720.0, 0.0)   ## height follows the content
## Tallest the card list gets before it scrolls.
const LIST_MAX_HEIGHT := 560.0

## The region you are in now (its card says YOU ARE HERE and cannot be picked).
var current_region: String = ""
## AnimaTravelPoints.list_regions() as shown, in order.
var regions: Array[Dictionary] = []
var selected: int = -1
## "list", "confirm" or "closing"
var state: String = "list"
## Highlighted confirm button: 0 = TRAVEL, 1 = BACK.
var confirm_choice: int = 0

var _design: Control
var _panel: PanelContainer
var _scroll: ScrollContainer
var _list: VBoxContainer
var _cards: Array[PanelContainer] = []
var _confirm: PanelContainer
var _confirm_name: Label
var _confirm_where: Label
var _confirm_far: Label
var _btn_go: Button
var _btn_back: Button
var _toast: Label
var _stick_y: int = 0
var _stick_x: int = 0
var _tw: Tween


func _init() -> void:
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	for r: Dictionary in AnimaTravelPoints.list_regions():
		regions.append(r)
	_build()
	get_viewport().size_changed.connect(_layout)
	_layout()
	_intro()
	var first := 0
	for i: int in regions.size():
		if str(regions[i]["id"]) != current_region:
			first = i
			break
	select(first)


# --- what the panel does --------------------------------------------------------------------------------------

func select(i: int) -> void:
	if regions.is_empty() or state != "list":
		return
	i = clampi(i, 0, regions.size() - 1)
	if i == selected:
		return
	selected = i
	for k: int in _cards.size():
		_style_card(k)
	if _scroll and selected < _cards.size():
		_scroll.ensure_control_visible(_cards[selected])
	selection_changed.emit(selected_id())


func select_id(region_id: String) -> void:
	for i: int in regions.size():
		if str(regions[i]["id"]) == region_id:
			select(i)
			return


func selected_id() -> String:
	return str(regions[selected]["id"]) if selected >= 0 and selected < regions.size() else ""


func is_confirming() -> bool:
	return state == "confirm"


## Accept: in the list it picks the chosen card, in the confirm box it presses the highlighted button.
func accept() -> void:
	if state == "list":
		pick()
	elif state == "confirm":
		if confirm_choice == 0:
			confirm()
		else:
			back()


func pick() -> void:
	if state != "list" or selected < 0:
		return
	if selected_id() == current_region:
		_say("You are already here. Choose another place.")
		_shake(_cards[selected])
		return
	_open_confirm()


func confirm() -> void:
	if state != "confirm":
		return
	state = "closing"
	confirmed.emit(selected_id())


## Back one step: confirm box -> list -> closed.
func back() -> void:
	if state == "confirm":
		_close_confirm()
	elif state == "list":
		state = "closing"
		cancelled.emit()


## Slides the panel away and frees it.
func close() -> void:
	state = "closing"
	if _tw:
		_tw.kill()
	_tw = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_tw.tween_property(_panel, "position:x", PANEL_POS.x + 90.0, 0.22)
	_tw.tween_property(_design, "modulate:a", 0.0, 0.22)
	_tw.chain().tween_callback(queue_free)


# --- input ----------------------------------------------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if state == "closing":
		return
	if event is InputEventMouse:
		return   # the cards and buttons take the mouse themselves
	var act := _action_of(event)
	if act == "":
		return
	get_viewport().set_input_as_handled()
	press(act)


## One step of input by name: "up", "down", "left", "right", "accept", "back" (tests use this too).
func press(act: String) -> void:
	match act:
		"up":
			if state == "list":
				select(selected - 1)
		"down":
			if state == "list":
				select(selected + 1)
		"left", "right":
			if state == "confirm":
				confirm_choice = 1 - confirm_choice
				_style_buttons()
		"accept":
			accept()
		"back":
			back()


func _action_of(event: InputEvent) -> String:
	if event is InputEventJoypadMotion:
		var m := event as InputEventJoypadMotion
		if m.axis == JOY_AXIS_LEFT_Y:
			var s := 0 if absf(m.axis_value) < 0.35 else (1 if m.axis_value > 0.0 else -1)
			if absf(m.axis_value) > 0.6 and s != _stick_y:
				_stick_y = s
				return "down" if s > 0 else "up"
			if s == 0:
				_stick_y = 0
		elif m.axis == JOY_AXIS_LEFT_X:
			var s := 0 if absf(m.axis_value) < 0.35 else (1 if m.axis_value > 0.0 else -1)
			if absf(m.axis_value) > 0.6 and s != _stick_x:
				_stick_x = s
				return "right" if s > 0 else "left"
			if s == 0:
				_stick_x = 0
		return ""
	if event is InputEventJoypadButton:
		var b := event as InputEventJoypadButton
		if not b.pressed:
			return ""
		match b.button_index:
			JOY_BUTTON_A:
				return "accept"
			JOY_BUTTON_B:
				return "back"
			JOY_BUTTON_DPAD_UP:
				return "up"
			JOY_BUTTON_DPAD_DOWN:
				return "down"
			JOY_BUTTON_DPAD_LEFT:
				return "left"
			JOY_BUTTON_DPAD_RIGHT:
				return "right"
		return ""
	if not event.is_pressed():
		return ""
	if _is(event, ["ui_up", "move_forward"], true):
		return "up"
	if _is(event, ["ui_down", "move_back"], true):
		return "down"
	if _is(event, ["ui_left", "move_left"], false):
		return "left"
	if _is(event, ["ui_right", "move_right"], false):
		return "right"
	if _is(event, ["ui_accept", "use"], false):
		return "accept"
	if _is(event, ["ui_cancel", "menu"], false):
		return "back"
	return ""


func _is(event: InputEvent, actions: Array[String], echo: bool) -> bool:
	for a: String in actions:
		if InputMap.has_action(a) and event.is_action_pressed(a, echo):
			return true
	return false


# --- building it ----------------------------------------------------------------------------------------------

func _build() -> void:
	_design = Control.new()
	_design.name = "Design"
	_design.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_design)

	# a soft dark wash behind the panel so the text reads over a bright jungle
	var wash := TextureRect.new()
	wash.name = "Wash"
	var g := Gradient.new()
	g.set_color(0, Color(TravelStyle.INK, 0.0))
	g.set_color(1, Color(TravelStyle.INK, 0.55))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.width = 256
	gt.height = 4
	wash.texture = gt
	wash.stretch_mode = TextureRect.STRETCH_SCALE
	wash.position = Vector2(860.0, 0.0)
	wash.size = Vector2(1060.0, 1080.0)
	wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_design.add_child(wash)

	_panel = PanelContainer.new()
	_panel.name = "Panel"
	_panel.position = PANEL_POS
	_panel.custom_minimum_size = PANEL_SIZE
	_panel.size = PANEL_SIZE
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var psb := TravelStyle.box(TravelStyle.GLASS, Color(TravelStyle.TEAL, 0.38), 2, [34, 6, 34, 6], 0.0, 0.0)
	psb.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	psb.shadow_size = 18
	psb.content_margin_left = 40.0
	psb.content_margin_right = 40.0
	psb.content_margin_top = 34.0
	psb.content_margin_bottom = 30.0
	_panel.add_theme_stylebox_override("panel", psb)
	_design.add_child(_panel)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(col)

	var over := TravelStyle.label("HOLOTABLE", 22, TravelStyle.TEAL, 0.5, 0.0, 9)
	col.add_child(over)
	var title := TravelStyle.label("PLANET TRAVEL", 68, TravelStyle.PAPER, 1.1, 0.18, 2, 14)
	col.add_child(title)
	var bar := TextureRect.new()
	bar.texture = TravelStyle.accent_gradient()
	bar.stretch_mode = TextureRect.STRETCH_SCALE
	bar.custom_minimum_size = Vector2(190.0, 7.0)
	bar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(bar)
	var sub := TravelStyle.label("Choose a place on the planet. The portal opens at its arrival point.", 22, TravelStyle.MUTED, 0.1)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.custom_minimum_size = Vector2(620.0, 0.0)
	col.add_child(sub)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0.0, 14.0)
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(gap)

	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.custom_minimum_size = Vector2(640.0, minf(float(regions.size()) * 166.0 + 8.0, LIST_MAX_HEIGHT))
	col.add_child(_scroll)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 16)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_list)
	for i: int in regions.size():
		var card := _make_card(i)
		_list.add_child(card)
		_cards.append(card)

	_toast = TravelStyle.label("", 22, TravelStyle.VIOLET.lightened(0.4), 0.3, 0.1)
	_toast.modulate.a = 0.0
	col.add_child(_toast)
	var keys := TravelStyle.label("W / S or Up / Down  choose     E or Enter  pick     Esc  back", 19, TravelStyle.MUTED, 0.1)
	col.add_child(keys)
	var pad := TravelStyle.label("Controller:  D-pad or stick  choose     A  pick     B  back", 19, Color(TravelStyle.MUTED, 0.75), 0.1)
	col.add_child(pad)

	_build_confirm()


func _make_card(i: int) -> PanelContainer:
	var r: Dictionary = regions[i]
	var rid := str(r["id"])
	var here := rid == current_region
	var card := PanelContainer.new()
	card.name = "Card_" + rid
	card.custom_minimum_size = Vector2(630.0, 150.0)
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	card.mouse_entered.connect(func() -> void:
		if state == "list":
			select(i))
	card.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and (e as InputEventMouseButton).pressed and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			if state == "list":
				select(i)
				pick())
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(row)
	var num := TravelStyle.label("%02d" % (i + 1), 56, TravelStyle.VIOLET, 1.0, 0.16, 0, 12)
	num.name = "Num"
	num.custom_minimum_size = Vector2(76.0, 0.0)
	num.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	num.size_flags_vertical = Control.SIZE_FILL
	row.add_child(num)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 2)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(words)
	words.add_child(TravelStyle.label(str(r.get("name", rid)).to_upper(), 40, TravelStyle.PAPER, 0.9, 0.12, 1, 9))
	var alien := TravelStyle.label(str(r.get("alien_name", "")), 21, TravelStyle.VIOLET.lightened(0.42), 0.25, 0.06)
	alien.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	alien.custom_minimum_size = Vector2(330.0, 0.0)
	words.add_child(alien)
	words.add_child(TravelStyle.label("Earth match: " + str(r.get("earth_analogue", "-")), 19, TravelStyle.MUTED, 0.1))
	var side := VBoxContainer.new()
	side.alignment = BoxContainer.ALIGNMENT_CENTER
	side.custom_minimum_size = Vector2(150.0, 0.0)
	side.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(side)
	var chip := PanelContainer.new()
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.size_flags_horizontal = Control.SIZE_SHRINK_END
	var chip_text := ""
	if here:
		chip.add_theme_stylebox_override("panel", TravelStyle.box(TravelStyle.TEAL, Color(0, 0, 0, 0), 0, [6, 6, 6, 6], -0.25, 8.0))
		chip_text = "YOU ARE HERE"
	else:
		chip.add_theme_stylebox_override("panel", TravelStyle.box(Color(TravelStyle.VIOLET, 0.22), Color(TravelStyle.VIOLET, 0.7), 2, [6, 6, 6, 6], -0.25, 8.0))
		chip_text = "%s KM" % _thousands(AnimaTravel.distance_km(current_region, rid)) if current_region != "" else "DESTINATION"
	var chip_label := TravelStyle.label(chip_text, 18, TravelStyle.INK if here else TravelStyle.PAPER, 0.8, 0.0, 2)
	chip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	chip.add_child(chip_label)
	side.add_child(chip)
	var ll := TravelStyle.label(AnimaTravel.lat_lon_text(rid), 16, Color(TravelStyle.MUTED, 0.8), 0.0)
	ll.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	side.add_child(ll)
	card.set_meta(&"here", here)
	_style_card_node(card, false, here)
	return card


func _build_confirm() -> void:
	_confirm = PanelContainer.new()
	_confirm.name = "Confirm"
	_confirm.position = Vector2(PANEL_POS.x - 30.0, 480.0)
	_confirm.custom_minimum_size = Vector2(PANEL_SIZE.x + 20.0, 0.0)
	_confirm.mouse_filter = Control.MOUSE_FILTER_STOP
	var sb := TravelStyle.box(Color(0.05, 0.035, 0.12, 0.97), TravelStyle.VIOLET, 3, [30, 6, 30, 6], 0.0, 0.0)
	sb.shadow_color = Color(TravelStyle.VIOLET, 0.35)
	sb.shadow_size = 22
	sb.content_margin_left = 44.0
	sb.content_margin_right = 44.0
	sb.content_margin_top = 30.0
	sb.content_margin_bottom = 30.0
	_confirm.add_theme_stylebox_override("panel", sb)
	_confirm.visible = false
	_design.add_child(_confirm)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_confirm.add_child(col)
	col.add_child(TravelStyle.label("OPEN A PORTAL TO", 22, TravelStyle.TEAL, 0.5, 0.0, 8))
	_confirm_name = TravelStyle.label("", 76, TravelStyle.PAPER, 1.1, 0.18, 2, 16)
	col.add_child(_confirm_name)
	_confirm_where = TravelStyle.label("", 22, Color(TravelStyle.PAPER, 0.85), 0.15)
	_confirm_where.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_confirm_where.custom_minimum_size = Vector2(640.0, 0.0)
	col.add_child(_confirm_where)
	_confirm_far = TravelStyle.label("", 20, TravelStyle.MUTED, 0.1)
	col.add_child(_confirm_far)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0.0, 10.0)
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(gap)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	col.add_child(row)
	_btn_go = _button("TRAVEL")
	_btn_go.pressed.connect(confirm)
	_btn_go.mouse_entered.connect(func() -> void:
		confirm_choice = 0
		_style_buttons())
	row.add_child(_btn_go)
	_btn_back = _button("BACK")
	_btn_back.pressed.connect(back)
	_btn_back.mouse_entered.connect(func() -> void:
		confirm_choice = 1
		_style_buttons())
	row.add_child(_btn_back)
	col.add_child(TravelStyle.label("E / Enter / A  travel      Esc / B  back", 18, TravelStyle.MUTED, 0.1))


func _button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(250.0, 66.0)
	b.add_theme_font_override("font", TravelStyle.font(1.0, 0.14, 3))
	b.add_theme_font_size_override("font_size", 30)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return b


# --- looks ----------------------------------------------------------------------------------------------------

func _style_card(k: int) -> void:
	_style_card_node(_cards[k], k == selected, bool(_cards[k].get_meta(&"here", false)))


func _style_card_node(card: PanelContainer, on: bool, here: bool) -> void:
	var bg := Color(0.09, 0.14, 0.27, 0.96) if on else Color(0.06, 0.08, 0.16, 0.82)
	var border := TravelStyle.TEAL if on else Color(1.0, 1.0, 1.0, 0.10)
	var sb := TravelStyle.box(bg, border, 3 if on else 2, [22, 4, 22, 4], -0.06, 0.0)
	sb.content_margin_left = 26.0
	sb.content_margin_right = 26.0
	sb.content_margin_top = 16.0
	sb.content_margin_bottom = 16.0
	if on:
		sb.shadow_color = Color(TravelStyle.TEAL, 0.32)
		sb.shadow_size = 16
	card.add_theme_stylebox_override("panel", sb)
	card.modulate = Color(1, 1, 1, 0.62 if (here and not on) else 1.0)
	var num := card.find_child("Num", true, false) as Label
	if num:
		num.add_theme_color_override("font_color", TravelStyle.TEAL if on else TravelStyle.VIOLET)


func _style_buttons() -> void:
	for k: int in 2:
		var b := _btn_go if k == 0 else _btn_back
		var on := k == confirm_choice
		var main := TravelStyle.TEAL if k == 0 else TravelStyle.VIOLET
		var normal := TravelStyle.box(main if on else Color(main, 0.12), main, 3, [18, 4, 18, 4], -0.2, 10.0)
		if on:
			normal.shadow_color = Color(main, 0.45)
			normal.shadow_size = 14
		for st: String in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(st, normal)
		var txt := TravelStyle.INK if on else TravelStyle.PAPER
		for c: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(c, txt)


func _open_confirm() -> void:
	state = "confirm"
	confirm_choice = 0
	_style_buttons()
	var r: Dictionary = regions[selected]
	var rid := str(r["id"])
	_confirm_name.text = str(r.get("name", rid)).to_upper()
	var arr: Dictionary = r.get("arrival", {})
	var note := str(arr.get("note", ""))
	_confirm_where.text = ("You arrive at the " + note + ".") if note != "" else "You arrive at its arrival point."
	if rid == "hub":
		_confirm_where.text = "Home: you arrive at the " + (note if note != "" else "clearing") + "."
	var far := AnimaTravel.lat_lon_text(rid)
	if current_region != "":
		far = "%s km away  ·  %s" % [_thousands(AnimaTravel.distance_km(current_region, rid)), far]
	_confirm_far.text = far
	# over the lower part of the panel, inside the screen
	var h := _confirm.get_combined_minimum_size().y
	_confirm.reset_size()
	_confirm.position = Vector2(PANEL_POS.x - 30.0, clampf(_panel.position.y + _panel.size.y - h + 30.0, 60.0, TravelStyle.REF_SIZE.y - h - 36.0))
	_confirm.visible = true
	_confirm.pivot_offset = Vector2(PANEL_SIZE.x * 0.5, 120.0)
	_confirm.scale = Vector2(0.92, 0.92)
	_confirm.modulate.a = 0.0
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_confirm, "scale", Vector2.ONE, 0.24)
	tw.tween_property(_confirm, "modulate:a", 1.0, 0.16)
	tw.tween_property(_panel, "modulate", Color(0.62, 0.62, 0.7, 1.0), 0.2)


func _close_confirm() -> void:
	state = "list"
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_confirm, "modulate:a", 0.0, 0.14)
	tw.tween_property(_panel, "modulate", Color.WHITE, 0.18)
	tw.chain().tween_callback(func() -> void:
		if state != "confirm":
			_confirm.visible = false)


func _intro() -> void:
	_panel.position.x = PANEL_POS.x + 90.0
	_design.modulate.a = 0.0
	_tw = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tw.tween_property(_panel, "position:x", PANEL_POS.x, 0.38)
	_tw.tween_property(_design, "modulate:a", 1.0, 0.25)
	for k: int in _cards.size():
		var c := _cards[k]
		c.modulate.a = 0.0
		_tw.tween_property(c, "modulate:a", 0.62 if bool(c.get_meta(&"here", false)) and k != selected else 1.0, 0.25).set_delay(0.12 + 0.07 * k)


func _say(text: String) -> void:
	_toast.text = text
	_toast.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(1.6)
	tw.tween_property(_toast, "modulate:a", 0.0, 0.5)


func _shake(c: Control) -> void:
	var tw := create_tween()
	var x := c.position.x
	for k: int in 4:
		tw.tween_property(c, "position:x", x + (10.0 if k % 2 == 0 else -10.0), 0.04)
	tw.tween_property(c, "position:x", x, 0.04)


func _layout() -> void:
	if _design:
		TravelStyle.fit(_design, get_viewport().get_visible_rect().size)


static func _thousands(v: float) -> String:
	var s := str(int(round(v)))
	var out := ""
	var n := 0
	for i: int in range(s.length() - 1, -1, -1):
		out = s[i] + out
		n += 1
		if n % 3 == 0 and i > 0:
			out = "," + out
	return out
