extends Control
## The HUD ability bar (skills helper, Oct 12, 2026), look B: 10 gold-framed slots along the bottom centre numbered
## 1 to 0 (the live keys of skill_1..skill_10), a cooldown sweep per slot, a dim veil on a slot that can't be used now
## (locked, cooling down, nothing targeted, target too far), small gold arrows on the left that page the bar sets and
## 3 round gem buttons on the right (red, blue, green) for the 3 sets (Alt+1/2/3). Drop an ability from the skill book
## onto a slot to place it, right-click a slot to clear it; clicking a slot runs it.
## Hidden while god mode flies and while the Character screen is open (it hides the HUD's own parts too).
## The hook for a second bar ("bottom right", setting second_ability_bar) is here: it is not built yet.

const SLOT := preload("res://scripts/skills/ability_slot.gd")
const Style := preload("res://scripts/character/character_screen_style.gd")
const GEMS: Array[Color] = [Color(0.85, 0.15, 0.15), Color(0.2, 0.45, 0.95), Color(0.2, 0.75, 0.35)]
const SLOT_PX := 64.0

var skills: Node
var in_book: bool = false             ## the skill book's own copy of the bar
var slots: Array = []
var gems: Array[Button] = []
var _set_label: Label
var _t := 0.0


func _ready() -> void:
	name = "AbilityBar"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 1.0
	anchor_bottom = 1.0
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(row)
	var arrows := VBoxContainer.new()
	arrows.add_theme_constant_override("separation", 2)
	arrows.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(arrows)
	arrows.add_child(_arrow("▲", -1))
	_set_label = Label.new()
	_set_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_set_label.add_theme_font_size_override("font_size", 14)
	_set_label.add_theme_color_override("font_color", Style.CREAM)
	_set_label.add_theme_constant_override("outline_size", 5)
	_set_label.add_theme_color_override("font_outline_color", Color(0.2, 0.08, 0.04))
	arrows.add_child(_set_label)
	arrows.add_child(_arrow("▼", 1))
	var kb := get_node_or_null(^"/root/Keybinds")
	for i: int in 10:
		var s: Control = SLOT.new()
		s.set("index", i)
		s.set("size_px", SLOT_PX)
		s.set("key_text", str(kb.call("key_text", "skill_%d" % (i + 1))) if kb else str((i + 1) % 10))
		s.connect("dropped", _on_drop)
		s.connect("cleared", _on_clear)
		s.connect("pressed", func(idx: int) -> void:
			if skills:
				skills.call("run_slot", idx))
		row.add_child(s)
		slots.append(s)
	var gem_box := HBoxContainer.new()
	gem_box.add_theme_constant_override("separation", 6)
	gem_box.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(gem_box)
	for i: int in 3:
		var g := Button.new()
		g.custom_minimum_size = Vector2(40, 40)
		g.size_flags_vertical = Control.SIZE_SHRINK_CENTER   # round gems, not pills
		g.focus_mode = Control.FOCUS_NONE
		g.toggle_mode = true
		g.add_theme_stylebox_override("normal", _gem_box(GEMS[i], false))
		g.add_theme_stylebox_override("hover", _gem_box(GEMS[i].lightened(0.2), false))
		g.add_theme_stylebox_override("pressed", _gem_box(GEMS[i].lightened(0.15), true))
		g.add_theme_stylebox_override("hover_pressed", _gem_box(GEMS[i].lightened(0.25), true))
		g.pressed.connect(func() -> void: _ads().call("switch_set", i))
		gem_box.add_child(g)
		gems.append(g)
	var w := row.get_combined_minimum_size()
	row.position = Vector2(-w.x * 0.5, -SLOT_PX - 18.0 - 30.0)
	_ads().connect("bars_changed", func(_u: String) -> void: refresh())
	_ads().connect("data_changed", func(_u: String) -> void: refresh())
	if kb:
		kb.connect("changed", _relabel)
	# the HUD's "E: use" hint sat where the bar is: lift it above the bar
	var hud := get_parent()
	if hud and hud.get("hint") is Label:
		(hud.get("hint") as Label).position.y = -SLOT_PX - 90.0
	refresh()


