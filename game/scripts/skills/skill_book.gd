extends CanvasLayer
## The skill book (skills helper, Oct 12, 2026), look B after Tyler's concept skillbook_actionbar_B.png: an open ornate
## book with red leather tabs down its right edge, one per adventure skill. The left page shows the skill's picture
## (the character's card art when one was made, beside the skill's painted icon), its level and XP. The right page
## lists what the skill opens by level, like RuneScape's skill guides: abilities (icon, name, a dotted line; unlocked
## ones bright and draggable onto the ability bar below the book, locked ones greyed with a padlock and "Unlocks at
## level N"), and for gathering skills which trees, rocks, spots and plants each level opens and the tool tiers.
## L (action skill_book), Esc or Close shuts it. Player controls pause while it is open; the world keeps running.

const Style := preload("res://scripts/character/character_screen_style.gd")
const KitFrame := preload("res://scripts/character/kit_frame.gd")
const BAR := preload("res://scripts/skills/ability_bar.gd")
const BOOK := Vector2(1440, 800)
const PARCH := Style.PAGE_BG
const LEATHER := Style.COVER_BG

var open_skill: String = ""
var open_ability: String = ""
var skill_id: String = ""
var ads: Node
var tabs: Dictionary = {}
var rows: Array = []                  ## the right page's rows (tests): {id, kind, unlocked}
var _left: VBoxContainer
var _right: VBoxContainer
var _player: Node
var _was_controls: bool = true
var _bar: Control


func _ready() -> void:
	layer = 85   # v4.0 (bugs40): above the menu stack (80), so the Character screen's stage and boards never draw over it
	process_mode = Node.PROCESS_MODE_ALWAYS
	ads = get_node(^"/root/AdventureSkills")
	_player = get_tree().get_first_node_in_group(&"player")
	if _player:
		_was_controls = bool(_player.get("controls_enabled"))
		_player.set("controls_enabled", false)
		if _player.has_method("release_mouse_buttons"):
			_player.call("release_mouse_buttons")
	var root := Control.new()
	root.name = "BookRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = Style.theme()
	add_child(root)
	var dim := ColorRect.new()
	dim.color = Color(0.05, 0.03, 0.02, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)
	var book := Control.new()
	book.name = "Book"
	book.anchor_left = 0.5
	book.anchor_right = 0.5
	book.anchor_top = 0.5
	book.anchor_bottom = 0.5
	book.position = Vector2(-BOOK.x * 0.5, -BOOK.y * 0.5 - 60.0)
	book.size = BOOK
	root.add_child(book)
	# the leather cover behind the pages
	var cover := Panel.new()
	var cs := StyleBoxFlat.new()
	cs.bg_color = LEATHER
	cs.set_corner_radius_all(18)
	cs.border_color = Style.GOLD_B
	cs.set_border_width_all(4)
	cs.shadow_color = Color(0, 0, 0, 0.5)
	cs.shadow_size = 18
	cover.add_theme_stylebox_override("panel", cs)
	cover.position = Vector2(-14, -10)
	cover.size = BOOK + Vector2(28, 26)
	book.add_child(cover)
	# the red leather tabs down the right edge (behind the pages' edge)
	var tab_box := VBoxContainer.new()
	tab_box.position = Vector2(BOOK.x - 24, 40)
	tab_box.add_theme_constant_override("separation", 6)
	book.add_child(tab_box)
	for sid: String in ads.get("skill_ids"):
		var b := Button.new()
		b.name = "tab_" + sid
		b.custom_minimum_size = Vector2(92, 74)
		b.focus_mode = Control.FOCUS_ALL
		b.icon = ads.call("skill_icon", sid)
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		b.tooltip_text = str(ads.call("skill_label", sid))
		b.add_theme_constant_override("icon_max_width", 50)
		for st: String in ["normal", "hover", "pressed", "focus"]:
			var sb := StyleBoxFlat.new()
			sb.bg_color = LEATHER.lightened(0.12 if st == "hover" else (0.22 if st == "pressed" else 0.0))
			sb.corner_radius_top_right = 14
			sb.corner_radius_bottom_right = 14
			sb.border_color = Style.GOLD_B
			sb.set_border_width_all(2 if st != "focus" else 3)
			sb.content_margin_left = 34
			sb.content_margin_right = 8
			if st == "focus":
				sb.draw_center = false
			b.add_theme_stylebox_override(st, sb)
		b.toggle_mode = true
		b.pressed.connect(show_skill.bind(sid))
		tab_box.add_child(b)
		tabs[sid] = b
	# the two pages in the gold frame
	var pages := PanelContainer.new()
	pages.add_theme_stylebox_override("panel", KitFrame.make("panel", [56, 56, 56, 56], [54, 50, 54, 46]))
	pages.position = Vector2.ZERO
	pages.size = BOOK - Vector2(40, 0)
	book.add_child(pages)
	var spread := HBoxContainer.new()
	spread.add_theme_constant_override("separation", 0)
	pages.add_child(spread)
	_left = _page(spread)
	var spine := ColorRect.new()
	spine.color = Color(0.45, 0.1, 0.08)
	spine.custom_minimum_size = Vector2(8, 0)
	spread.add_child(spine)
	_right = _page(spread)
	var close_btn := Button.new()
	close_btn.name = "CloseBook"
	close_btn.text = "Close (%s)" % _key("skill_book")
	close_btn.theme_type_variation = "CharTab"
	close_btn.position = Vector2(BOOK.x * 0.5 - 90, -64)
	close_btn.pressed.connect(close)
	book.add_child(close_btn)
	# the ability bar under the book: drop abilities here
	_bar = BAR.new()
	_bar.set("in_book", true)
	var sk := _player.get_node_or_null(^"skills") if _player else null
	_bar.set("skills", sk)
	root.add_child(_bar)
	var first := open_skill
	if open_ability != "":
		first = str((ads.call("ability", open_ability) as Dictionary).get("skill", first))
	if first == "":
		first = str((ads.get("skill_ids") as Array)[0])
	show_skill(first)


