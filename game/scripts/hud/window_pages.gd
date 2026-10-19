extends RefCounted
## The pages inside HUD windows (world-build, Oct 14, 2026). build(tab, window) makes the page for one tab of
## data/hud/windows.json from its "page" id. Real pages read the game's own systems (CharacterRoster, Inventory,
## AdventureSkills, Economy, UiState, the void glass dungeon's data) and act through them; "layout" pages draw the
## planned layout with a clear "not built yet" banner. Everything is styled by the HUD Theme (no colours here).

const Gear := preload("res://scripts/character/gear.gd")
const SKILLS_FILE := "res://data/skills/adventure_skills.json"
const DUNGEON_FILE := "res://data/dungeons/void_glass_dungeon.json"
const WINDOWS_FILE := "res://data/hud/windows.json"


static func build(tab: Dictionary, w: Control) -> Control:
	match str(tab.get("page", "layout")):
		"gear": return _gear(w)
		"record": return _record(w)
		"currency": return _currency(w)
		"old_character": return _old_character(w)
		"skills": return _skills(w, str(tab.get("group", "")))
		"spellbook": return _spellbook(w)
		"achievements": return _achievements(w)
		"quests": return _quests(w)
		"open_map": return _open_map(w)
		"lore": return _lore(w)
		"dungeon_finder": return _dungeon_finder(w)
		"dungeon_journal": return _dungeon_journal(w)
		"appearances": return _appearances(w)
		"game_menu": return _game_menu(w)
		"bag": return _bag(w, str(tab.get("cat", "")))
	return _layout(w, str(tab.get("layout", "")), str(tab.get("label", "")))


# --- small parts ------------------------------------------------------------------------------------------------------

static func _n(w: Control, path: String) -> Node:
	return w.get_node_or_null(NodePath(path))


