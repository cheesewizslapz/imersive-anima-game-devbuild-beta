extends Node
## The Character screen's Skills tab (skills helper, Oct 12, 2026), look B after Tyler's concept skills_tab_B_2.png:
## the character stands on the left in the live world, a gold-framed parchment board on the right holds a 3x3 grid of
## skill cards (Tyler's painted icon, the name, a diamond badge with the level, a thin red progress bar) and a red
## Total Level plaque. Hover or focus a card for its XP and the XP to the next level. Under the grid: the combat style
## (accurate / aggressive / defensive: which skill melee XP goes to), the Skill book button and "Abilities & bars".
## The Abilities & bars page lists every adventure ability (unlocked ones bright and draggable, locked ones greyed
## with their level) and the 3 bar sets: rename a set, drag an ability onto a slot, right-click a slot to clear it.
## Only asks AdventureSkills (the owner of the data).

const Style := preload("res://scripts/character/character_screen_style.gd")
const KitFrame := preload("res://scripts/character/kit_frame.gd")
const SLOT := preload("res://scripts/skills/ability_slot.gd")
const CARD := Vector2(196, 186)

var screen: Control
var ads: Node
var board: PanelContainer
var page: String = "skills"           ## skills, abilities
var cards: Dictionary = {}            ## skill id -> {card, badge, bar, name}
var total_label: Label
var detail: Label
var style_buttons: Dictionary = {}
var _skills_page: VBoxContainer
var _abil_page: VBoxContainer
var _abil_list: GridContainer
var _set_rows: Array = []


func setup(s: Control) -> void:
	screen = s
	ads = get_node(^"/root/AdventureSkills")
	board = PanelContainer.new()
	board.name = "SkillsBoard"
	board.theme_type_variation = "CharBoard"
	board.anchor_left = 1.0
	board.anchor_right = 1.0
	board.anchor_bottom = 1.0
	board.offset_left = -780.0
	board.offset_top = 104.0
	board.offset_right = -30.0
	board.offset_bottom = -110.0   # clear of the screen's Play button
	board.visible = false
	var panels := screen.get_node_or_null(^"Panels")
	(panels if panels else screen).add_child(board)
	var stack := VBoxContainer.new()
	board.add_child(stack)
	_skills_page = VBoxContainer.new()
	_skills_page.add_theme_constant_override("separation", 10)
	stack.add_child(_skills_page)
	_abil_page = VBoxContainer.new()
	_abil_page.add_theme_constant_override("separation", 8)
	_abil_page.visible = false
	stack.add_child(_abil_page)
	_build_skills_page()
	_build_abilities_page()
	ads.connect("data_changed", func(_u: String) -> void:
		if board.visible:
			refresh())
	ads.connect("bars_changed", func(_u: String) -> void:
		if board.visible:
			refresh())


func show_tab(on: bool) -> void:
	board.visible = on
	if on:
		refresh()


# --- the skills page ----------------------------------------------------------------------------------------------------

