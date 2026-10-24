extends PanelContainer
## One card in the Bags window (2026-10-24; Tyler: "can't move items in bag and no descriptions").
## Drag a card onto another to swap them (the same item stacks); left click wears gear; right click uses or wears
## (food, potions and gear), the WoW way. The tooltip describes the item: name, rarity, level, kind, what it is for,
## where it comes from and what it sells for.

var inv: Node = null
var index: int = -1
var item_id: String = ""
var wear_slot: String = ""


func _get_drag_data(_at: Vector2) -> Variant:
	if index < 0:
		return null
	var prev := duplicate(0) as Control
	prev.modulate.a = 0.75
	if get_viewport().gui_is_dragging():
		set_drag_preview(prev)
	else:
		prev.free()   # asked outside a real drag (a test): no preview
	return {"bag_card": index}


func _can_drop_data(_at: Vector2, data: Variant) -> bool:
	return data is Dictionary and (data as Dictionary).has("bag_card") and int((data as Dictionary)["bag_card"]) != index


func _drop_data(_at: Vector2, data: Variant) -> void:
	if inv != null:
		inv.call("move", int((data as Dictionary)["bag_card"]), index)


func _gui_input(ev: InputEvent) -> void:
	var mb := ev as InputEventMouseButton
	if mb == null or not mb.pressed or inv == null:
		return
	if mb.button_index == MOUSE_BUTTON_RIGHT and wear_slot != "":
		inv.call("equip_from_bag", index, wear_slot)
		accept_event()


## The tooltip text for a bag card.
static func describe(inv_node: Node, e: Dictionary, wear: String) -> String:
	var id := str(e.get("id", ""))
	var rec: Dictionary = inv_node.call("item", id) if inv_node else {}
	var st: Dictionary = e.get("state", {}) if e.get("state") is Dictionary else {}
	var lines: Array[String] = []
	lines.append(str(rec.get("name", id)))
	var rar := str(st.get("rarity", rec.get("base_rarity", "")))
	var head: Array[String] = []
	if rar != "":
		head.append("Rarity %s" % rar)
	var lvl := int(st.get("equip_level", rec.get("equip_level", 0)))
	if lvl > 1:
		head.append("Requires level %d" % lvl)
	var cat := str(rec.get("category", inv_node.call("category", id) if inv_node else ""))
	if cat != "":
		head.append(cat.capitalize())
	if not head.is_empty():
		lines.append(" · ".join(head))
	if int(rec.get("base_power", 0)) > 0:
		lines.append("Power %d" % int(rec["base_power"]))
	if int(rec.get("armor", 0)) > 0:
		lines.append("Armour %d" % int(rec["armor"]))
	var use := str(rec.get("use", rec.get("description", "")))
	if use != "":
		lines.append(use)
	var src := str(rec.get("source", ""))
	if src != "":
		lines.append("From: " + src)
	if int(e.get("count", 1)) > 1:
		lines.append("Stack: %d" % int(e["count"]))
	var val := int(rec.get("value_copper", 0))
	if val > 0:
		var eco: Node = inv_node.get_node_or_null(^"/root/Economy") if inv_node else null
		lines.append("Worth: " + (str(eco.call("format_copper", val)) if eco and eco.has_method("format_copper") else "%d copper" % val))
	if wear != "":
		lines.append("Right-click to wear (%s)" % wear.replace("_", " "))
	lines.append("Drag onto another card to swap or stack")
	return "\n".join(lines)
