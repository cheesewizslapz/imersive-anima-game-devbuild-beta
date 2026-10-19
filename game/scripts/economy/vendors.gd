extends Node
## Vendors (economy helper, Oct 13, 2026). Autoload "Vendors": a vendor stub with no screen, for future town code.
## data/economy/vendors.json lists the vendors (stock with prices) and the base value of every item. Every call returns
## {"ok": bool, "reason": String, ...}; nothing changes unless ok is true.
##   Vendors.vendor_ids()                       -> ["gloop_scrapper", "madam_odds"]
##   Vendors.stock("gloop_scrapper")            -> [{"item", "price"}]
##   Vendors.buy("gloop_scrapper", "red_potion", 2)   -> pays shards (Economy.spend), puts the items in the Bag
##   Vendors.sell("gloop_scrapper", "scale", 5)       -> takes the items from the Bag, pays shards (Economy.add)
##   Vendors.sell_price("madam_odds", "scale")        -> shards for one (0 = she does not buy it)
## A sale always pays less than the matching purchase (sell_rate), so buying and selling again cannot make shards.

const SafeFile := preload("res://scripts/save/safe_file.gd")
const PATH := "res://data/economy/vendors.json"

var data: Dictionary = {}


func _ready() -> void:
	reload()


func reload() -> void:
	var v: Variant = SafeFile.parse_json(FileAccess.get_file_as_string(PATH)) if FileAccess.file_exists(PATH) else null
	data = v if v is Dictionary else {}


func vendor_ids() -> Array:
	return (data.get("vendors", {}) as Dictionary).keys()


func vendor(id: String) -> Dictionary:
	return (data.get("vendors", {}) as Dictionary).get(id, {})


func vendor_name(id: String) -> String:
	return str(vendor(id).get("name", id))


func stock(vendor_id: String) -> Array:
	return (vendor(vendor_id).get("stock", []) as Array).duplicate(true)


## The shards one `item_id` costs at the vendor (0 = not sold there).
func buy_price(vendor_id: String, item_id: String) -> int:
	for e: Dictionary in vendor(vendor_id).get("stock", []):
		if str(e.get("item", "")) == item_id:
			return maxi(int(e.get("price", 0)), 0)
	return 0


## The base worth of an item (values, else the default of its category, else 0).
func base_value(item_id: String) -> int:
	var vals: Dictionary = data.get("values", {})
	if vals.has(item_id):
		return int(vals[item_id])
	var inv := get_node_or_null(^"/root/Inventory")
	if inv == null or (inv.call("item", item_id) as Dictionary).is_empty() or item_id == "keepsake_photo":
		return 0
	return int((data.get("default_values", {}) as Dictionary).get(str(inv.call("category", item_id)), 0))


## The shards the vendor pays for one `item_id` (0 = not bought).
func sell_price(vendor_id: String, item_id: String) -> int:
	var v := vendor(vendor_id)
	var base := base_value(item_id)
	if v.is_empty() or base <= 0:
		return 0
	var rate := float(v.get("sell_rate", 0.4))
	var inv := get_node_or_null(^"/root/Inventory")
	var rec: Dictionary = inv.call("item", item_id) if inv else {}
	if (rec.get("uses", []) as Array).size() > 0:
		rate *= float(v.get("scrap_bonus", 1.0))
	return maxi(floori(float(base) * rate), 1)


func _no(reason: String) -> Dictionary:
	return {"ok": false, "reason": reason}


func buy(vendor_id: String, item_id: String, count: int = 1, uid: String = "") -> Dictionary:
	var eco := get_node_or_null(^"/root/Economy")
	var inv := get_node_or_null(^"/root/Inventory")
	if eco == null or inv == null:
		return _no("no purse")
	if vendor(vendor_id).is_empty():
		return _no("no such vendor")
	var price := buy_price(vendor_id, item_id)
	if price <= 0:
		return _no("not sold here")
	if count <= 0:
		return _no("bad count")
	var u := str(eco.call("resolve_uid", uid))
	if u == "":
		return _no("no character")
	var total := price * count
	if not bool(eco.call("can_afford", total, u)):
		return _no("cannot afford")
	if not bool(inv.call("fits", u, item_id, count)):
		return _no("bag full")
	var got := int(inv.call("add", item_id, count, {}, u))
	if got <= 0:
		return _no("bag full")
	var cost := price * got
	var rc: Dictionary = eco.call("spend", cost, ("buy:" + item_id).left(24), u)
	if rc.is_empty():
		eco.call("take_items", item_id, got, u)   # cannot happen after can_afford; undo to be safe
		return _no("cannot afford")
	return {"ok": true, "reason": "", "item": item_id, "count": got, "spent": cost, "balance": int(rc["balance"])}


func sell(vendor_id: String, item_id: String, count: int = 1, uid: String = "") -> Dictionary:
	var eco := get_node_or_null(^"/root/Economy")
	if eco == null:
		return _no("no purse")
	if vendor(vendor_id).is_empty():
		return _no("no such vendor")
	var each := sell_price(vendor_id, item_id)
	if each <= 0:
		return _no("not bought here")
	if count <= 0:
		return _no("bad count")
	var u := str(eco.call("resolve_uid", uid))
	if u == "":
		return _no("no character")
	if int(eco.call("count_item", item_id, u)) < count:
		return _no("not enough")
	if not bool(eco.call("take_items", item_id, count, u)):
		return _no("not enough")
	var rc: Dictionary = eco.call("add", each * count, ("sell:" + item_id).left(24), u)
	return {"ok": true, "reason": "", "item": item_id, "count": count, "earned": each * count, "balance": int(rc.get("balance", eco.call("balance", u)))}
