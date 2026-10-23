extends RefCounted
## Gear data and fitting (charscreen, Oct 12, 2026). Reads data/gear/slots.json (the paper-doll slots) and
## data/gear/items.json (one record per gear piece: id, slot, picture, model when a 3D file exists, fit for the
## future per-species fitting). No names or stats anywhere (pictures and slot only).
## apply() puts a character's gear on a body: weapons with a 3D file swap into the hand they are equipped in (main
## hand = right, off hand = left, sized to the body's height); an empty hand gets the body's own weapon back;
## armour pieces have no 3D files yet and change nothing on the body.
## merge v3.4 (Oct 12): a held item with no 3D model shows the plain stand-in of its kind (assets/gear/standins/), so a
## pick always changes what is in the hand; only an empty slot gives the body's own weapon back.
## build-1-40 B0-data (Oct 20): item() also resolves the canon campaign equipment (the EQ_* weapons and armour and the
## TRINKET_* pieces in data/campaign/catalog/items_campaign.json, every record whose "slot" a paper-doll slot accepts), so
## the Bag can equip them. items() stays the legacy list (starting kit, Gear picker, collection page are unchanged);
## canon_items() lists the canon pieces. A legacy id always wins over a canon one. Tools (TOOL_*) have no paper-doll
## slot: they are profession tools, not gear here.

const SLOTS := "res://data/gear/slots.json"
const ITEMS := "res://data/gear/items.json"
const CANON_ITEMS := "res://data/campaign/catalog/items_campaign.json"
const STANDINS := "res://assets/gear/standins/%s.tscn"
const STANDIN_KINDS: Array[String] = ["sword", "axe", "hammer", "bow", "staff", "shield", "gauntlet"]
const STANDIN_HEIGHT := 2.05   ## the stand-ins are made for a 2.05 m body and scaled by height like the real items

static var _slots: Array = []
static var _items: Dictionary = {}
static var _canon: Dictionary = {}
static var _canon_loaded: bool = false


static func _json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(path)) != OK or not (j.data is Dictionary):
		return {}
	return j.data


static func slots() -> Array:
	if _slots.is_empty():
		_slots = _json(SLOTS).get("slots", [])
	return _slots


static func slot(id: String) -> Dictionary:
	for s: Dictionary in slots():
		if str(s.get("id", "")) == id:
			return s
	return {}


static func slot_ids() -> Array[String]:
	var out: Array[String] = []
	for s: Dictionary in slots():
		out.append(str(s.get("id", "")))
	return out


static func items() -> Dictionary:
	if _items.is_empty():
		for it: Dictionary in _json(ITEMS).get("items", []):
			_items[str(it.get("id", ""))] = it
	return _items


## The canon campaign pieces a paper-doll slot can hold (id -> items_campaign record), read once.
static func canon_items() -> Dictionary:
	if not _canon_loaded:
		_canon_loaded = true
		var accepted := {}
		for s: Dictionary in slots():
			for a: Variant in s.get("accepts", []):
				accepted[str(a)] = true
		for v: Variant in _json(CANON_ITEMS).get("items", []):
			if v is Dictionary and accepted.has(str((v as Dictionary).get("slot", ""))):
				_canon[str((v as Dictionary).get("id", ""))] = v
	return _canon


static func is_canon(id: String) -> bool:
	return not items().has(id) and canon_items().has(id)


static func item(id: String) -> Dictionary:
	var it: Dictionary = items().get(id, {})
	return it if not it.is_empty() else canon_items().get(id, {})


static func has_3d(id: String) -> bool:
	var m := str(item(id).get("model", ""))
	return m != "" and ResourceLoader.exists(m)


## The item's kind for its stand-in ("sword" when it names none or an unknown one).
static func kind_of(id: String) -> String:
	var k := str(item(id).get("kind", ""))
	return k if STANDIN_KINDS.has(k) else "sword"


## The stand-in scene for an item with no 3D model ("" when the item is unknown).
static func standin_path(id: String) -> String:
	return "" if item(id).is_empty() else STANDINS % kind_of(id)


static func fits(item_id: String, slot_id: String) -> bool:
	var it := item(item_id)
	return not it.is_empty() and (slot(slot_id).get("accepts", []) as Array).has(str(it.get("slot", "")))


## The item ids a slot can hold, 3D ones first, then by id.
static func items_for(slot_id: String) -> Array[String]:
	var out: Array[String] = []
	for id: String in items():
		if fits(id, slot_id):
			out.append(id)
	out.sort_custom(func(a: String, b: String) -> bool:
		return (has_3d(a) and not has_3d(b)) or (has_3d(a) == has_3d(b) and a < b))
	return out


static func picture(id: String) -> Texture2D:
	var p := str(item(id).get("picture", ""))
	return load(p) as Texture2D if p != "" and ResourceLoader.exists(p) else null


## A weapon entry like the character records' "weapons" ones, for this item in this hand on this body. A body with a
## `weapon_grip` (its own fist point and handle axes, set per hand size) puts the handle in its closed fist; the item's
## own offset is for the body it was made for and is only scaled by height on bodies without one.
static func weapon_spec(item_id: String, side: String, body_height: float, body_grip: Dictionary = {}) -> Dictionary:
	var it := item(item_id)
	var g: Dictionary = it.get("grip", {})
	var model := str(it.get("model", ""))
	var standin := not has_3d(item_id)
	if standin:   # merge v3.4: no 3D file yet -> the plain stand-in of its kind, made for a 2.05 m body
		model = standin_path(item_id)
	var k := body_height / maxf(float(g.get("made_for_height_m", STANDIN_HEIGHT if standin else body_height)), 0.1)
	var off: Array = body_grip.get("gear_offset_" + side, body_grip.get("offset", []))
	if off.size() < 3:
		var o: Array = g.get("offset", [0, 0, 0])
		off = [float(o[0]) * k, float(o[1]) * k, float(o[2]) * k]
	# Oct 15 overnight: a body whose own weapons are built along another axis (Warrior Orange's katanas run along Z) has
	# its own gear grip: handle along +Y through the fist hollow, head toward the knuckles (tests/combat/grip_shots.gd).
	var rot: Variant = body_grip.get("gear_rotation_" + side, body_grip.get("rotation_" + side, g.get("rotation_" + side, [0, 0, 0])))
	var trail_d: Dictionary = g.get("trail", {})
	return {"name": item_id, "file": model, "standin": standin, "hand": "RightHand" if side == "right" else "LeftHand",
		"offset": off, "rotation": rot, "scale": float(g.get("scale", 1.0)) * k,
		"standin_length": 1.0 * k, "trail": trail_d}


## Puts `gear` (slot id -> item id) on an avatar (scripts/avatar/avatar.gd). Returns how many weapons it swapped in.
static func apply(avatar: Node3D, gear: Dictionary) -> int:
	if avatar == null or not avatar.has_method("set_hand_weapon"):
		return 0
	var rec: Dictionary = avatar.get("record")
	var h := float(rec.get("height_m", 1.8))
	var n := 0
	for s: Dictionary in slots():
		var side := str(s.get("hand", ""))
		if side == "":
			continue
		var id := str(gear.get(str(s.get("id", "")), ""))
		if id != "" and not item(id).is_empty():   # a 3D model, or the stand-in of its kind (merge v3.4)
			avatar.call("set_hand_weapon", side, weapon_spec(id, side, h, rec.get("weapon_grip", {})))
			n += 1
		else:
			avatar.call("set_hand_weapon", side, {})
	return n