func _page(parent: Control) -> VBoxContainer:
	var bg := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = PARCH
	sb.set_content_margin_all(22)
	bg.add_theme_stylebox_override("panel", sb)
	bg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(bg)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	bg.add_child(v)
	return v


func _key(action: String) -> String:
	var kb := get_node_or_null(^"/root/Keybinds")
	return str(kb.call("key_text", action)) if kb else "L"


func show_skill(sid: String) -> void:
	skill_id = sid
	for k: String in tabs:
		(tabs[k] as Button).set_pressed_no_signal(k == sid)
	for c: Node in _left.get_children():
		c.queue_free()
	for c: Node in _right.get_children():
		c.queue_free()
	rows.clear()
	_fill_left(sid)
	_fill_right(sid)


func _fill_left(sid: String) -> void:
	var t := Label.new()
	t.text = str(ads.call("skill_label", sid))
	t.theme_type_variation = "CharTitle"
	t.add_theme_font_size_override("font_size", 34)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_left.add_child(t)
	var art := HBoxContainer.new()
	art.alignment = BoxContainer.ALIGNMENT_CENTER
	art.add_theme_constant_override("separation", 14)
	_left.add_child(art)
	var portrait := _portrait()
	if portrait:
		var pr := TextureRect.new()
		pr.texture = portrait
		pr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pr.custom_minimum_size = Vector2(250, 390)
		art.add_child(pr)
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", Style._kit("item_slot", [18, 28, 18, 16], [14, 14, 14, 14]))
	art.add_child(frame)
	var ic := TextureRect.new()
	ic.texture = ads.call("skill_icon", sid)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.custom_minimum_size = Vector2(300, 300) if portrait == null else Vector2(240, 240)
	frame.add_child(ic)
	var lv := int(ads.call("level", sid))
	var l := Label.new()
	l.text = "Level %d" % lv
	l.theme_type_variation = "CharHeading"
	l.add_theme_font_size_override("font_size", 28)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_left.add_child(l)
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.max_value = 1.0
	bar.step = 0.001
	bar.value = float(ads.call("progress", sid))
	bar.custom_minimum_size = Vector2(0, 14)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Style.BAR_BG
	bg.set_corner_radius_all(5)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Style.BAR_FILL
	fill.set_corner_radius_all(5)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)
	_left.add_child(bar)
	var x := Label.new()
	x.theme_type_variation = "CharDim"
	x.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	x.text = "%d XP, %d to the next level" % [int(ads.call("xp", sid)), int(ads.call("xp_to_next", sid))] if lv < int(ads.call("max_level")) else "%d XP (top level)" % int(ads.call("xp", sid))
	_left.add_child(x)


