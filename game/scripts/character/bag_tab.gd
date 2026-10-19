extends Node
## The Character screen's Bag tab (charscreen, Oct 12, 2026): the active character's Bag (autoload Inventory, the
## only owner of the data; this tab only asks it). Left board: category tabs (All, Gear, Weapons, Materials,
## Keepsakes), Sort, a grid of parchment item cards (pictures and counts, no names or stats). Right board: every
## gear slot as a drop target, the chosen card large, and its actions.
## Drag a card onto a slot to equip it, drag a slot back onto the grid to take it off (mouse); or choose a card and
## use the buttons (keys, gamepad). Right-click a card: equip, try on, drop. Try on shows the piece on the stage
## and changes nothing until "Keep it".

const Style := preload("res://scripts/character/character_screen_style.gd")
const Gear := preload("res://scripts/character/gear.gd")
const FitRules := preload("res://scripts/character/fit_rules.gd")
const Kit := preload("res://scripts/ui/ui_kit.gd")
const PICKUP := "res://scripts/inventory/pickup.gd"
const CATEGORIES: Array[String] = ["all", "gear", "weapons", "materials", "keepsakes"]
const CATEGORY_NAMES: Dictionary = {"all": "All", "gear": "Gear", "weapons": "Weapons", "materials": "Materials", "keepsakes": "Keepsakes"}

var screen: Control
var inv: Node
var category: String = "all"
var chosen: int = -1                  ## the chosen card's index in the bag
var trying: Dictionary = {}           ## {"slot", "index"} while trying a piece on
var slot_cards: Dictionary = {}       ## slot id -> Button (drop targets)
var _menu: PopupMenu


func setup(s: Control) -> void:
	screen = s
	inv = get_node(^"/root/Inventory")
	inv.connect("inventory_changed", func(_u: String) -> void:
		if screen.get("tab") == "bag":
			refresh())
	var cats: Container = screen.get_node("%BagCategories")
	for c: String in CATEGORIES:
		var b := Button.new()
		b.name = "cat_" + c
		b.text = CATEGORY_NAMES.get(c, c)
		b.toggle_mode = true
		b.theme_type_variation = "CharTab"
		b.focus_mode = Control.FOCUS_ALL
		b.pressed.connect(set_category.bind(c))
		cats.add_child(b)
	(screen.get_node("%BagSort") as Button).pressed.connect(func() -> void: inv.call("sort_bag"))
	var grid: GridContainer = screen.get_node("%BagGrid")
	grid.columns = Style.BAG_COLUMNS
	grid.set_drag_forwarding(Callable(), _grid_can_drop, _grid_drop)
	for s2: Dictionary in Gear.slots():
		var id := str(s2.get("id", ""))
		var b := _card(Style.BAG_SLOT_SIZE, "CharSlot")
		b.name = "bagslot_" + id
		b.tooltip_text = str(s2.get("label", id))
		b.pressed.connect(func() -> void: equip_chosen(id))
		b.set_drag_forwarding(_slot_drag.bind(id), _slot_can_drop.bind(id), _slot_drop.bind(id))
		screen.get_node("%BagSlots").add_child(b)
		slot_cards[id] = b
	(screen.get_node("%BagEquip") as Button).pressed.connect(func() -> void: equip_chosen(""))
	(screen.get_node("%BagTryOn") as Button).pressed.connect(func() -> void: try_on(chosen))
	(screen.get_node("%BagKeep") as Button).pressed.connect(keep_try_on)
	(screen.get_node("%BagTakeOff") as Button).pressed.connect(end_try_on)
	(screen.get_node("%BagDrop") as Button).pressed.connect(func() -> void: drop(chosen))
	(screen.get_node("%BagSplit") as Button).pressed.connect(func() -> void: split_half(chosen))
	_menu = PopupMenu.new()
	_menu.add_item("Equip", 0)
	_menu.add_item("Try on", 1)
	_menu.add_item("Drop", 2)
	_menu.add_item("Send to stash", 3)      # skills helper (Oct 12, fit): for pieces this character can't wear
	_menu.add_item("Learn its look", 4)
	_menu.id_pressed.connect(_on_menu)
	screen.add_child(_menu)


func _card(sz: Vector2, variation: String) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = sz
	b.theme_type_variation = variation
	b.expand_icon = true
	b.clip_text = true
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	return b


func set_category(c: String) -> void:
	category = c
	refresh()


