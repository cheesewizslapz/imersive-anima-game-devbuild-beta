extends RefCounted
## Tyler's woodland set (build-1-40 C5, Claude, 2026-10-20, PROVISIONAL): the battle-axe, the chain blades, the hatchet
## (GatherAxe) and the pickaxe he made on 2026-10-19 (res://assets/art/woodland_set/, copied from his Documents exports;
## originals untouched). Data: res://data/campaign/catalog/woodland_set.json, an overlay on the canon-mirror catalog
## (items_campaign / recipes_campaign stay byte-for-byte canon: tests canon_data and professions count them).
## register() puts the overlay into the live stores, once per process:
##   - item records into Inventory._loot (the Bag, tooltips, grants) and, for the two weapons, Gear's canon item map
##     (paper doll, equip) with "model" = an equip wrapper scene in the stand-in gear frame;
##   - REC_WL_AXE / REC_WL_PICK into CraftingStation's recipe book (family bench, Crafting SK05 10);
##   - the pickup models into ArtRegistry.extra_pickups.
## No abilities and no combat changes (Tyler, 2026-10-20): the weapons only add equippable items; the source files'
## animation clips are never played.
## The D13 boss drop rule (Tyler, 2026-10-20) is data in data/economy/drops.json LOOT_D13 grant.woodland_set and is
## rolled by roll_d13(); Drops.roll_campaign does not call it yet (open problem: a one-line hook in drops.gd).

const DATA := "res://data/campaign/catalog/woodland_set.json"
const ArtRegistry := preload("res://scripts/campaign/art_registry.gd")
const CraftingStation := preload("res://scripts/campaign/crafting_station.gd")
const Gear := preload("res://scripts/character/gear.gd")
const D13_TABLE := "LOOT_D13"

static var _data: Dictionary = {}
static var _registered: bool = false


static func data() -> Dictionary:
	if _data.is_empty() and FileAccess.file_exists(DATA):
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA))
		if v is Dictionary:
			_data = v
	return _data


static func item_ids() -> Array[String]:
	var out: Array[String] = []
	for it: Variant in data().get("items", []):
		out.append(str((it as Dictionary).get("id", "")))
	return out


static func recipe_ids() -> Array[String]:
	var out: Array[String] = []
	for r: Variant in data().get("recipes", []):
		out.append(str((r as Dictionary).get("id", "")))
	return out


## The in-hand belt model for a tool family ("AXE" / "PICK"): {art_id, path, grip [x,y,z], tip [x,y,z], yaw_deg, scale}
## in the source GLB frame, {} when there is none or its file is missing.
static func belt_fit(family: String) -> Dictionary:
	var b: Dictionary = data().get("belt", {}) if data().get("belt") is Dictionary else {}
	var f: Variant = b.get(family)
	if not (f is Dictionary) or not ResourceLoader.exists(str((f as Dictionary).get("path", ""))):
		return {}
	return f


## Puts the overlay into Inventory, Gear and CraftingStation (idempotent; returns the number of records added now).
static func register() -> int:
	var n := 0
	var tree := Engine.get_main_loop() as SceneTree
	var inv: Node = tree.root.get_node_or_null(^"Inventory") if tree else null
	var loot: Variant = inv.get("_loot") if inv else null
	var canon: Variant = Gear.canon_items()
	for it: Variant in data().get("items", []):
		var d: Dictionary = it
		var id := str(d.get("id", ""))
		if loot is Dictionary and not (loot as Dictionary).has(id):
			(loot as Dictionary)[id] = d
			n += 1
		if d.has("slot") and canon is Dictionary and not (canon as Dictionary).has(id):
			(canon as Dictionary)[id] = d
			n += 1
	var pk: Variant = data().get("pickups", {})
	if pk is Dictionary:
		for pid: Variant in (pk as Dictionary).keys():
			ArtRegistry.extra_pickups[str(pid)] = str((pk as Dictionary)[pid])
	n += _register_recipes()
	_registered = true
	return n