static func _label(text: String, v: String = "HudBody", wrapped: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.theme_type_variation = v
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wrapped:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.custom_minimum_size.x = 240.0   # a wrapped label with no width asks for a huge height (Godot): give it one
	return l


## A titled box inside a window: returns [panel, its column].
static func _section(title: String, expand: bool = true) -> Array:
	var p := PanelContainer.new()
	p.theme_type_variation = "HudSection"
	if expand:
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	p.add_child(col)
	if title != "":
		col.add_child(_label(title, "HudName"))
	return [p, col]


static func _scroll(child: Control) -> ScrollContainer:
	var s := ScrollContainer.new()
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	child.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.add_child(child)
	return s


static func _pretty(id: String) -> String:
	var rx := RegEx.create_from_string("^[a-z]\\d+_")
	return rx.sub(id, "").replace("_", " ").capitalize()


## A square slot with a picture (and an optional count in the corner).
static func _slot(tex: Texture2D, px: float, tip: String = "", count: int = 0) -> PanelContainer:
	var p := PanelContainer.new()
	p.theme_type_variation = "HudSlot"
	p.custom_minimum_size = Vector2(px, px)
	p.tooltip_text = tip
	if tex:
		var t := TextureRect.new()
		t.texture = tex
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.custom_minimum_size = Vector2(px - 8.0, px - 8.0)
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_child(t)
	if count > 1:
		var c := _label(str(count), "HudNumber")
		c.size_flags_horizontal = Control.SIZE_SHRINK_END
		c.size_flags_vertical = Control.SIZE_SHRINK_END
		p.add_child(c)
	return p


static func _bar(value: float, mx: float, v: String = "HudXP") -> ProgressBar:
	var b := ProgressBar.new()
	b.theme_type_variation = v
	b.max_value = maxf(mx, 0.0001)
	b.value = value
	b.show_percentage = false
	b.custom_minimum_size = Vector2(120, 12)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b


static func _button(text: String, cb: Callable, tip: String = "") -> Button:
	var b := Button.new()
	b.text = text
	b.theme_type_variation = "HudMicro"
	b.focus_mode = Control.FOCUS_NONE
	b.tooltip_text = tip
	b.custom_minimum_size = Vector2(0, 34)
	b.pressed.connect(cb)
	return b


static func _json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return v if v is Dictionary else {}


static func _uid(w: Control) -> String:
	var r := _n(w, "/root/CharacterRoster")
	return str(r.get("active_uid")) if r else ""


static func _missing(what: String) -> Control:
	var col := VBoxContainer.new()
	col.add_child(_label("%s isn't running in this scene." % what, "HudDim", true))
	return col


# --- Character ---------------------------------------------------------------------------------------------------------

static func _gear(w: Control) -> Control:
	var roster := _n(w, "/root/CharacterRoster")
	var inv := _n(w, "/root/Inventory")
	if roster == null:
		return _missing("The character roster")
	var uid := _uid(w)
	var gear: Dictionary = roster.call("gear_of", uid) if uid != "" else {}
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var sides := {"left": VBoxContainer.new(), "right": VBoxContainer.new()}
	for s: Variant in Gear.slots():
		var sd: Dictionary = s
		var sid := str(sd.get("id", ""))
		var item := str(gear.get(sid, ""))
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 8)
		var tip := "%s: empty" % str(sd.get("label", sid)) if item == "" else "%s: %s\nClick to take it off (into the bag)" % [str(sd.get("label", sid)), _pretty(item)]
		var box := _slot(Gear.picture(item) if item != "" else null, 52.0, tip)
		if item != "" and inv:
			var take_off := func(e: InputEvent) -> void:
				if e is InputEventMouseButton and (e as InputEventMouseButton).pressed and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
					inv.call("unequip_to_bag", sid)
			box.gui_input.connect(take_off)
		var names := VBoxContainer.new()
		names.add_child(_label(str(sd.get("label", sid)), "HudDim"))
		names.add_child(_label(_pretty(item) if item != "" else "—", "HudSmall"))
		var right := str(sd.get("side", "left")) == "right"
		if right:
			names.alignment = BoxContainer.ALIGNMENT_BEGIN
			line.add_child(names)
			line.add_child(box)
			line.alignment = BoxContainer.ALIGNMENT_END
		else:
			line.add_child(box)
			line.add_child(names)
		(sides["right" if right else "left"] as VBoxContainer).add_child(line)
	var left := _scroll(sides["left"])
	left.custom_minimum_size.x = 200
	row.add_child(left)
	# the middle: who you are
	var mid := _section("")
	var c: Dictionary = roster.call("active")
	(mid[1] as VBoxContainer).alignment = BoxContainer.ALIGNMENT_CENTER
	(mid[1] as VBoxContainer).add_child(_label(str(c.get("name", "Character")), "HudTitle"))
	var ads := _n(w, "/root/AdventureSkills")
	if ads:
		(mid[1] as VBoxContainer).add_child(_label("Total skill level %d" % int(ads.call("total_level")), "HudBody"))
	(mid[1] as VBoxContainer).add_child(_label("Explored %d%%" % int(roster.call("explored_pct", uid)), "HudDim"))
	var outfits: Array = c.get("outfits", [])
	var oi := int(c.get("outfit", 0))
	if oi < outfits.size():
		(mid[1] as VBoxContainer).add_child(_label("Wearing: %s" % str((outfits[oi] as Dictionary).get("name", "")), "HudDim"))
	(mid[1] as VBoxContainer).add_child(_label("Pieces worn: %d of %d" % [gear.size(), Gear.slot_ids().size()], "HudSmall"))
	(mid[1] as VBoxContainer).add_child(_label("Wear something: open Bags (B) and click a piece.", "HudDim", true))
	row.add_child(mid[0])
	var right_s := _scroll(sides["right"])
	right_s.custom_minimum_size.x = 200
	row.add_child(right_s)
	return row