func refresh() -> void:
	var cats: Container = screen.get_node("%BagCategories")
	for b: Node in cats.get_children():
		(b as Button).button_pressed = str(b.name) == "cat_" + category
	var grid: GridContainer = screen.get_node("%BagGrid")
	for c: Node in grid.get_children():
		grid.remove_child(c)
		c.queue_free()
	var bag: Array = inv.call("bag")
	if chosen >= bag.size():
		chosen = -1
	for i: int in inv.call("indexes_in", category):
		var e: Dictionary = bag[i]
		var b := _card(Style.BAG_CARD_SIZE, "CharSlotOn" if i == chosen else "CharSlot")
		b.name = "bag_%d" % i
		b.icon = inv.call("picture", e)
		b.pressed.connect(choose.bind(i))
		b.gui_input.connect(_card_input.bind(i))
		b.set_drag_forwarding(_card_drag.bind(i), Callable(), Callable())
		var why := str(inv.call("wear_reason", str(e["id"])))
		if why != "":
			# skills helper (Oct 12, fit): a piece this character can't wear: "For <name>" (who can), or the reason
			var who: Dictionary = FitRules.wearer(str(e["id"]), screen.get("roster"), str(screen.get("roster").get("active_uid")))
			var tag := Kit.label("For %s" % str(who["name"]) if not who.is_empty() else why, "CharLater")
			tag.name = "fit_tag"
			tag.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
			tag.position += Vector2(6, 4)
			b.add_child(tag)
			b.tooltip_text = why
		if int(e["count"]) > 1:
			var n := Kit.label("x%d" % int(e["count"]), "CharCardSmall")
			n.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
			n.position -= Vector2(6, 2)
			b.add_child(n)
		grid.add_child(b)
	var g: Dictionary = screen.get("roster").call("gear_of", str(screen.get("roster").get("active_uid")))
	for id: String in slot_cards:
		var sb: Button = slot_cards[id]
		var it := str(g.get(id, ""))
		sb.icon = Gear.picture(it) if it != "" else null
		sb.text = "" if it != "" else str(Gear.slot(id).get("label", id))
		sb.theme_type_variation = "CharSlotOn" if not trying.is_empty() and str(trying["slot"]) == id else "CharSlot"
	var e2: Dictionary = bag[chosen] if chosen >= 0 else {}
	(screen.get_node("%BagChosenPic") as TextureRect).texture = inv.call("picture", e2) if not e2.is_empty() else null
	var info := ""
	if not e2.is_empty():
		var id2 := str(e2["id"])
		info = "%s   ·   %d in this card" % [CATEGORY_NAMES.get(inv.call("category", id2), ""), int(e2["count"])]
		if not Gear.item(id2).is_empty():
			info += "   ·   " + (Style.HAS_3D_MARK if Gear.has_3d(id2) else Style.LATER_MARK)
	(screen.get_node("%BagChosenInfo") as Label).text = info
	var gear_piece := not e2.is_empty() and not Gear.item(str(e2["id"])).is_empty()
	(screen.get_node("%BagEquip") as Button).disabled = not gear_piece
	(screen.get_node("%BagTryOn") as Button).disabled = not gear_piece
	(screen.get_node("%BagDrop") as Button).disabled = e2.is_empty()
	(screen.get_node("%BagSplit") as Button).disabled = e2.is_empty() or int(e2["count"]) < 2
	(screen.get_node("%BagKeep") as Button).visible = not trying.is_empty()
	(screen.get_node("%BagTakeOff") as Button).visible = not trying.is_empty()
	(screen.get_node("%BagCount") as Label).text = "%d cards" % bag.size()
	screen.get_node("%BagPreview").visible = screen.get("tab") == "bag" and not e2.is_empty()


func choose(i: int) -> void:
	chosen = i
	refresh()


func _card_input(event: InputEvent, i: int) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT:
		chosen = i
		refresh()
		var cant := str(inv.call("wear_reason", str((inv.call("bag")[i] as Dictionary)["id"]))) != ""
		_menu.set_item_disabled(_menu.get_item_index(0), cant)
		_menu.set_item_disabled(_menu.get_item_index(3), not cant)
		_menu.set_item_disabled(_menu.get_item_index(4), Gear.item(str((inv.call("bag")[i] as Dictionary)["id"])).is_empty())
		_menu.position = Vector2i(screen.get_viewport().get_mouse_position())
		_menu.popup()


func _on_menu(id: int) -> void:
	match id:
		0:
			equip_chosen("")
		1:
			try_on(chosen)
		2:
			drop(chosen)
		3:
			inv.call("send_to_stash", chosen)
			chosen = -1
			refresh()
		4:
			inv.call("learn_look", chosen)
			chosen = -1
			refresh()


## The first slot the piece fits (main hand before off hand, trinket 1 before 2).
func first_slot(item_id: String) -> String:
	for id: String in Gear.slot_ids():
		if Gear.fits(item_id, id):
			return id
	return ""