static func _register_recipes() -> int:
	CraftingStation.recipe("")   # loads the canon book first (its loader skips a non-empty book)
	var book: Dictionary = CraftingStation._recipes
	var order: Array[String] = CraftingStation._order
	var skills: Dictionary = CraftingStation._station_skills
	var n := 0
	for r: Variant in data().get("recipes", []):
		var d: Dictionary = r
		var id := str(d.get("id", ""))
		if id == "" or book.has(id):
			continue
		book[id] = d
		order.append(id)
		var st := str(d.get("station", ""))
		if not skills.has(st):
			skills[st] = []
		if not (skills[st] as Array).has(str(d.get("skill", ""))):
			(skills[st] as Array).append(str(d.get("skill", "")))
		n += 1
	if n > 0:
		order.sort_custom(func(a: String, b: String) -> bool:
			var ra: Dictionary = book[a]
			var rb: Dictionary = book[b]
			if int(ra.get("skill_level", 1)) != int(rb.get("skill_level", 1)):
				return int(ra.get("skill_level", 1)) < int(rb.get("skill_level", 1))
			return a < b)
	return n


static func registered() -> bool:
	return _registered


# --- D13 boss drop -------------------------------------------------------------------------------------------------------

## The LOOT_D13 grant.woodland_set block of data/economy/drops.json ({} when absent).
static func d13_rule() -> Dictionary:
	var tree := Engine.get_main_loop() as SceneTree
	var dr: Node = tree.root.get_node_or_null(^"Drops") if tree else null
	var t: Dictionary = {}
	if dr and dr.has_method("table"):
		t = dr.call("table", D13_TABLE)
	else:
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/economy/drops.json"))
		if v is Dictionary:
			t = ((v as Dictionary).get("tables", {}) as Dictionary).get(D13_TABLE, {})
	var g: Dictionary = t.get("grant", {}) if t.get("grant") is Dictionary else {}
	return g.get("woodland_set", {}) if g.get("woodland_set") is Dictionary else {}


## "CL01" or "Warrior" -> "Warrior".
static func class_name_of(class_id: String) -> String:
	var m: Dictionary = data().get("class_names", {})
	return str(m.get(class_id, class_id))


## True once this adventure has had its guaranteed first-clear woodland weapon (Campaign flag, so a checkpoint load
## rolls it back with the rest of the story).
static func first_clear_done() -> bool:
	var tree := Engine.get_main_loop() as SceneTree
	var camp: Node = tree.root.get_node_or_null(^"Campaign") if tree else null
	var key := str(d13_rule().get("first_clear_flag", "woodland_set_d13_first_clear"))
	return camp != null and bool(camp.call("flag", key))


## Rolls the woodland part of a D13 boss kill. Returns {"items": [{"id", "count", "state"}], "flag": flag to set in the
## same Campaign submit ("" = none), "first_clear": bool}.
##   first clear (first_clear true): exactly one weapon, matched to the class (class_pick; classes neither weapon form
##   allows get class_pick._other, PROVISIONAL);
##   later clears: each weapon independently at later_chance_each (15%).
## Every weapon is rarity C at equip level 10 (per-instance state, as the catalog note says).
static func roll_d13(class_id: String, first_clear: bool, rng: RandomNumberGenerator, rule: Dictionary = {}) -> Dictionary:
	var ru: Dictionary = rule if not rule.is_empty() else d13_rule()
	var out := {"items": [], "flag": "", "first_clear": first_clear}
	if ru.is_empty():
		return out
	var state := {"rarity": str(ru.get("rarity", "C")), "equip_level": int(ru.get("equip_level", 10))}
	var items: Array = out["items"]
	if first_clear:
		var pick: Dictionary = ru.get("class_pick", {})
		var cname := class_name_of(class_id)
		var pick_id := str(pick.get(cname, pick.get("_other", "")))
		if pick_id != "":
			items.append({"id": pick_id, "count": 1, "state": state.duplicate()})
		out["flag"] = str(ru.get("first_clear_flag", "woodland_set_d13_first_clear"))
		return out
	var each: Dictionary = ru.get("later_chance_each", {})
	for wid: Variant in each.keys():
		if rng.randf() < float(each[wid]):
			items.append({"id": str(wid), "count": 1, "state": state.duplicate()})
	return out