func _build_skills_page() -> void:
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	_skills_page.add_child(grid)
	for sid: String in ads.get("skill_ids"):
		grid.add_child(_skill_card(sid))
	detail = Label.new()
	detail.theme_type_variation = "CharDim"
	detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detail.custom_minimum_size.y = 26
	detail.text = "Hover a skill for its XP"
	_skills_page.add_child(detail)
	var plaque := PanelContainer.new()
	plaque.name = "TotalPlaque"
	var red := Style._kit("tab_selected", [22, 12, 22, 12], [40, 6, 40, 8])
	plaque.add_theme_stylebox_override("panel", red)
	plaque.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	plaque.custom_minimum_size = Vector2(300, 0)
	total_label = Label.new()
	total_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	total_label.add_theme_color_override("font_color", Style.CREAM)
	total_label.add_theme_font_size_override("font_size", 24)
	plaque.add_child(total_label)
	_skills_page.add_child(plaque)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	_skills_page.add_child(row)
	var sl := Label.new()
	sl.text = "Combat style:"
	sl.theme_type_variation = "CharDim"
	row.add_child(sl)
	var names: Dictionary = (ads.get("data") as Dictionary).get("combat_style_names", {})
	for st: String in (ads.get("data") as Dictionary).get("combat_styles", {}):
		var b := Button.new()
		b.name = "style_" + st
		b.text = str(names.get(st, st.capitalize()))
		b.toggle_mode = true
		b.theme_type_variation = "CharTab"
		b.focus_mode = Control.FOCUS_ALL
		b.tooltip_text = "Melee XP goes to %s" % str(ads.call("skill_label", str((ads.get("data") as Dictionary)["combat_styles"][st])))
		b.pressed.connect(func() -> void:
			ads.call("set_style", st)
			refresh())
		row.add_child(b)
		style_buttons[st] = b
	var row2 := HBoxContainer.new()
	row2.alignment = BoxContainer.ALIGNMENT_CENTER
	row2.add_theme_constant_override("separation", 10)
	_skills_page.add_child(row2)
	var book := Button.new()
	book.name = "BookButton"
	book.text = "Skill book (%s)" % _key("skill_book")
	book.theme_type_variation = "CharTab"
	book.pressed.connect(func() -> void: open_book(""))
	row2.add_child(book)
	var ab := Button.new()
	ab.name = "AbilitiesButton"
	ab.text = "Abilities & bars"
	ab.theme_type_variation = "CharTab"
	ab.pressed.connect(func() -> void: set_page("abilities"))
	row2.add_child(ab)


func _skill_card(sid: String) -> Control:
	var card := Button.new()
	card.name = "card_" + sid
	card.custom_minimum_size = CARD
	card.focus_mode = Control.FOCUS_ALL
	card.theme_type_variation = "CharSlot"
	card.pressed.connect(func() -> void: open_book("", sid))
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 10
	box.offset_right = -10
	box.offset_top = 10
	box.offset_bottom = -8
	box.add_theme_constant_override("separation", 2)
	card.add_child(box)
	var pic := TextureRect.new()
	pic.texture = ads.call("skill_icon", sid)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.custom_minimum_size = Vector2(0, 104)
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pic.clip_contents = true
	box.add_child(pic)
	var nm := Label.new()
	nm.text = str(ads.call("skill_label", sid))
	nm.theme_type_variation = "CharCardName"
	nm.add_theme_font_size_override("font_size", 18)
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(nm)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)
	var badge := _Diamond.new()
	badge.custom_minimum_size = Vector2(42, 42)
	row.add_child(badge)
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 10)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.max_value = 1.0
	bar.step = 0.001
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := StyleBoxFlat.new()
	bg.bg_color = Style.BAR_BG
	bg.set_corner_radius_all(4)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Style.BAR_FILL
	fill.set_corner_radius_all(4)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)
	row.add_child(bar)
	card.mouse_entered.connect(_show_detail.bind(sid))
	card.focus_entered.connect(_show_detail.bind(sid))
	cards[sid] = {"card": card, "badge": badge, "bar": bar}
	return card


func _show_detail(sid: String) -> void:
	detail.text = xp_text(sid)


func xp_text(sid: String) -> String:
	var lv := int(ads.call("level", sid))
	var x := float(ads.call("xp", sid))
	if lv >= int(ads.call("max_level")):
		return "%s  level %d   %s XP (top level)" % [str(ads.call("skill_label", sid)), lv, _num(x)]
	return "%s  level %d   %s XP   %s to level %d" % [str(ads.call("skill_label", sid)), lv, _num(x), _num(float(ads.call("xp_to_next", sid))), lv + 1]


static func _num(v: float) -> String:
	var s := str(int(floor(v)))
	var out := ""
	while s.length() > 3:
		out = "," + s.right(3) + out
		s = s.left(s.length() - 3)
	return s + out


