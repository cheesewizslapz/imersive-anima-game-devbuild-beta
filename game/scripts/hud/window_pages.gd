extends RefCounted
## The pages inside HUD windows (world-build, Oct 14, 2026). build(tab, window) makes the page for one tab of
## data/hud/windows.json from its "page" id. Real pages read the game's own systems (CharacterRoster, Inventory,
## AdventureSkills, Economy, UiState, the void glass dungeon's data) and act through them; "layout" pages draw the
## planned layout with a clear "not built yet" banner. Everything is styled by the HUD Theme (no colours here).
## build-1-40 B9 (PROVISIONAL): while an adventure is entered, the Professions window (K) shows the 17 general skills and
## the profession tool slots (_professions), its second tab the class track, its Crafting tab the stations; the
## Currency tab, the Record and the Bags window show the adventure's copper ("1 gold 20 silver").
## build-1-40 C3 (PROVISIONAL): the vendor and trainer window's pages (scripts/hud/widgets/vendor_panel.gd owns the
## state and the actions): "vendor_buy" (stock, then the canon confirmation detail: unit and total price, quantity from
## one, owned amount, use requirement, classes and a comparison with the worn piece), "vendor_sell", "vendor_buyback"
## and "trainer" (class switch with its fee, or the class's tree techniques to learn). Entries and their buttons take
## keyboard and controller focus (named Row_<id>, BuyButton, SellButton, BuybackButton, LearnButton, SwitchButton,
## QtyMinus, QtyPlus, QtyMax) so tests and the pad reach the same controls the mouse does.

const BagSlot := preload("res://scripts/hud/widgets/bag_slot.gd")
const Gear := preload("res://scripts/character/gear.gd")
const SKILLS_FILE := "res://data/skills/adventure_skills.json"
const DUNGEON_FILE := "res://data/dungeons/void_glass_dungeon.json"
const WINDOWS_FILE := "res://data/hud/windows.json"
const ProfessionActions := preload("res://scripts/campaign/profession_actions.gd")   ## build-1-40 B9
const CraftingStation := preload("res://scripts/campaign/crafting_station.gd")       ## build-1-40 B9


static func build(tab: Dictionary, w: Control) -> Control:
	var page_id := str(tab.get("page", "layout"))
	if (page_id.begins_with("vendor_") or page_id == "trainer") and w.has_method("press_buy"):   # build-1-40 C3
		return _trade_page(w, page_id)
	if _campaign_on(w):   # build-1-40 B9: the adventure's own pages
		match str(tab.get("page", "layout")):
			"skills":
				return _professions(w) if str(tab.get("group", "")) != "combat" else _class_page(w)
			"currency":
				return _copper(w)
		if str(tab.get("layout", "")) == "crafting":
			return _crafting(w)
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
		if _campaign_on(w):
			rows.append(["Copper", _copper_text(w)])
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
		var sl := _slot(inv.call("picture", e), 56.0, BagSlot.describe(inv, e, slot_id), int(e.get("count", 1)))
		sl.set_script(BagSlot)   # 2026-10-24: drag to swap/stack, right-click to wear, a full description
		sl.set("inv", inv)
		sl.set("index", i)
		sl.set("item_id", id)
		sl.set("wear_slot", slot_id)
		sl.mouse_filter = Control.MOUSE_FILTER_STOP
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
	if _campaign_on(w):
		_watch_campaign(w)
		var purse := _label(_copper_text(w), "HudNumber")
		purse.name = "Copper"
		head.add_child(purse)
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


# --- the adventure: Professions, copper, crafting (build-1-40 B9, PROVISIONAL) ------------------------------------------

static func _campaign_on(w: Control) -> bool:
	var camp := _n(w, "/root/Campaign")
	return camp != null and bool(camp.call("is_active"))


## Rebuild the open window when the campaign state or the copper changes (once per window).
static func _watch_campaign(w: Control) -> void:
	if w.has_meta(&"b9_watch") or not w.has_method("refresh"):
		return
	w.set_meta(&"b9_watch", true)
	var camp := _n(w, "/root/Campaign")
	if camp and camp.has_signal("state_changed"):
		camp.connect("state_changed", Callable(w, "refresh").unbind(1))
	var eco := _n(w, "/root/Economy")
	if eco and eco.has_signal("copper_changed"):
		eco.connect("copper_changed", Callable(w, "refresh").unbind(2))