## The active character's card art (Character screen > Roster > Make a card), if one was made.
func _portrait() -> Texture2D:
	var ros := get_node_or_null(^"/root/CharacterRoster")
	if ros == null:
		return null
	var png := str((ros.call("active") as Dictionary).get("portrait", ""))
	if png == "" or not FileAccess.file_exists(png):
		return null
	var img := Image.load_from_file(png)
	return ImageTexture.create_from_image(img) if img and not img.is_empty() else null


func _fill_right(sid: String) -> void:
	var t := Label.new()
	t.text = "Unlocks"
	t.theme_type_variation = "CharHeading"
	_right.add_child(t)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0, 600)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_right.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 4)
	scroll.add_child(list)
	var entries: Array = []
	for a: Dictionary in ads.call("ability_list"):
		if str(a.get("skill", "")) == sid:
			entries.append({"level": int(a.get("unlock_level", 1)), "kind": "ability", "id": str(a["id"]), "name": str(a.get("name", "")),
				"icon": ads.call("ability_icon", str(a["id"])), "later": not bool(ads.call("is_usable_kind", str(a["id"])))})
	var nd: Dictionary = ads.get("nodes_data")
	var seen := {}
	for k: String in nd.get("kinds", {}):
		var d: Dictionary = nd["kinds"][k]
		if str(d.get("skill", "")) == sid and not seen.has(str(d.get("label", k))):
			seen[str(d.get("label", k))] = true
			entries.append({"level": int(d.get("level", 1)), "kind": "node", "id": k, "name": str(d.get("label", k)), "icon": _item_icon(str(d.get("item", "")))})
	if sid == "fishing":
		for k: String in nd.get("fishing_spots", {}):
			var d: Dictionary = nd["fishing_spots"][k]
			entries.append({"level": int(d.get("level", 1)), "kind": "node", "id": k, "name": str(d.get("label", k)), "icon": _item_icon("fish")})
	var td: Dictionary = ads.get("tools_data")
	var tool := str(((td.get("kinds", {}) as Dictionary).get(sid, {}) as Dictionary).get("tool", ""))
	if tool != "":
		for tier: Dictionary in td.get("tiers", []):
			entries.append({"level": int(tier.get("level", 1)), "kind": "tool", "id": "%s_%d" % [tool, int(tier["tier"])],
				"name": "%s, tier %d" % [tool.capitalize(), int(tier["tier"])], "icon": ads.call("skill_icon", sid)})
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["level"]) < int(b["level"]) or (int(a["level"]) == int(b["level"]) and str(a["kind"]) < str(b["kind"])))
	var lv := int(ads.call("level", sid))
	for e: Dictionary in entries:
		var unlocked := lv >= int(e["level"])
		var row := _Row.new()
		row.name = "row_" + str(e["id"])
		row.ability_id = str(e["id"]) if str(e["kind"]) == "ability" else ""
		row.draggable = unlocked and str(e["kind"]) == "ability" and not bool(e.get("later", false))
		row.custom_minimum_size = Vector2(0, 58)
		row.mouse_filter = Control.MOUSE_FILTER_STOP
		var h := HBoxContainer.new()
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_theme_constant_override("separation", 12)
		row.add_child(h)
		var fr := PanelContainer.new()
		fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fr.add_theme_stylebox_override("panel", Style._kit("item_slot", [18, 28, 18, 16], [5, 5, 5, 5]))
		h.add_child(fr)
		var ic := TextureRect.new()
		ic.texture = e["icon"]
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.custom_minimum_size = Vector2(44, 44)
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fr.add_child(ic)
		var nm := Label.new()
		nm.text = str(e["name"])
		nm.add_theme_font_size_override("font_size", 21)
		nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(nm)
		var dots := _Dots.new()
		dots.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(dots)
		var right := Label.new()
		right.mouse_filter = Control.MOUSE_FILTER_IGNORE
		right.theme_type_variation = "CharDim"
		if not unlocked:
			var lock := _Lock.new()
			lock.custom_minimum_size = Vector2(18, 22)
			lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
			h.add_child(lock)
			right.text = "Unlocks at level %d" % int(e["level"])
		elif bool(e.get("later", false)):
			right.text = "Coming later"
		elif str(e["kind"]) == "ability":
			right.text = "Drag to the bar"
		else:
			right.text = "Level %d" % int(e["level"])
		h.add_child(right)
		if not unlocked or bool(e.get("later", false)):
			ic.modulate = Color(0.35, 0.35, 0.35)
			nm.add_theme_color_override("font_color", Style.LOCKED_TEXT)
		if str(e["id"]) == open_ability:
			var hl := StyleBoxFlat.new()
			hl.bg_color = Style.HILITE
			hl.set_corner_radius_all(6)
			row.add_theme_stylebox_override("panel", hl)
		else:
			row.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		list.add_child(row)
		rows.append({"id": str(e["id"]), "kind": str(e["kind"]), "unlocked": unlocked, "draggable": row.draggable, "row": row})


