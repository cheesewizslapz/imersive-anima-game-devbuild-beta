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
##
## build-1-40 B9 (2026-10-20, PROVISIONAL): a second source, the adventure's canon vendors
## (res://data/campaign/catalog/vendors_campaign.json: VENDOR01-08, VENDOR26, VENDOR_FAC01), priced in integer copper
## (Economy.add_copper / spend_copper, one receipt key per request, so a repeated request never pays twice). The legacy
## shard vendors above are unchanged.
##   Vendors.campaign_vendor_ids()                               -> ["VENDOR01", ...]
##   Vendors.quote("VENDOR01", "M_COOKING_01", 2)                -> unit and total price, owned amount, use requirement
##   Vendors.buy_copper("VENDOR01", "M_COOKING_01", 2, "req-1")  -> pays copper, items into the Bag
##   Vendors.sell_copper("VENDOR01", "M_COOKING_01", 2, "req-2") -> exact cards out of the Bag, copper in, a buyback slot
##   Vendors.buyback_list() / Vendors.buyback(slot_id, "req-3")  -> the exact sold cards back for exactly what was paid
## Rounding (canon COMMERCE_FRACTION): buyer totals round up, vendor proceeds round down; integer copper only.
## Buyback (canon COMMERCE_BUYBACK): the last 10 sales for 60 minutes, kept in the Campaign state section "commerce"
## (outside an adventure: in memory). Keepsakes (personal quest objects) and untradeable items are never bought.

const SafeFile := preload("res://scripts/save/safe_file.gd")
const PATH := "res://data/economy/vendors.json"
const CAMPAIGN_PATH := "res://data/campaign/catalog/vendors_campaign.json"   ## build-1-40 B9
const COMMERCE := "commerce"
const BUYBACK_SLOTS := 10
const BUYBACK_MINUTES := 60

var data: Dictionary = {}
var campaign_data: Dictionary = {}
var _buyback_local: Array = []   ## buyback slots outside an adventure (never saved)
var _seq: int = 0


func _ready() -> void:
	reload()
	var camp := get_node_or_null(^"/root/Campaign")
	if camp:
		camp.call("register_state_section", COMMERCE, {"buyback": []})


func reload() -> void:
	var v: Variant = SafeFile.parse_json(FileAccess.get_file_as_string(PATH)) if FileAccess.file_exists(PATH) else null
	data = v if v is Dictionary else {}
	var c: Variant = SafeFile.parse_json(FileAccess.get_file_as_string(CAMPAIGN_PATH)) if FileAccess.file_exists(CAMPAIGN_PATH) else null
	campaign_data = c if c is Dictionary else {}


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


# --- the adventure's canon vendors, in copper (build-1-40 B9, PROVISIONAL) -------------------------------------------------

func campaign_vendor_ids() -> Array:
	var ids: Array = (campaign_data.get("vendors", {}) as Dictionary).keys()
	ids.sort()
	return ids


func campaign_vendor(id: String) -> Dictionary:
	return (campaign_data.get("vendors", {}) as Dictionary).get(id, {})


## [{"id", "item", "price_copper", "stock", "requirement", "required_item"?}]
func campaign_stock(vendor_id: String) -> Array:
	return (campaign_vendor(vendor_id).get("stock", []) as Array).duplicate(true)


func _row(vendor_id: String, item_id: String) -> Dictionary:
	for e: Variant in campaign_vendor(vendor_id).get("stock", []):
		if str((e as Dictionary).get("item", "")) == item_id:
			return e
	return _licence_row(vendor_id, item_id)


## A riding licence sold by its trainer's stable (canon licenses.json via the catalog's "licences"; build-1-40 OQ 40,
## 2026-10-23): not a stock row (the stock mirrors canon), a service row made here.
func _licence_row(vendor_id: String, item_id: String) -> Dictionary:
	var actor := str(campaign_vendor(vendor_id).get("actor", ""))
	if actor == "" or not FileAccess.file_exists(CAMPAIGN_PATH):
		return {}
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(CAMPAIGN_PATH))
	for l: Variant in (doc as Dictionary).get("licences", []) if doc is Dictionary else []:
		var ld: Dictionary = l
		if str(ld.get("id", "")) == item_id and str(ld.get("trainer", "")) == actor:
			return {"id": vendor_id + "_" + item_id, "item": item_id, "name": str(ld.get("name", item_id)),
				"price_copper": int(ld.get("price_copper", 0)), "stock": "Character licence", "service": "licence",
				"requires_flags": ["ground_qualified"] if item_id == "LICENSE_GROUND" else [], "owned_flag": item_id + "_owned",
				"overall_level": int(ld.get("overall_level", 1)), "requirement": str(ld.get("effect", ""))}
	return {}