static func _copper_text(w: Control) -> String:
	var eco := _n(w, "/root/Economy")
	return str(eco.call("format_copper", int(eco.call("copper")))) if eco else "0 copper"


## The adventure's purse: copper in gold/silver/copper and the latest copper receipts.
static func _copper(w: Control) -> Control:
	var eco := _n(w, "/root/Economy")
	if eco == null:
		return _missing("The economy")
	_watch_campaign(w)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	var top := _section("", false)
	(top[1] as VBoxContainer).add_child(_label("Copper (100 copper = 1 silver, 100 silver = 1 gold)", "HudDim"))
	var big := _label(_copper_text(w), "HudCombat")
	big.name = "CopperTotal"
	(top[1] as VBoxContainer).add_child(big)
	col.add_child(top[0])
	var hist := _section("Recent copper")
	var rec: Dictionary = eco.call("record")
	var cr: Dictionary = rec.get("copper_receipts", {}) if rec.get("copper_receipts") is Dictionary else {}
	var keys: Array = cr.keys()
	keys.reverse()
	if keys.is_empty():
		(hist[1] as VBoxContainer).add_child(_label("Nothing earned or spent yet.", "HudDim"))
	for k: Variant in keys.slice(0, 14):
		var d := int(cr[k])
		(hist[1] as VBoxContainer).add_child(_label("%s%d   %s" % ["+" if d >= 0 else "", d, str(k)], "HudSmall"))
	col.add_child(hist[0])
	return col


## The Professions window (K) during an adventure: the 17 general skills (1-100) with what trains each, and the
## profession tool slots (one owned tool per family, equipped through ProfessionActions.equip_tool, a Campaign command).
static func _professions(w: Control) -> Control:
	var camp := _n(w, "/root/Campaign")
	if camp == null:
		return _missing("The adventure")
	_watch_campaign(w)
	var svc: Node = ProfessionActions.service()
	var col := VBoxContainer.new()
	col.name = "Professions"
	col.add_theme_constant_override("separation", 8)
	var purse := _label("Purse: " + _copper_text(w), "HudDim")
	purse.name = "Copper"
	col.add_child(purse)
	var ts := _section("Profession tools", false)
	(ts[1] as VBoxContainer).add_child(_label("Each resource uses the tool equipped for its family. Combat weapons and ability slots stay unchanged.", "HudDim", true))
	var grid := GridContainer.new()
	grid.name = "ToolSlots"
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	for f: Variant in svc.get("families"):
		var fam := str(f)
		grid.add_child(_label(fam.capitalize(), "HudBody"))
		var ob := OptionButton.new()
		ob.name = "Tool_" + fam
		ob.focus_mode = Control.FOCUS_NONE
		ob.add_item("[Empty]")
		ob.set_item_metadata(0, "")
		var cur := str(svc.call("equipped_tool", fam))
		var owned: Array[String] = svc.call("owned_tools", fam)
		for id: String in owned:
			var rec: Dictionary = (_n(w, "/root/Inventory").call("item", id) as Dictionary) if _n(w, "/root/Inventory") else {}
			ob.add_item("%s (band %d)" % [str(rec.get("name", id)), int(rec.get("material_band", 1))])
			ob.set_item_metadata(ob.item_count - 1, id)
			if id == cur:
				ob.select(ob.item_count - 1)
		if cur == "":
			ob.select(0)
		ob.disabled = owned.is_empty()
		ob.tooltip_text = "None owned yet" if owned.is_empty() else "Owned tools of this family"
		var pick := func(i: int) -> void:
			var r: Dictionary = svc.call("equip_tool", fam, str(ob.get_item_metadata(i)))
			if not bool(r.get("ok", false)):
				ob.select(0 if str(svc.call("equipped_tool", fam)) == "" else ob.selected)
		ob.item_selected.connect(pick)
		grid.add_child(ob)
	(ts[1] as VBoxContainer).add_child(grid)
	col.add_child(ts[0])
	var ss := _section("General skills (1-100)", false)
	(ss[0] as Control).name = "Skills"
	for sid: String in camp.call("general_skill_ids"):
		var g: Dictionary = camp.call("general_skill", sid)
		var row := VBoxContainer.new()
		row.name = "Skill_" + sid
		var head := HBoxContainer.new()
		var nm := _label(str(svc.call("skill_name", sid)), "HudName")
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		head.add_child(nm)
		head.add_child(_label("Level %d / %d" % [int(g.get("level", 1)), int(g.get("cap", 100))], "HudNumber"))
		row.add_child(head)
		var nxt := int(g.get("to_next", 0))
		var cur := int(g.get("xp", 0)) - _level_floor(camp, int(g.get("level", 1)))
		row.add_child(_bar(float(cur), float(cur + nxt)) if nxt > 0 else _bar(1.0, 1.0))
		row.add_child(_label("%d XP · %s" % [int(g.get("xp", 0)), ("%d to next level" % nxt) if nxt > 0 else "capped"], "HudDim"))
		row.add_child(_label(str(svc.call("skill_action", sid)), "HudSmall", true))
		(ss[1] as VBoxContainer).add_child(row)
	col.add_child(ss[0])
	return _scroll(col)