func _item_icon(id: String) -> Texture2D:
	var inv := get_node_or_null(^"/root/Inventory")
	return inv.call("picture", {"id": id}) if inv and id != "" else null


func _input(event: InputEvent) -> void:
	if event is InputEventKey and (event as InputEventKey).echo:
		return
	if event.is_action_pressed("menu") or event.is_action_pressed("skill_book"):
		close()
		get_viewport().set_input_as_handled()


func close() -> void:
	if _player and is_instance_valid(_player):
		_player.set("controls_enabled", _was_controls)
	queue_free()


## A right-page row; unlocked abilities drag onto a bar slot.
class _Row extends PanelContainer:
	var ability_id: String = ""
	var draggable: bool = false

	func can_drag() -> bool:
		return draggable and ability_id != ""

	func _get_drag_data(_at: Vector2) -> Variant:
		if not can_drag():
			return null
		var ads := get_node(^"/root/AdventureSkills")
		var prev := TextureRect.new()
		prev.texture = ads.call("ability_icon", ability_id)
		prev.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		prev.size = Vector2(56, 56)
		set_drag_preview(prev)
		return {"adventure_ability": ability_id}


## The dotted leader line between a name and its level.
class _Dots extends Control:
	func _draw() -> void:
		var y := size.y * 0.6
		var x := 6.0
		while x < size.x - 6.0:
			draw_circle(Vector2(x, y), 1.4, Color(0.6, 0.45, 0.28))
			x += 9.0


## A small padlock (drawn: the default font has no padlock glyph).
class _Lock extends Control:
	func _draw() -> void:
		var c := Color(0.45, 0.38, 0.32)
		var w := size.x
		draw_rect(Rect2(Vector2(1, size.y * 0.45), Vector2(w - 2, size.y * 0.52)), c)
		draw_arc(Vector2(w * 0.5, size.y * 0.45), w * 0.32, PI, TAU, 12, c, 2.5)