func _mount_name(id: String) -> String:
	if FileAccess.file_exists("res://data/canon/mounts.json"):
		for m: Variant in JSON.parse_string(FileAccess.get_file_as_string("res://data/canon/mounts.json")):
			if str((m as Dictionary).get("id", "")) == id:
				return str((m as Dictionary).get("name", id))
	return id


func _camp() -> Node:
	var c := get_node_or_null(^"/root/Campaign")
	return c if c and bool(c.call("is_active")) else null


func _req_id(op: String, given: String) -> String:
	if given != "":
		return given
	_seq += 1
	return "%s-%d-%d" % [op, Time.get_ticks_usec(), _seq]


## The vendor proceeds for one item in copper: floor(value_copper * sell_rate), whole copper (0 = not bought).
func copper_sell_price(vendor_id: String, item_id: String) -> int:
	var v := campaign_vendor(vendor_id)
	var inv := get_node_or_null(^"/root/Inventory")
	var rec: Dictionary = inv.call("item", item_id) if inv else {}
	if v.is_empty() or rec.is_empty() or not _sellable(rec):
		return 0
	var pct := roundi(float(v.get("sell_rate", 0.25)) * 100.0)
	return floori(float(int(rec.get("value_copper", 0)) * pct) / 100.0)


func _sellable(rec: Dictionary) -> bool:
	if str(rec.get("category", "")) == "keepsakes" or str(rec.get("canon_category", "")) == "personal quest object":
		return false
	var trade: Variant = rec.get("tradeable", true)
	return not (trade is bool and not bool(trade))


## Everything the buyer sees before confirming (canon vendor display): item, unit and total price, owned amount, the
## use requirement and whether the character meets it now. ok is false when the vendor does not sell the item.
func quote(vendor_id: String, item_id: String, count: int = 1, uid: String = "") -> Dictionary:
	var row := _row(vendor_id, item_id)
	if row.is_empty():
		return {"ok": false, "reason": "not sold here"}
	var eco := get_node_or_null(^"/root/Economy")
	var inv := get_node_or_null(^"/root/Inventory")
	var rec: Dictionary = inv.call("item", item_id) if inv else {}
	var unit := maxi(int(row.get("price_copper", row.get("price", 0))), 0)
	var n := maxi(count, 1)
	var u := str(eco.call("resolve_uid", uid)) if eco else ""
	var lv := 1
	var camp := _camp()
	if camp:
		lv = int(camp.call("level_of_class"))
	var need := int(rec.get("equip_level", 1))
	var req_item := str(row.get("required_item", "")) if row.get("required_item") != null else ""
	var text := str(row.get("requirement", ""))
	if need > 1:
		text = "Use requires level %d. %s" % [need, text]
	if req_item != "":
		var req_rec: Dictionary = inv.call("item", req_item) if inv else {}
		text += " Exchange: 1 %s." % str(req_rec.get("name", req_item))
	var total := unit * n
	return {"ok": true, "vendor": vendor_id, "item": item_id, "name": str(rec.get("name", row.get("name", _mount_name(item_id)))), "count": n, "unit": unit,
		"total": total, "total_text": str(eco.call("format_copper", total)) if eco else str(total),
		"owned": int(eco.call("count_item", item_id, u)) if eco else 0, "copper": int(eco.call("copper", u)) if eco else 0,
		"equip_level": need, "use_ok": lv >= need, "required_item": req_item, "requirement": text.strip_edges(),
		"stock": str(row.get("stock", ""))}