## Cumulative XP at the start of `level` (from Campaign's general curve).
static func _level_floor(camp: Node, level: int) -> int:
	var curve: PackedInt64Array = camp.get("_general_curve")
	return int(curve[level]) if level >= 1 and level < curve.size() else 0


## The second Professions tab during an adventure: the class track (the legacy combat skills do not apply).
static func _class_page(w: Control) -> Control:
	var camp := _n(w, "/root/Campaign")
	_watch_campaign(w)
	var s := _section("Class")
	var lv := int(camp.call("level_of_class")) if camp else 1
	(s[1] as VBoxContainer).add_child(_label("Class level %d" % lv, "HudName"))
	(s[1] as VBoxContainer).add_child(_label("%d class XP" % (int(camp.call("class_xp_total")) if camp else 0), "HudNumber"))
	(s[1] as VBoxContainer).add_child(_label("During the adventure combat progress is the class level; the old combat skills do not gain XP.", "HudDim", true))
	return s[0]


## The Crafting tab during an adventure: the ten station kinds, their skills and recipe counts, and where they stand.
static func _crafting(w: Control) -> Control:
	_watch_campaign(w)
	var svc: Node = ProfessionActions.service()
	var col := VBoxContainer.new()
	col.name = "Crafting"
	col.add_theme_constant_override("separation", 6)
	col.add_child(_label("Craft at a station: Use it to see its recipes. Every station kind stands in the Old Crown Ford public workshop; the family hearth and bench stand outside the homestead gate.", "HudDim", true))
	for k: String in CraftingStation.station_kinds():
		var sk: PackedStringArray = []
		for sid: String in (svc.get("skill_names") as Dictionary).keys():
			if CraftingStation.stations_for_skill(sid).has(k):
				sk.append(str(svc.call("skill_name", sid)))
		col.add_child(_label("%s — %s · %d recipes" % [k.capitalize(), ", ".join(sk), CraftingStation.recipes_at(k).size()], "HudBody", true))
	return _scroll(col)


# --- the vendor and trainer window (build-1-40 C3, PROVISIONAL) --------------------------------------------------------

## A list entry or action button that takes keyboard and controller focus (the window's own buttons do not).
static func _nav_button(nm: String, text: String, cb: Callable, tip: String = "") -> Button:
	var b := Button.new()
	b.name = nm
	b.text = text
	b.theme_type_variation = "HudMicro"
	b.focus_mode = Control.FOCUS_ALL
	b.tooltip_text = tip
	b.custom_minimum_size = Vector2(0, 34)
	b.pressed.connect(cb)
	return b