## Equips the chosen card (in `slot_id`, or the first slot it fits).
func equip_chosen(slot_id: String) -> bool:
	var bag: Array = inv.call("bag")
	if chosen < 0 or chosen >= bag.size():
		return false
	var id := str((bag[chosen] as Dictionary)["id"])
	var s := slot_id if slot_id != "" else first_slot(id)
	trying = {}
	var ok := s != "" and bool(inv.call("equip_from_bag", chosen, s))
	chosen = -1
	refresh()
	screen.call("refresh")
	return ok


## Shows the card's piece on the stage; nothing changes until keep_try_on().
func try_on(i: int) -> bool:
	var bag: Array = inv.call("bag")
	if i < 0 or i >= bag.size():
		return false
	var id := str((bag[i] as Dictionary)["id"])
	var s := first_slot(id)
	if s == "":
		return false
	trying = {"slot": s, "index": i, "id": id}
	chosen = i
	refresh()
	show_on_stage()
	return true


## The stage during try-on: the character's gear with the tried piece in its slot (a copy; the roster is untouched).
func show_on_stage() -> void:
	var roster: Node = screen.get("roster")
	var uid := str(roster.get("active_uid"))
	var g: Dictionary = (roster.call("gear_of", uid) as Dictionary).duplicate()
	if not trying.is_empty():
		g[str(trying["slot"])] = str(trying["id"])
	var c: Dictionary = roster.call("active")
	var rec: Dictionary = (roster.call("body_record", str(c.get("body", ""))) as Dictionary).duplicate()
	rec["id"] = str(c.get("body", ""))
	var stage: Dictionary = (roster.call("stage_of", uid) as Dictionary).duplicate()
	stage["uid"] = uid
	screen.get("view").call("show_body", rec, g, stage)


func keep_try_on() -> bool:
	if trying.is_empty():
		return false
	chosen = int(trying["index"])
	return equip_chosen(str(trying["slot"]))


func end_try_on() -> void:
	trying = {}
	refresh()
	screen.call("refresh")


## Drops the card on the ground in front of the player (a pickup).
func drop(i: int) -> bool:
	var e: Dictionary = inv.call("take", i, 0)
	if e.is_empty():
		return false
	var p := screen.get("roster").call("player") as Node3D
	if p:
		for _n: int in mini(int(e["count"]), Style.BAG_DROP_MAX_PICKUPS):
			var pk: Node3D = load(PICKUP).new()
			pk.set("item_id", str(e["id"]))
			pk.set("life_left", float((inv.get("drops") as Dictionary).get("pickup_life_s", 120.0)))
			pk.set("radius", 0.0)   # dropped on purpose: picked up again with E only
			p.get_tree().current_scene.add_child(pk)
			pk.global_position = p.global_position - p.global_transform.basis.z * 2.2 + Vector3.UP * 0.3
	chosen = -1
	refresh()
	return true


func split_half(i: int) -> int:
	var bag: Array = inv.call("bag")
	if i < 0 or i >= bag.size():
		return -1
	return int(inv.call("split", i, int(int((bag[i] as Dictionary)["count"]) / 2.0)))


# --- drag and drop ----------------------------------------------------------------------------------------------------

func _card_drag(_at: Vector2, i: int) -> Variant:
	var bag: Array = inv.call("bag")
	if i >= bag.size():
		return null
	var pic := TextureRect.new()
	pic.texture = inv.call("picture", bag[i])
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.size = Style.BAG_CARD_SIZE
	screen.get_node("%BagGrid").set_drag_preview(pic)
	return {"from": "bag", "index": i}


func _slot_drag(_at: Vector2, slot_id: String) -> Variant:
	var g: Dictionary = screen.get("roster").call("gear_of", str(screen.get("roster").get("active_uid")))
	if str(g.get(slot_id, "")) == "":
		return null
	return {"from": "slot", "slot": slot_id}


func _slot_can_drop(_at: Vector2, data: Variant, slot_id: String) -> bool:
	if not (data is Dictionary) or str((data as Dictionary).get("from")) != "bag":
		return false
	var bag: Array = inv.call("bag")
	var i := int((data as Dictionary)["index"])
	return i < bag.size() and Gear.fits(str((bag[i] as Dictionary)["id"]), slot_id)


func _slot_drop(_at: Vector2, data: Variant, slot_id: String) -> void:
	chosen = int((data as Dictionary)["index"])
	equip_chosen(slot_id)


func _grid_can_drop(_at: Vector2, data: Variant) -> bool:
	return data is Dictionary and str((data as Dictionary).get("from")) == "slot"


func _grid_drop(_at: Vector2, data: Variant) -> void:
	inv.call("unequip_to_bag", str((data as Dictionary)["slot"]))
	refresh()
	screen.call("refresh")