func refresh() -> void:
	for sid: String in cards:
		var c: Dictionary = cards[sid]
		(c["badge"] as Control).set("value", int(ads.call("level", sid)))
		(c["badge"] as Control).queue_redraw()
		(c["bar"] as ProgressBar).value = float(ads.call("progress", sid))
		(c["card"] as Control).tooltip_text = xp_text(sid)
	total_label.text = "Total Level   %d" % int(ads.call("total_level"))
	var st := str(ads.call("style"))
	for k: String in style_buttons:
		(style_buttons[k] as Button).set_pressed_no_signal(k == st)
	if _abil_page.visible:
		_refresh_abilities()


func set_page(p: String) -> void:
	page = p
	_skills_page.visible = p == "skills"
	_abil_page.visible = p == "abilities"
	refresh()


func open_book(ability_id: String, skill_id: String = "") -> void:
	var pl := get_tree().get_first_node_in_group(&"player")
	var sk := pl.get_node_or_null(^"skills") if pl else null
	if sk:
		sk.call("open_book", ability_id, skill_id)


func _key(action: String) -> String:
	var kb := get_node_or_null(^"/root/Keybinds")
	return str(kb.call("key_text", action)) if kb else ""


# --- the abilities & bars page ---------------------------------------------------------------------------------------------

func _build_abilities_page() -> void:
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	_abil_page.add_child(top)
	var back := Button.new()
	back.name = "BackToSkills"
	back.text = "Skills"
	back.theme_type_variation = "CharTab"
	back.pressed.connect(func() -> void: set_page("skills"))
	top.add_child(back)
	var t := Label.new()
	t.text = "Abilities: drag one onto a bar slot"
	t.theme_type_variation = "CharHeading"
	top.add_child(t)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 300)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_abil_page.add_child(scroll)
	_abil_list = GridContainer.new()
	_abil_list.columns = 2
	_abil_list.add_theme_constant_override("h_separation", 10)
	_abil_list.add_theme_constant_override("v_separation", 6)
	scroll.add_child(_abil_list)
	for a: Dictionary in ads.call("ability_list"):
		_abil_list.add_child(_ability_row(str(a["id"])))
	var h := Label.new()
	h.text = "Bar sets (%s / %s / %s switch; right-click a slot to clear it)" % [_key("bar_set_1"), _key("bar_set_2"), _key("bar_set_3")]
	h.theme_type_variation = "CharDim"
	_abil_page.add_child(h)
	for i: int in 3:
		var row := VBoxContainer.new()
		row.add_theme_constant_override("separation", 2)
		var nameline := HBoxContainer.new()
		var edit := LineEdit.new()
		edit.name = "set_name_%d" % i
		edit.custom_minimum_size = Vector2(220, 0)
		edit.max_length = 16
		edit.text_submitted.connect(func(txt: String) -> void: ads.call("rename_set", i, txt))
		edit.focus_exited.connect(func() -> void: ads.call("rename_set", i, edit.text))
		nameline.add_child(edit)
		var use := Button.new()
		use.text = "Use this set"
		use.theme_type_variation = "CharTab"
		use.toggle_mode = true
		use.pressed.connect(func() -> void: ads.call("switch_set", i))
		nameline.add_child(use)
		row.add_child(nameline)
		var slots := HBoxContainer.new()
		slots.add_theme_constant_override("separation", 4)
		var list: Array = []
		for j: int in 10:
			var s: Control = SLOT.new()
			s.set("index", j)
			s.set("size_px", 52.0)
			s.set("key_text", _key("skill_%d" % (j + 1)))
			s.connect("dropped", func(idx: int, id: String) -> void:
				if not bool(ads.call("set_slot", i, idx, {"kind": "ability", "id": id})):
					_hint("Locked: reach its level first"))
			s.connect("cleared", func(idx: int) -> void: ads.call("set_slot", i, idx, null))
			slots.add_child(s)
			list.append(s)
		row.add_child(slots)
		_abil_page.add_child(row)
		_set_rows.append({"edit": edit, "use": use, "slots": list})