static func _record(w: Control) -> Control:
	var roster := _n(w, "/root/CharacterRoster")
	var ads := _n(w, "/root/AdventureSkills")
	var eco := _n(w, "/root/Economy")
	var inv := _n(w, "/root/Inventory")
	var uid := _uid(w)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 24)
	grid.add_theme_constant_override("v_separation", 6)
	var rows: Array = []
	if roster:
		var c: Dictionary = roster.call("active")
		rows.append(["Character", str(c.get("name", "—"))])
		rows.append(["Body", _pretty(str(c.get("body", "—")))])
		rows.append(["Explored", "%d%%" % int(roster.call("explored_pct", uid))])
		rows.append(["Looks learned", str((roster.get("looks_learned") as Array).size())])
	if ads:
		rows.append(["Total skill level", str(int(ads.call("total_level")))])
		var unlocked := 0
		var all: Array = ads.call("ability_list")
		for a: Variant in all:
			if bool(ads.call("is_unlocked", str((a as Dictionary).get("id", "")))):
				unlocked += 1
		rows.append(["Abilities unlocked", "%d of %d" % [unlocked, all.size()]])
	if eco:
		rows.append([str(eco.call("currency_name")).capitalize(), str(eco.call("format_amount", int(eco.call("balance"))))])
	if inv:
		rows.append(["Bag cards", str((inv.call("bag") as Array).size())])
	for r: Array in rows:
		grid.add_child(_label(str(r[0]), "HudDim"))
		grid.add_child(_label(str(r[1]), "HudNumber"))
	if ads:
		for s: Variant in _json(SKILLS_FILE).get("skills", []):
			var sid := str((s as Dictionary).get("id", ""))
			grid.add_child(_label(str((s as Dictionary).get("label", sid)), "HudDim"))
			grid.add_child(_label("Level %d" % int(ads.call("level", sid)), "HudNumber"))
	return _scroll(grid)


static func _currency(w: Control) -> Control:
	var eco := _n(w, "/root/Economy")
	if eco == null:
		return _missing("The economy")
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	var top := _section("", false)
	(top[1] as VBoxContainer).add_child(_label(str(eco.call("currency_name")).capitalize(), "HudDim"))
	(top[1] as VBoxContainer).add_child(_label(str(eco.call("format_amount", int(eco.call("balance")))), "HudCombat"))
	col.add_child(top[0])
	var hist := _section("Recent changes")
	var rec: Array = eco.call("receipts")
	if rec.is_empty():
		(hist[1] as VBoxContainer).add_child(_label("Nothing earned or spent yet.", "HudDim"))
	rec.reverse()
	for r: Variant in rec.slice(0, 14):
		var rd: Dictionary = r
		var d := int(rd.get("delta", 0))
		(hist[1] as VBoxContainer).add_child(_label("%s%d   %s" % ["+" if d >= 0 else "", d, str(rd.get("reason", ""))], "HudSmall"))
	col.add_child(hist[0])
	return col


static func _old_character(w: Control) -> Control:
	var s := _section("Look, roster, outfits and photo mode")
	(s[1] as VBoxContainer).add_child(_label("The turntable, the outfit sets, the look and aura colours, the roster of characters and photo mode still live on the full character screen. They move into this window next; until then the full screen opens from here.", "HudBody", true))
	var go := func() -> void:
		w.call("close")
		var r := w.get_node_or_null(^"/root/CharacterRoster")
		if r:
			r.call("open_screen")
	(s[1] as VBoxContainer).add_child(_button("Open the full character screen", go, "The old character screen (Shift+C)"))
	return s[0]


# --- Professions and the spellbook -------------------------------------------------------------------------------------

static func _skills(w: Control, group: String) -> Control:
	var ads := _n(w, "/root/AdventureSkills")
	if ads == null:
		return _missing("Skills")
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	for s: Variant in _json(SKILLS_FILE).get("skills", []):
		var sd: Dictionary = s
		if group != "" and str(sd.get("group", "")) != group:
			continue
		var sid := str(sd.get("id", ""))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var ip := str(sd.get("icon", ""))
		row.add_child(_slot(load(ip) as Texture2D if ip != "" and ResourceLoader.exists(ip) else null, 48.0, str(sd.get("label", sid))))
		var mid := VBoxContainer.new()
		mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var head := HBoxContainer.new()
		var nm := _label(str(sd.get("label", sid)), "HudName")
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		head.add_child(nm)
		head.add_child(_label("Level %d / %d" % [int(ads.call("level", sid)), int(ads.call("max_level"))], "HudNumber"))
		mid.add_child(head)
		mid.add_child(_bar(float(ads.call("progress", sid)), 1.0))
		mid.add_child(_label("%d XP to next level" % int(ads.call("xp_to_next", sid)), "HudDim"))
		row.add_child(mid)
		col.add_child(row)
	return _scroll(col)