func _ads() -> Node:
	return get_node(^"/root/AdventureSkills")


func _arrow(t: String, step: int) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.flat = true
	b.add_theme_font_size_override("font_size", 14)
	b.add_theme_color_override("font_color", Style.GOLD_B)
	b.add_theme_color_override("font_hover_color", Color(1, 0.9, 0.5))
	b.pressed.connect(func() -> void: _ads().call("switch_set", (int(_ads().call("active_set")) + step + 3) % 3))
	return b


static func _gem_box(c: Color, on: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = c
	sb.set_corner_radius_all(20)
	sb.border_color = Color(1.0, 0.86, 0.45) if on else Style.GOLD_B
	sb.set_border_width_all(4 if on else 3)
	sb.shadow_color = Color(c, 0.6) if on else Color(0, 0, 0, 0.4)
	sb.shadow_size = 8 if on else 3
	return sb


func _relabel() -> void:
	var kb := get_node_or_null(^"/root/Keybinds")
	for i: int in slots.size():
		slots[i].set("key_text", str(kb.call("key_text", "skill_%d" % (i + 1))) if kb else str((i + 1) % 10))
		slots[i].call("refresh")


func refresh() -> void:
	var a := _ads()
	var cur := int(a.call("active_set"))
	var list: Array = a.call("bar_slots", -1)
	for i: int in slots.size():
		var s: Variant = list[i] if i < list.size() else null
		var id := ""
		var mac := false
		if s is Dictionary:
			mac = str((s as Dictionary).get("kind", "")) == "macro"
			id = str((s as Dictionary).get("id", "")) if not mac else ""
		slots[i].call("set_ability", id, mac)
	for i: int in gems.size():
		gems[i].set_pressed_no_signal(i == cur)
		gems[i].tooltip_text = "%s (%s)" % [str(a.call("bar_set", i)["name"]), _bar_key(i)]
	_set_label.text = str(cur + 1)


func _bar_key(i: int) -> String:
	var kb := get_node_or_null(^"/root/Keybinds")
	return str(kb.call("key_text", "bar_set_%d" % (i + 1))) if kb else "Alt+%d" % (i + 1)


func _on_drop(index: int, id: String) -> void:
	if not bool(_ads().call("set_slot", int(_ads().call("active_set")), index, {"kind": "ability", "id": id})):
		var n := get_node_or_null(^"/root/Notify")
		if n:
			n.call("post", "hint", "Locked: reach its level first", {"key": "locked_drop"})


func _on_clear(index: int) -> void:
	_ads().call("set_slot", int(_ads().call("active_set")), index, null)


func _process(delta: float) -> void:
	_t -= delta
	if _t > 0.0:
		return
	_t = 0.05
	var p := skills.get("player") as Node if skills and is_instance_valid(skills) else null
	var god := p.get_node_or_null(^"god_mode") if p else null
	var screen_open := false
	var ros := get_node_or_null(^"/root/CharacterRoster")
	if ros and ros.has_method("is_screen_open"):
		screen_open = bool(ros.call("is_screen_open"))
	# the skill book shows its own copy of the bar: the HUD's hides under it (no doubled slots)
	var book_open := not in_book and get_tree().root.find_child("SkillBook", true, false) != null
	visible = skills != null and not (god and bool(god.get("flying"))) and not screen_open and not book_open
	if not visible:
		return
	for s: Control in slots:
		var id := str(s.get("ability_id"))
		if id == "":
			s.set("dim", false)
			s.set("cooldown_frac", 0.0)
			s.queue_redraw()
			continue
		var why := str(skills.call("blocked_reason", id))
		s.set("dim", why != "" and why != "cooldown")
		var cd := float((_ads().call("ability", id) as Dictionary).get("cooldown_s", 0.0))
		var left := float(skills.call("ready_in", id))
		if id == "aura_burst":
			var c: Node = skills.call("_combat")
			if c:
				left = float(c.call("special_ready_in"))
				cd = 6.0
		s.set("cooldown_frac", clampf(left / maxf(cd, 0.01), 0.0, 1.0) if cd > 0.0 else 0.0)
		s.queue_redraw()