## One list entry: a swatch (the item's picture or colour), the name and a right-hand value, inside a focusable button.
static func _entry(nm: String, title: String, value: String, swatch: Control, picked: bool, cb: Callable, dim: bool = false) -> Button:
	var b := _nav_button(nm, "", cb)
	b.toggle_mode = true
	b.button_pressed = picked
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 6.0
	row.offset_right = -8.0
	row.add_theme_constant_override("separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if swatch != null:
		row.add_child(swatch)
	var t := _label(title, "HudBody")
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	t.clip_text = true
	row.add_child(t)
	var v := _label(value, "HudNumber")
	v.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(v)
	b.add_child(row)
	if dim:
		b.modulate = Color(1, 1, 1, 0.6)
	return b


## The item's picture, else a square of its catalog colour.
static func _swatch(w: Control, id: String) -> Control:
	var inv := _n(w, "/root/Inventory")
	var tex: Texture2D = inv.call("picture", {"id": id}) if inv else null
	if tex != null:
		var t := TextureRect.new()
		t.texture = tex
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.custom_minimum_size = Vector2(24, 24)
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return t
	var rec: Dictionary = inv.call("item", id) if inv else {}
	var c := ColorRect.new()
	var col: Array = rec.get("colour", []) if rec.get("colour") is Array else []
	c.color = Color(float(col[0]), float(col[1]), float(col[2])) if col.size() >= 3 else Color(0.6, 0.6, 0.6)
	c.custom_minimum_size = Vector2(18, 18)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


static func _fmt_copper(w: Control, n: int) -> String:
	var eco := _n(w, "/root/Economy")
	return str(eco.call("format_copper", n)) if eco else "%d copper" % n


static func _trade_uid(w: Control) -> String:
	var camp := _n(w, "/root/Campaign")
	return str(camp.call("character_uid")) if camp and camp.has_method("character_uid") else ""


static func _have_copper(w: Control) -> int:
	var eco := _n(w, "/root/Economy")
	return int(eco.call("copper", _trade_uid(w))) if eco else 0


## The header (who you trade with, your purse), the last result line, then the tab's page.
static func _trade_page(w: Control, page: String) -> Control:
	_watch_campaign(w)
	var col := VBoxContainer.new()
	col.name = "Trade"
	col.add_theme_constant_override("separation", 6)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	var vid := str(w.get("vendor_id"))
	var row: Dictionary = w.call("role_row", vid if vid != "" else str(w.get("trainer_id")))
	var who := ""
	if vid != "":
		who = "%s · %s" % [str(row.get("stock_group", "")).capitalize(), str(row.get("greeting", ""))]
	else:
		who = "Teaches the %s path. Switching keeps your level and refunds your class points." % str(row.get("class_name", ""))
	var gl := _label(who, "HudDim", true)
	gl.name = "Greeting"
	head.add_child(gl)
	var purse := _label("Purse: " + _fmt_copper(w, _have_copper(w)), "HudNumber")
	purse.name = "Copper"
	head.add_child(purse)
	col.add_child(head)
	var msg := str(w.get("message"))
	if msg != "":
		var ml := _label(msg, "HudBody" if bool(w.get("message_ok")) else "HudError", true)
		ml.name = "Message"
		col.add_child(ml)
	var body: Control
	match page:
		"vendor_buy":
			body = _vendor_buy(w)
		"vendor_sell":
			body = _vendor_sell(w)
		"vendor_buyback":
			body = _vendor_buyback(w)
		_:
			body = _trainer(w)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(body)
	return col


## A list (scrolling, takes the free height) above a detail box.
static func _list_and_detail(list: VBoxContainer, detail: Control) -> Control:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	list.add_theme_constant_override("separation", 3)
	var s := _scroll(list)
	s.follow_focus = true
	s.custom_minimum_size.y = 200.0
	col.add_child(s)
	col.add_child(detail)
	return col


static func _qty_row(w: Control, max_n: int) -> HBoxContainer:
	var q := int(w.get("qty"))
	var mx := maxi(max_n, 1)
	var row := HBoxContainer.new()
	row.name = "Quantity"
	row.add_theme_constant_override("separation", 6)
	row.add_child(_label("Quantity", "HudDim"))
	var minus := _nav_button("QtyMinus", "-", func() -> void: w.call("set_qty", q - 1), "One less")
	minus.custom_minimum_size.x = 34.0
	minus.disabled = q <= 1
	row.add_child(minus)
	var n := _label(str(q), "HudNumber")
	n.name = "QtyValue"
	n.custom_minimum_size.x = 36.0
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(n)
	var plus := _nav_button("QtyPlus", "+", func() -> void: w.call("set_qty", q + 1), "One more")
	plus.custom_minimum_size.x = 34.0
	plus.disabled = q >= mx
	row.add_child(plus)
	var most := _nav_button("QtyMax", "Max", func() -> void: w.call("set_qty", mx), "As many as possible (%d)" % mx)
	most.disabled = q >= mx
	row.add_child(most)
	return row


## Two columns of "what: value" lines ([what, value, optional theme variation]).
static func _facts(rows: Array) -> GridContainer:
	var g := GridContainer.new()
	g.name = "Facts"
	g.columns = 2
	g.add_theme_constant_override("h_separation", 16)
	g.add_theme_constant_override("v_separation", 3)
	for r: Variant in rows:
		var a: Array = r
		g.add_child(_label(str(a[0]), "HudDim"))
		g.add_child(_label(str(a[1]), str(a[2]) if a.size() > 2 else "HudNumber", str(a[1]).length() > 40))
	return g


static func _vendor_buy(w: Control) -> Control:
	var vend := _n(w, "/root/Vendors")
	var inv := _n(w, "/root/Inventory")
	var vid := str(w.get("vendor_id"))
	var sel := str(w.get("selected"))
	var list := VBoxContainer.new()
	list.name = "Stock"
	var stock: Array = vend.call("campaign_stock", vid) if vend else []
	for r: Variant in stock:
		var rd: Dictionary = r
		var id := str(rd.get("item", ""))
		var rec: Dictionary = inv.call("item", id) if inv else {}
		var pick := func() -> void: w.call("select", id)
		list.add_child(_entry("Row_" + id, str(rec.get("name", id)), _fmt_copper(w, int(rd.get("price_copper", rd.get("price", 0)))),
			_swatch(w, id), id == sel, pick))
	if stock.is_empty():
		list.add_child(_label("This vendor has nothing to sell right now.", "HudDim"))
	var ds := _section("", false)
	(ds[0] as Control).name = "Detail"
	var box: VBoxContainer = ds[1]
	if sel == "" or vend == null:
		box.add_child(_label("Choose an item to see its price before buying.", "HudDim", true))
		return _list_and_detail(list, ds[0])
	var q: Dictionary = vend.call("quote", vid, sel, int(w.get("qty")), _trade_uid(w))
	if not bool(q.get("ok", false)):
		box.add_child(_label(str(w.call("reason_text", str(q.get("reason", "")))), "HudError", true))
		return _list_and_detail(list, ds[0])
	var rec_s: Dictionary = inv.call("item", sel) if inv else {}
	box.add_child(_label(str(q.get("name", sel)), "HudName"))
	var have := int(q.get("copper", 0))
	var unit := maxi(int(q.get("unit", 0)), 0)
	var afford := mini(floori(float(have) / float(unit)), 200) if unit > 0 else 200
	box.add_child(_qty_row(w, afford))
	var facts: Array = [["Price each", _fmt_copper(w, unit)],
		["Total", str(q.get("total_text", "")), "HudNumber" if int(q.get("total", 0)) <= have else "HudError"],
		["You have", "%d" % int(q.get("owned", 0))]]
	var req := str(q.get("requirement", ""))
	if req != "":
		facts.append(["Use", req, "HudBody" if bool(q.get("use_ok", true)) else "HudError"])
	if rec_s.get("allowed_classes") is Array:
		facts.append(["Classes", ", ".join(PackedStringArray(rec_s["allowed_classes"] as Array)), "HudBody"])
	var cmp := _compare(w, rec_s)
	if cmp != "":
		facts.append(["Compare", cmp, "HudBody"])
	box.add_child(_facts(facts))
	box.add_child(_nav_button("BuyButton", "Buy %d for %s" % [int(q.get("count", 1)), str(q.get("total_text", ""))], func() -> void: w.call("press_buy")))
	return _list_and_detail(list, ds[0])


## The canon comparison before buying gear: the piece worn in that slot now ("" for anything that is not worn).
static func _compare(w: Control, rec: Dictionary) -> String:
	var slot := str(rec.get("slot", ""))
	if slot == "":
		return ""
	var roster := _n(w, "/root/CharacterRoster")
	var inv := _n(w, "/root/Inventory")
	var gear: Dictionary = roster.call("gear_of", _trade_uid(w)) if roster else {}
	var worn := str(gear.get(slot, ""))
	var mine := "power %d, armor %d" % [int(rec.get("base_power", 0)), int(rec.get("armor", 0))]
	if worn == "":
		return "This: %s. Worn in %s: nothing." % [mine, _pretty(slot)]
	var wr: Dictionary = inv.call("item", worn) if inv else {}
	return "This: %s. Worn: %s (power %d, armor %d)." % [mine, str(wr.get("name", _pretty(worn))), int(wr.get("base_power", 0)), int(wr.get("armor", 0))]


static func _vendor_sell(w: Control) -> Control:
	var vend := _n(w, "/root/Vendors")
	var inv := _n(w, "/root/Inventory")
	var eco := _n(w, "/root/Economy")
	var vid := str(w.get("vendor_id"))
	var sel := str(w.get("selected"))
	var uid := _trade_uid(w)
	var list := VBoxContainer.new()
	list.name = "Bag"
	var seen: Dictionary = {}
	var kept := 0
	var bag: Array = inv.call("bag", uid) if inv else []
	for e: Variant in bag:
		var id := str((e as Dictionary).get("id", ""))
		if seen.has(id):
			continue
		seen[id] = true
		var each := int(vend.call("copper_sell_price", vid, id)) if vend else 0
		if each <= 0:
			kept += 1
			continue
		var n := int(eco.call("count_item", id, uid)) if eco else 0
		var rec: Dictionary = inv.call("item", id)
		var pick := func() -> void: w.call("select", id)
		list.add_child(_entry("Row_" + id, "%s  x%d" % [str(rec.get("name", id)), n], "%s each" % _fmt_copper(w, each), _swatch(w, id), id == sel, pick))
	if list.get_child_count() == 0:
		list.add_child(_label("Nothing in your bags that this vendor buys.", "HudDim", true))
	if kept > 0:
		list.add_child(_label("%d other kinds are not bought here (keepsakes, personal quest objects and untradeable items never are)." % kept, "HudSmall", true))
	var ds := _section("", false)
	(ds[0] as Control).name = "Detail"
	var box: VBoxContainer = ds[1]
	var each_s := int(vend.call("copper_sell_price", vid, sel)) if vend and sel != "" else 0
	var owned := int(eco.call("count_item", sel, uid)) if eco and sel != "" else 0
	if sel == "" or each_s <= 0 or owned <= 0:
		box.add_child(_label("Choose something from your bags to sell. Sales can be bought back for 60 minutes.", "HudDim", true))
		return _list_and_detail(list, ds[0])
	var q := mini(int(w.get("qty")), owned)
	box.add_child(_label(str((inv.call("item", sel) as Dictionary).get("name", sel)), "HudName"))
	box.add_child(_qty_row(w, owned))
	box.add_child(_facts([["Paid each", _fmt_copper(w, each_s)], ["You receive", _fmt_copper(w, each_s * q)], ["You have", "%d" % owned]]))
	box.add_child(_nav_button("SellButton", "Sell %d for %s" % [q, _fmt_copper(w, each_s * q)], func() -> void: w.call("press_sell")))
	return _list_and_detail(list, ds[0])


static func _vendor_buyback(w: Control) -> Control:
	var vend := _n(w, "/root/Vendors")
	var inv := _n(w, "/root/Inventory")
	var sel := str(w.get("selected"))
	var list := VBoxContainer.new()
	list.name = "Buyback"
	var slots: Array = vend.call("buyback_list") if vend else []
	slots.reverse()   # newest first
	var now := int(Time.get_unix_time_from_system() * 1000.0)
	var chosen: Dictionary = {}
	for s: Variant in slots:
		var sd: Dictionary = s
		var sid := str(sd.get("id", ""))
		var item := str(sd.get("item", ""))
		var rec: Dictionary = inv.call("item", item) if inv else {}
		var mins := maxi(ceili(float(int(sd.get("until_ms", 0)) - now) / 60000.0), 0)
		var pick := func() -> void: w.call("select", sid)
		list.add_child(_entry("Row_" + sid, "%s  x%d" % [str(rec.get("name", item)), int(sd.get("count", 1))],
			"%s · %d min left" % [_fmt_copper(w, int(sd.get("paid", 0))), mins], _swatch(w, item), sid == sel, pick))
		if sid == sel:
			chosen = sd
	if slots.is_empty():
		list.add_child(_label("Nothing sold in the last 60 minutes.", "HudDim"))
	var ds := _section("", false)
	(ds[0] as Control).name = "Detail"
	var box: VBoxContainer = ds[1]
	if chosen.is_empty():
		box.add_child(_label("Your last 10 sales can be bought back for exactly what you were paid, for 60 minutes.", "HudDim", true))
		return _list_and_detail(list, ds[0])
	var paid := int(chosen.get("paid", 0))
	var cname := str((inv.call("item", str(chosen.get("item", ""))) as Dictionary).get("name", "")) if inv else ""
	box.add_child(_label("%s  x%d" % [cname, int(chosen.get("count", 1))], "HudName"))
	box.add_child(_facts([["Price", _fmt_copper(w, paid), "HudNumber" if paid <= _have_copper(w) else "HudError"]]))
	box.add_child(_nav_button("BuybackButton", "Buy back for %s" % _fmt_copper(w, paid), func() -> void: w.call("press_buyback")))
	return _list_and_detail(list, ds[0])


static func _trainer(w: Control) -> Control:
	var ads := _n(w, "/root/AdventureSkills")
	var au: Node = ads.call("combat") as Node if ads and ads.has_method("combat") else null
	if au == null:
		return _missing("Class training")
	var teach := str(w.call("trainer_class"))
	var mine := str(au.call("class_id"))
	var t_info: Dictionary = au.call("class_info", teach) if teach != "" else {}
	var m_info: Dictionary = au.call("class_info", mine)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	col.add_child(_label("You: %s, class level %d" % [str(m_info.get("name", "no class")), int(au.call("level"))], "HudName"))
	if teach == "":
		col.add_child(_label("This trainer has no class to teach.", "HudDim"))
		return col
	if teach != mine:
		var ss := _section("Switch to %s" % str(t_info.get("name", teach)), false)
		(ss[0] as Control).name = "Detail"
		var box: VBoxContainer = ss[1]
		var fee := int(au.call("class_change_fee"))
		box.add_child(_label("Your level and XP stay. Every class point is refunded and the %s techniques replace yours; your aura and primed techniques end. The new resource is %s." % [str(t_info.get("name", teach)), str(t_info.get("resource", ""))], "HudBody", true))
		box.add_child(_facts([["Fee", _fmt_copper(w, fee), "HudNumber" if fee <= _have_copper(w) else "HudError"]]))
		var confirm := bool(w.get("confirm_switch"))
		box.add_child(_nav_button("SwitchButton", ("Confirm: pay %s" % _fmt_copper(w, fee)) if confirm else "Switch class", func() -> void: w.call("press_switch")))
		col.add_child(ss[0])
		var pv := VBoxContainer.new()
		for id: Variant in t_info.get("abilities", []):
			var ab: Dictionary = au.call("ability", str(id))
			pv.add_child(_label("%s · level %d · %s" % [str(ab.get("name", id)), int(ab.get("level", 1)), str(ab.get("kind", ""))], "HudSmall"))
		var ps := _section("What a %s learns" % str(t_info.get("name", teach)))
		(ps[1] as VBoxContainer).add_child(_scroll(pv))
		col.add_child(ps[0])
		return col
	var sel := str(w.get("selected"))
	col.add_child(_label("Class points: %d free of %d (one at every even level)" % [int(au.call("points_free")), int(au.call("points_total"))], "HudNumber"))
	var list := VBoxContainer.new()
	list.name = "Techniques"
	var lv := int(au.call("level"))
	for id: Variant in m_info.get("abilities", []):
		var aid := str(id)
		var ab: Dictionary = au.call("ability", aid)
		var need := int(ab.get("level", 1))
		if str(ab.get("kind", "")) != "tree":
			list.add_child(_label("%s · granted at level %d%s" % [str(ab.get("name", aid)), need, "" if lv >= need else " (not yet)"], "HudSmall"))
			continue
		var pick := func() -> void: w.call("select", aid)
		list.add_child(_entry("Row_" + aid, str(ab.get("name", aid)), "rank %d/%d · level %d" % [int(au.call("rank", aid)), int(ab.get("ranks", 1)), need],
			null, aid == sel, pick, lv < need))
	var ds := _section("", false)
	(ds[0] as Control).name = "Detail"
	var dbox: VBoxContainer = ds[1]
	var abs_row: Dictionary = au.call("ability", sel) if sel != "" else {}
	if abs_row.is_empty():
		dbox.add_child(_label("Choose a technique to learn its next rank with a class point.", "HudDim", true))
	else:
		var need_s := int(abs_row.get("level", 1))
		dbox.add_child(_label(str(abs_row.get("name", sel)), "HudName"))
		dbox.add_child(_label(str(abs_row.get("effect", "")), "HudBody", true))
		dbox.add_child(_facts([["Rank", "%d of %d" % [int(au.call("rank", sel)), int(abs_row.get("ranks", 1))]],
			["Needs level", str(need_s), "HudNumber" if lv >= need_s else "HudError"]]))
		dbox.add_child(_nav_button("LearnButton", "Learn the next rank (1 class point)", func() -> void: w.call("press_learn")))
	col.add_child(_list_and_detail(list, ds[0]))
	return col