static func _spellbook(w: Control) -> Control:
	var ads := _n(w, "/root/AdventureSkills")
	if ads == null:
		return _missing("Skills")
	var col := VBoxContainer.new()
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	for a: Variant in ads.call("ability_list"):
		var ad: Dictionary = a
		var aid := str(ad.get("id", ""))
		var on := bool(ads.call("is_unlocked", aid))
		var card := PanelContainer.new()
		card.theme_type_variation = "HudSection"
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.modulate = Color(1, 1, 1, 1.0 if on else 0.45)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		card.add_child(row)
		row.add_child(_slot(ads.call("ability_icon", aid), 44.0, ""))
		var t := VBoxContainer.new()
		t.add_child(_label(str(ad.get("name", _pretty(aid))), "HudName"))
		var sk := str(ad.get("skill", ""))
		t.add_child(_label(("%s · level %d" % [_pretty(sk), int(ad.get("unlock_level", 1))]) if on else ("Unlocks at %s %d" % [_pretty(sk), int(ad.get("unlock_level", 1))]), "HudDim"))
		row.add_child(t)
		card.tooltip_text = "Click to open it in the skill book (drag it onto your bar there)" if on else "Locked"
		if on:
			var open_it := func(e: InputEvent) -> void:
				if e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
					w.call("close")
					ads.call("open_book_at", aid)
			card.gui_input.connect(open_it)
		grid.add_child(card)
	col.add_child(_scroll(grid))
	return col


# --- Achievements: real ones, counted from the game's own records -----------------------------------------------------

static func _achievements(w: Control) -> Control:
	var roster := _n(w, "/root/CharacterRoster")
	var ads := _n(w, "/root/AdventureSkills")
	var eco := _n(w, "/root/Economy")
	var inv := _n(w, "/root/Inventory")
	var uid := _uid(w)
	var explored := float(roster.call("explored_pct", uid)) if roster else 0.0
	var total := float(ads.call("total_level")) if ads else 0.0
	var coins := float(eco.call("balance")) if eco else 0.0
	var cards := float((inv.call("bag") as Array).size()) if inv else 0.0
	var boss := 1.0 if eco and bool(eco.call("first_clear_done", "boss_clear")) else 0.0
	var list := [
		["First Steps", "Explore 10% of the planet", explored, 10.0], ["Wanderer", "Explore 25% of the planet", explored, 25.0],
		["Pathfinder", "Explore half the planet", explored, 50.0], ["Apprentice", "Reach total skill level 30", total, 30.0],
		["Journeyman", "Reach total skill level 100", total, 100.0], ["Master of Many", "Reach total skill level 300", total, 300.0],
		["Pocket Money", "Hold 500 coins", coins, 500.0], ["Hoarder", "Fill 40 bag cards", cards, 40.0],
		["Into the Glass", "Defeat the Shatterwarden in The Glass Below", boss, 1.0]]
	var done := 0
	for a: Array in list:
		if float(a[2]) >= float(a[3]):
			done += 1
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	col.add_child(_label("%d of %d earned" % [done, list.size()], "HudTitle"))
	for a: Array in list:
		var got := float(a[2]) >= float(a[3])
		var s := _section("", false)
		s[0].modulate = Color(1, 1, 1, 1.0 if got else 0.7)
		var head := HBoxContainer.new()
		var nm := _label(("✔ " if got else "") + str(a[0]), "HudName")
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		head.add_child(nm)
		head.add_child(_label("%d / %d" % [mini(int(a[2]), int(a[3])), int(a[3])], "HudNumber"))
		(s[1] as VBoxContainer).add_child(head)
		(s[1] as VBoxContainer).add_child(_label(str(a[1]), "HudDim"))
		(s[1] as VBoxContainer).add_child(_bar(minf(float(a[2]), float(a[3])), float(a[3])))
		col.add_child(s[0])
	return _scroll(col)


# --- Map & quests -----------------------------------------------------------------------------------------------------