func _ability_row(id: String) -> Control:
	var a: Dictionary = ads.call("ability", id)
	var row := _DragRow.new()
	row.name = "ability_" + id
	row.ability_id = id
	row.custom_minimum_size = Vector2(320, 52)
	var rs := StyleBoxFlat.new()   # a light parchment row (dark ink reads on it)
	rs.bg_color = Style.ROW_BG
	rs.border_color = Style.GOLD_B
	rs.set_border_width_all(1)
	rs.set_corner_radius_all(6)
	rs.set_content_margin_all(4)
	row.add_theme_stylebox_override("panel", rs)
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 8)
	row.add_child(h)
	var ic := TextureRect.new()
	ic.texture = ads.call("ability_icon", id)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.custom_minimum_size = Vector2(46, 46)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(ic)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 0)
	h.add_child(v)
	var nm := Label.new()
	nm.text = str(a.get("name", id))
	nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(nm)
	var sub := Label.new()
	sub.name = "sub"
	sub.theme_type_variation = "CharDim"
	sub.add_theme_font_size_override("font_size", 14)
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(sub)
	return row


func _refresh_abilities() -> void:
	for row: Node in _abil_list.get_children():
		var id := str(row.get("ability_id"))
		var a: Dictionary = ads.call("ability", id)
		var unlocked := bool(ads.call("is_unlocked", id))
		var usable := bool(ads.call("is_usable_kind", id))
		row.set("draggable", unlocked and usable)
		(row as Control).modulate = Color(1, 1, 1, 1) if unlocked and usable else Color(0.55, 0.55, 0.55, 0.75)
		var sub := row.find_child("sub", true, false) as Label
		if sub:
			var sk := str(ads.call("skill_label", str(a.get("skill", ""))))
			sub.text = ("%s, level %d" % [sk, int(a.get("unlock_level", 1))]) if unlocked and usable else \
				("Unlocks at %s level %d" % [sk, int(a.get("unlock_level", 1))] if not unlocked else "%s: coming later" % sk)
	for i: int in _set_rows.size():
		var r: Dictionary = _set_rows[i]
		var bs: Dictionary = ads.call("bar_set", i)
		var edit: LineEdit = r["edit"]
		if not edit.has_focus():
			edit.text = str(bs["name"])
		(r["use"] as Button).set_pressed_no_signal(int(ads.call("active_set")) == i)
		var slots: Array = bs["slots"]
		for j: int in (r["slots"] as Array).size():
			var s: Variant = slots[j]
			var mac := s is Dictionary and str((s as Dictionary).get("kind", "")) == "macro"
			var aid := str((s as Dictionary).get("id", "")) if s is Dictionary and not mac else ""
			(r["slots"] as Array)[j].call("set_ability", aid, mac)


func _hint(t: String) -> void:
	var n := get_node_or_null(^"/root/Notify")
	if n:
		n.call("post", "hint", t, {"key": t})


## A diamond level badge (gold rim, dark red face, the level in cream).
class _Diamond extends Control:
	var value: int = 1

	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.5
		var pts := PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0)])
		draw_colored_polygon(pts, Color(0.86, 0.64, 0.24))
		var k := 0.78
		var inner := PackedVector2Array([c + Vector2(0, -r * k), c + Vector2(r * k, 0), c + Vector2(0, r * k), c + Vector2(-r * k, 0)])
		draw_colored_polygon(inner, Color(0.18, 0.1, 0.08))
		var f := get_theme_default_font()
		var t := str(value)
		var fs := 19 if value < 10 else (17 if value < 100 else 13)
		var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(f, c + Vector2(-w * 0.5, fs * 0.36), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1.0, 0.95, 0.84))


## A draggable ability row (only when unlocked).
class _DragRow extends PanelContainer:
	var ability_id: String = ""
	var draggable: bool = false

	func _get_drag_data(_at: Vector2) -> Variant:
		if not draggable:
			return null
		var ads := get_node(^"/root/AdventureSkills")
		var prev := TextureRect.new()
		prev.texture = ads.call("ability_icon", ability_id)
		prev.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		prev.size = Vector2(56, 56)
		set_drag_preview(prev)
		return {"adventure_ability": ability_id}