## Buys `count` for copper under one request id (a repeat of the id pays nothing again). The purchase itself is never
## level-gated (canon: requirements apply to use); a required exchange item is taken.
func buy_copper(vendor_id: String, item_id: String, count: int = 1, request_id: String = "", uid: String = "") -> Dictionary:
	var eco := get_node_or_null(^"/root/Economy")
	var inv := get_node_or_null(^"/root/Inventory")
	if eco == null or inv == null:
		return _no("no purse")
	if count <= 0:
		return _no("bad count")
	var q := quote(vendor_id, item_id, count, uid)
	if not bool(q.get("ok", false)):
		return q
	var u := str(eco.call("resolve_uid", uid))
	if u == "":
		return _no("no character")
	var row := _row(vendor_id, item_id)
	if str(row.get("service", "")) != "":
		return _buy_service(row, q, request_id, u)
	var rid := _req_id("buy", request_id)
	var key := "VENDOR:%s:buy" % rid
	if bool(eco.call("has_copper_receipt", key, u)):
		return {"ok": true, "reason": "", "duplicate": true, "request_id": rid}
	var total := int(q["total"])
	if int(eco.call("copper", u)) < total:
		return _no("cannot afford")
	var req_item := str(q["required_item"])
	if req_item != "" and int(eco.call("count_item", req_item, u)) < count:
		return _no("missing " + req_item)
	if not bool(inv.call("fits", u, item_id, count)):
		return _no("bag full")
	if total > 0 and (eco.call("spend_copper", key, total, u) as Dictionary).is_empty():
		return _no("cannot afford")
	if req_item != "":
		eco.call("take_items", req_item, count, u)
	var got := int(inv.call("add", item_id, count, {}, u))
	if got < count:   # cannot happen after fits(); give back what did not arrive
		var back := int(q["unit"]) * (count - got)
		if back > 0:
			eco.call("add_copper", key + ":refund", back, u)
	return {"ok": true, "reason": "", "request_id": rid, "item": item_id, "count": got, "spent": int(q["unit"]) * got, "copper": int(eco.call("copper", u))}


## Riding services (build-1-40, OQ 40 decided 2026-10-23): the Basic Riding licence and the first mount are not Bag
## items. They are owned as Campaign flags (row "owned_flag"), so they persist with the adventure and are bought once.
## Canon MOUNT_ACQUIRE_FIRST: validate quest completion, licence, level, funds and existing ownership, then deduct and
## grant once. The copper receipt and the flag share the request id, so a repeat pays nothing twice.
func service_block(row: Dictionary) -> String:
	var camp := _camp()
	if camp == null or not bool(camp.call("is_active")):
		return "no adventure"
	if bool(camp.call("flag", str(row.get("owned_flag", "")))):
		return "already owned"
	if int(camp.call("level_of_class")) < int(row.get("overall_level", 1)):
		return "needs level %d" % int(row.get("overall_level", 1))
	for f: Variant in row.get("requires_flags", []):
		if not bool(camp.call("flag", str(f))):
			return "needs Basic Riding" if str(f).begins_with("LICENSE") else "needs A Road Shared"
	return ""


func _buy_service(row: Dictionary, q: Dictionary, request_id: String, u: String) -> Dictionary:
	var eco := get_node_or_null(^"/root/Economy")
	var camp := _camp()
	var rid := _req_id("buy", request_id)
	var key := "VENDOR:%s:buy" % rid
	if bool(eco.call("has_copper_receipt", key, u)):
		return {"ok": true, "reason": "", "duplicate": true, "request_id": rid}
	var why := service_block(row)
	if why != "":
		return _no(why)
	var total := int(q["unit"])
	if int(eco.call("copper", u)) < total or (eco.call("spend_copper", key, total, u) as Dictionary).is_empty():
		return _no("cannot afford")
	var res: Dictionary = camp.call("submit_now", "service:" + rid, {"type": "flag", "flag": str(row["owned_flag"]), "value": true, "save": true})
	if not bool(res.get("ok", false)):
		eco.call("add_copper", key + ":refund", total, u)
		return _no("not recorded")
	return {"ok": true, "reason": "", "request_id": rid, "item": str(row["item"]), "count": 1, "spent": total, "copper": int(eco.call("copper", u))}