static func _quests(w: Control) -> Control:
	var us := _n(w, "/root/UiState")
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	var qs: Array = us.get("quests") if us else []
	if qs.is_empty():
		col.add_child(_label("No quests yet. The quest system comes later; quests given by the game will show here and in the tracker.", "HudDim", true))
	for q: Variant in qs:
		var qd: Dictionary = q
		var s := _section(str(qd.get("title", "")), false)
		for o: Variant in qd.get("objectives", []):
			var od: Dictionary = o
			var cur := int(od.get("cur", 0))
			var mx := int(od.get("max", 1))
			(s[1] as VBoxContainer).add_child(_label(("%d / %d  %s" % [cur, mx, str(od.get("text", ""))]) if mx > 1 else "- %s" % str(od.get("text", "")), "HudDim" if cur >= mx else "HudSmall", true))
		col.add_child(s[0])
	return _scroll(col)


static func _open_map(w: Control) -> Control:
	var s := _section("The world map")
	(s[1] as VBoxContainer).add_child(_label("The full map of the planet (regions, roads, waypoints) opens on its own screen.", "HudBody", true))
	var go := func() -> void:
		w.call("close")
		var ev := InputEventKey.new()
		ev.keycode = KEY_M
		ev.physical_keycode = KEY_M
		ev.pressed = true
		Input.parse_input_event(ev)
		var up := ev.duplicate() as InputEventKey
		up.pressed = false
		Input.parse_input_event(up)
	(s[1] as VBoxContainer).add_child(_button("Open the world map (M)", go))
	return s[0]


static func _lore(_w: Control) -> Control:
	var d := _json(DUNGEON_FILE)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	col.add_child(_label(str(d.get("name", "The Glass Below")), "HudTitle"))
	col.add_child(_label("Everything written in the dungeon. (Tracking which ones you've found comes later; all are shown.)", "HudDim", true))
	var story: Dictionary = d.get("story", {})
	for k: String in story.keys():
		var e: Dictionary = story[k]
		var s := _section(str(e.get("label", _pretty(k))), false)
		for line: Variant in e.get("lines", []):
			(s[1] as VBoxContainer).add_child(_label(str(line), "HudSmall", true))
		col.add_child(s[0])
	return _scroll(col)


# --- Group finder and the adventure guide: the void glass dungeon's own data -------------------------------------------

static func _dungeon_finder(_w: Control) -> Control:
	var d := _json(DUNGEON_FILE)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	var s := _section(str(d.get("name", "The Glass Below")), false)
	var boss: Dictionary = d.get("boss", {})
	var bk: String = str(d.get("boss_id", ""))
	var bl := str((boss.get(bk, {}) as Dictionary).get("label", _pretty(bk)))
	var rooms: Variant = d.get("rooms", [])
	var n_rooms: int = (rooms as Dictionary).size() if rooms is Dictionary else (rooms as Array).size()
	(s[1] as VBoxContainer).add_child(_label("Void glass dungeon · %d rooms · %d kinds of creature · boss: %s" % [n_rooms, (d.get("creatures", {}) as Dictionary).size(), bl], "HudBody", true))
	(s[1] as VBoxContainer).add_child(_label("Solo: walk through the glass door in the hub. Group queue needs other players (later).", "HudDim", true))
	col.add_child(s[0])
	return col


static func _dungeon_journal(_w: Control) -> Control:
	var d := _json(DUNGEON_FILE)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	col.add_child(_label(str(d.get("name", "The Glass Below")), "HudTitle"))
	var bk := str(d.get("boss_id", ""))
	var b: Dictionary = (d.get("boss", {}) as Dictionary).get(bk, {})
	if not b.is_empty():
		var s := _section("Boss: %s" % str(b.get("label", _pretty(bk))), false)
		(s[1] as VBoxContainer).add_child(_label("Health %d · height %.0f m · enrages at %d%% health" % [int(b.get("hp", 0)), float(b.get("height", 0.0)), int(float(b.get("phase2_at", 0.5)) * 100.0)], "HudSmall", true))
		for k: String in b.keys():
			if b[k] is Dictionary and (b[k] as Dictionary).has("damage"):
				var ab: Dictionary = b[k]
				(s[1] as VBoxContainer).add_child(_label("• %s: %d damage, %.1f s warning" % [_pretty(k), int(ab.get("damage", 0)), float(ab.get("windup", 0.0))], "HudBody", true))
		col.add_child(s[0])
	var cs := _section("Creatures", false)
	var cr: Dictionary = d.get("creatures", {})
	for k: String in cr.keys():
		var c: Dictionary = cr[k]
		(cs[1] as VBoxContainer).add_child(_label("%s: health %d, hits for %d" % [str(c.get("label", _pretty(k))), int(c.get("hp", 0)), int(c.get("damage", 0))], "HudSmall", true))
	col.add_child(cs[0])
	var ls := _section("Loot", false)
	var loot: Dictionary = d.get("loot", {})
	for k: String in loot.keys():
		var t: Dictionary = loot[k] if loot[k] is Dictionary else {}
		(ls[1] as VBoxContainer).add_child(_label("%s: %d rolls, %d possible items" % [_pretty(k), int(t.get("rolls", 1)), (t.get("entries", []) as Array).size()], "HudSmall", true))
	col.add_child(ls[0])
	return _scroll(col)