## Sells `count` of the item: the exact cards (with their state) leave the Bag, copper (rounded down) comes in, and the
## sale becomes a buyback slot (10 newest, 60 minutes).
func sell_copper(vendor_id: String, item_id: String, count: int = 1, request_id: String = "", uid: String = "", at_ms: int = -1) -> Dictionary:
	var eco := get_node_or_null(^"/root/Economy")
	var inv := get_node_or_null(^"/root/Inventory")
	if eco == null or inv == null:
		return _no("no purse")
	if campaign_vendor(vendor_id).is_empty():
		return _no("no such vendor")
	var each := copper_sell_price(vendor_id, item_id)
	if each <= 0:
		return _no("not bought here")
	if count <= 0:
		return _no("bad count")
	var u := str(eco.call("resolve_uid", uid))
	if u == "":
		return _no("no character")
	var rid := _req_id("sell", request_id)
	var key := "VENDOR:%s:sell" % rid
	if bool(eco.call("has_copper_receipt", key, u)):
		return {"ok": true, "reason": "", "duplicate": true, "request_id": rid}
	if int(eco.call("count_item", item_id, u)) < count:
		return _no("not enough")
	var cards: Array = []
	var left := count
	var b: Array = inv.call("bag", u)
	var i := b.size() - 1
	while i >= 0 and left > 0:
		var e: Dictionary = b[i]
		if str(e["id"]) == item_id:
			var got: Dictionary = inv.call("take", i, mini(left, int(e["count"])), u)
			if not got.is_empty():
				cards.append(got)
				left -= int(got.get("count", 0))
		i -= 1
	var total := each * count
	eco.call("add_copper", key, total, u)
	var now := at_ms if at_ms >= 0 else int(Time.get_unix_time_from_system() * 1000.0)
	var slot := {"id": rid, "vendor": vendor_id, "item": item_id, "count": count, "cards": cards, "paid": total,
		"sold_ms": now, "until_ms": now + BUYBACK_MINUTES * 60000}
	var list := buyback_list(now)
	list.append(slot)
	while list.size() > BUYBACK_SLOTS:
		list.pop_front()
	_store_buyback(list, "sell-" + rid)
	return {"ok": true, "reason": "", "request_id": rid, "item": item_id, "count": count, "earned": total, "copper": int(eco.call("copper", u)), "buyback": rid}


## The buyback slots still open (oldest first).
func buyback_list(at_ms: int = -1) -> Array:
	var now := at_ms if at_ms >= 0 else int(Time.get_unix_time_from_system() * 1000.0)
	var camp := _camp()
	var src: Array = []
	if camp:
		var sec: Dictionary = camp.call("section", COMMERCE)
		src = sec.get("buyback", []) if sec.get("buyback") is Array else []
	else:
		src = _buyback_local
	var out: Array = []
	for e: Variant in src:
		if e is Dictionary and int((e as Dictionary).get("until_ms", 0)) > now:
			out.append((e as Dictionary).duplicate(true))
	return out


func _store_buyback(list: Array, request_id: String) -> void:
	var camp := _camp()
	if camp:
		camp.call("register_state_section", COMMERCE, {"buyback": []})
		camp.call("submit_now", "commerce-" + request_id, {"type": "set", "section": COMMERCE, "key": "buyback", "value": list, "save": false})
	else:
		_buyback_local = list.duplicate(true)


## Restores the exact sold cards for exactly the copper paid for them (canon COMMERCE_BUYBACK).
func buyback(slot_id: String, request_id: String = "", uid: String = "", at_ms: int = -1) -> Dictionary:
	var eco := get_node_or_null(^"/root/Economy")
	var inv := get_node_or_null(^"/root/Inventory")
	if eco == null or inv == null:
		return _no("no purse")
	var now := at_ms if at_ms >= 0 else int(Time.get_unix_time_from_system() * 1000.0)
	var list := buyback_list(now)
	var idx := -1
	for j: int in list.size():
		if str((list[j] as Dictionary).get("id", "")) == slot_id:
			idx = j
	if idx < 0:
		return _no("no such buyback")
	var slot: Dictionary = list[idx]
	var u := str(eco.call("resolve_uid", uid))
	var paid := int(slot.get("paid", 0))
	if int(eco.call("copper", u)) < paid:
		return _no("cannot afford")
	var cards: Array = slot.get("cards", [])
	for c: Variant in cards:
		if not bool(inv.call("fits", u, str((c as Dictionary)["id"]), int((c as Dictionary)["count"]))):
			return _no("bag full")
	var rid := _req_id("buyback", request_id)
	if paid > 0 and (eco.call("spend_copper", "VENDOR:%s:buyback:%s" % [rid, slot_id], paid, u) as Dictionary).is_empty():
		return _no("cannot afford")
	var back := 0
	for c: Variant in cards:
		var cd: Dictionary = c
		var st: Dictionary = cd.get("state", {}) if cd.get("state") is Dictionary else {}
		back += int(inv.call("add", str(cd["id"]), int(cd["count"]), st, u))
	list.remove_at(idx)
	_store_buyback(list, "buyback-" + rid)
	return {"ok": true, "reason": "", "request_id": rid, "item": str(slot.get("item", "")), "count": back, "spent": paid, "copper": int(eco.call("copper", u))}