# --- Collections --------------------------------------------------------------------------------------------------------

static func _appearances(w: Control) -> Control:
	var roster := _n(w, "/root/CharacterRoster")
	var inv := _n(w, "/root/Inventory")
	var owned := {}
	if inv:
		for e: Variant in inv.call("bag"):
			owned[str((e as Dictionary).get("id", ""))] = true
	if roster:
		for v: Variant in (roster.call("gear_of", _uid(w)) as Dictionary).values():
			owned[str(v)] = true
	var ids: Array = Gear.items().keys()
	ids.sort()
	var have := 0
	var grid := GridContainer.new()
	grid.columns = 10
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	for id: Variant in ids:
		var sid := str(id)
		var got := owned.has(sid)
		if got:
			have += 1
		var sl := _slot(Gear.picture(sid), 60.0, "%s%s" % [_pretty(sid), "" if got else " (not found yet)"])
		sl.modulate = Color(1, 1, 1, 1.0 if got else 0.3)
		grid.add_child(sl)
	var col := VBoxContainer.new()
	col.add_child(_label("%d of %d appearances" % [have, ids.size()], "HudTitle"))
	col.add_child(_bar(float(have), float(ids.size())))
	col.add_child(_scroll(grid))
	return col


# --- Game menu ----------------------------------------------------------------------------------------------------------

static func _game_menu(w: Control) -> Control:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	var stack := func() -> Node:
		var b: Variant = UiActions.bridge
		var hud: Node = (b as Node).get("hud") if b != null and is_instance_valid(b) else null
		return hud.get("menu_stack") if hud else null
	var open := func(screen: String) -> void:
		w.call("close")
		var st: Node = stack.call()
		if st == null:
			return
		var p := w.get_tree().get_first_node_in_group(&"player")
		if p and p.has_method("release_mouse_buttons"):
			p.call("release_mouse_buttons")
		w.get_tree().paused = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		if screen == "pause":
			st.call("open_pause")
		else:
			st.call("open_pause")
			st.call("open_screen", screen)
	col.add_child(_button("Resume", func() -> void: w.call("close")))
	col.add_child(_button("Settings", func() -> void: open.call("settings")))
	col.add_child(_button("Controls & keys", func() -> void: open.call("controls")))
	col.add_child(_button("Save game", func() -> void: open.call("save")))
	col.add_child(_button("Load game", func() -> void: open.call("load")))
	var edit := func() -> void:
		w.call("close")
		HudService.set_edit_mode(true)
	col.add_child(_button("Edit HUD layout (F8)", edit))
	col.add_child(_button("Pause menu (quit, title)", func() -> void: open.call("pause")))
	return col


# --- Bags ---------------------------------------------------------------------------------------------------------------

static func _bag(w: Control, cat: String) -> Control:
	var inv := _n(w, "/root/Inventory")
	if inv == null:
		return _missing("The inventory")
	var bag: Array = inv.call("bag")
	var grid := GridContainer.new()
	grid.columns = 8
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	var shown := 0
	for i: int in bag.size():
		var e: Dictionary = bag[i]
		var id := str(e.get("id", ""))
		if cat != "" and str(inv.call("category", id)) != cat:
			continue
		shown += 1
		var slot_id := _slot_for(id, w)
		var tip := _pretty(id)
		if slot_id != "":
			tip += "\nClick to wear (%s)" % _pretty(slot_id)
		var sl := _slot(inv.call("picture", e), 56.0, tip, int(e.get("count", 1)))
		if slot_id != "":
			var idx := i
			var wear := func(ev: InputEvent) -> void:
				if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
					inv.call("equip_from_bag", idx, slot_id)
			sl.gui_input.connect(wear)
		grid.add_child(sl)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	var head := HBoxContainer.new()
	var hl := _label("%d cards" % shown, "HudName")
	hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(hl)
	head.add_child(_button("Sort", func() -> void: inv.call("sort_bag")))
	col.add_child(head)
	if shown == 0:
		col.add_child(_label("Nothing here yet.", "HudDim"))
	col.add_child(_scroll(grid))
	return col


## The gear slot a bag piece goes in: an empty slot that fits first, else the first that fits; "" for non-gear.
static func _slot_for(id: String, w: Control) -> String:
	if Gear.item(id).is_empty():
		return ""
	var roster := _n(w, "/root/CharacterRoster")
	var gear: Dictionary = roster.call("gear_of", _uid(w)) if roster else {}
	var first := ""
	for sid: String in Gear.slot_ids():
		if Gear.fits(id, sid):
			if not gear.has(sid):
				return sid
			if first == "":
				first = sid
	return first


# --- Layout pages (the plan, drawn, for systems that don't exist yet) --------------------------------------------------

static func _layout(_w: Control, layout_id: String, label: String) -> Control:
	var lays: Dictionary = _json(WINDOWS_FILE).get("layouts", {})
	var lay: Dictionary = lays.get(layout_id, {})
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	var banner := _section("", false)
	(banner[1] as VBoxContainer).add_child(_label("%s · not built yet" % label, "HudName"))
	(banner[1] as VBoxContainer).add_child(_label(str(lay.get("note", "Laid out; the system behind it comes later.")), "HudDim", true))
	col.add_child(banner[0])
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	for b: Variant in lay.get("blocks", [["detail", "Content", 1.0]]):
		var ba: Array = b
		var s := _section(str(ba[1]))
		s[0].size_flags_stretch_ratio = float(ba[2])
		s[0].modulate = Color(1, 1, 1, 0.75)
		_ghost(s[1], str(ba[0]))
		row.add_child(s[0])
	col.add_child(row)
	return col


## Faint stand-in contents so a layout reads as a list, a grid, cards, rows or a tree.
static func _ghost(box: VBoxContainer, kind: String) -> void:
	match kind:
		"grid":
			var g := GridContainer.new()
			g.columns = 6
			g.add_theme_constant_override("h_separation", 6)
			g.add_theme_constant_override("v_separation", 6)
			for i: int in 18:
				var sl := _slot(null, 46.0)
				sl.modulate = Color(1, 1, 1, 0.5)
				g.add_child(sl)
			box.add_child(g)
		"cards":
			var r := HBoxContainer.new()
			r.add_theme_constant_override("separation", 8)
			r.size_flags_vertical = Control.SIZE_EXPAND_FILL
			for i: int in 3:
				var c := _section("", true)
				c[0].custom_minimum_size = Vector2(0, 180)
				(c[1] as VBoxContainer).add_child(_slot(null, 64.0))
				(c[1] as VBoxContainer).add_child(_bar(0.0, 1.0))
				r.add_child(c[0])
			box.add_child(r)
		"tree":
			for i: int in 4:
				var r := HBoxContainer.new()
				r.alignment = BoxContainer.ALIGNMENT_CENTER
				r.add_theme_constant_override("separation", 26)
				for j: int in (2 if i % 2 == 0 else 3):
					var sl := _slot(null, 44.0)
					sl.modulate = Color(1, 1, 1, 0.5)
					r.add_child(sl)
				box.add_child(r)
		_:
			for i: int in (5 if kind == "list" else 6):
				var r := HBoxContainer.new()
				r.add_theme_constant_override("separation", 8)
				if kind != "detail":
					var sl := _slot(null, 30.0)
					sl.modulate = Color(1, 1, 1, 0.5)
					r.add_child(sl)
				r.add_child(_bar(0.0, 1.0))
				box.add_child(r)
