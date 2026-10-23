extends Node
## Economy (economy helper, Oct 13, 2026). Autoload "Economy": the one currency (placeholder name "shards", one string in
## data/economy/economy.json) with receipts, plus the per-character counters the drops need (pity, first clears).
## Everything is stored in the CHARACTER's record (CharacterRoster: character["economy"], saved with roster.json), never
## on the player node. A save slot also carries every character's record in its "economy" section (save version 4);
## an older save or roster without it simply starts each character at 0.
## Record: {"version": 1, "shards": int, "receipts": [{"t", "delta", "reason", "balance"}, last 50], "pity": {"loot": int},
## "first_clears": {id: true}}. Money API: add / spend / can_afford. A refused call returns {} (nothing changed).
## Nothing here draws anything: messages go through Notify (see Drops).

signal balance_changed(uid: String, balance: int)
signal copper_changed(uid: String, copper: int)   ## build-1-40 A2: the campaign's integer copper

const SafeFile := preload("res://scripts/save/safe_file.gd")
const CONFIG := "res://data/economy/economy.json"
const SCRAP := "res://data/economy/scrap_uses.json"
const RECORD_VERSION := 1
const STATE_VERSION := 1

var config: Dictionary = {}
var scrap_uses: Dictionary = {}

var _loose: Dictionary = {}      ## uid -> record, for ids the roster does not know (tests, no roster)
var _dirty_t: float = -1.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	config = _json(CONFIG)
	scrap_uses = _json(SCRAP)


static func _json(p: String) -> Dictionary:
	if not FileAccess.file_exists(p):
		return {}
	var v: Variant = SafeFile.parse_json(FileAccess.get_file_as_string(p))
	return v if v is Dictionary else {}


# --- names ------------------------------------------------------------------------------------------------------------

## The currency's name: plural ("shards") or, with one = true, singular ("shard"). One string in economy.json.
func currency_name(one: bool = false) -> String:
	var c: Dictionary = config.get("currency", {})
	return str(c.get("name_one", "shard")) if one else str(c.get("name", "shards"))


## "12 shards" / "1 shard".
func format_amount(n: int) -> String:
	return "%d %s" % [n, currency_name(n == 1)]


# --- records ----------------------------------------------------------------------------------------------------------

func _roster() -> Node:
	return get_node_or_null(^"/root/CharacterRoster")


## The character `uid` ("" = the active one).
func resolve_uid(uid: String = "") -> String:
	if uid != "":
		return uid
	var r := _roster()
	return str(r.get("active_uid")) if r else ""


func _fresh() -> Dictionary:
	return {"version": RECORD_VERSION, "shards": maxi(int(config.get("start_balance", 0)), 0), "receipts": [], "pity": {}, "first_clears": {}}


## Makes a record safe whatever it was (hand-edited, from an old file, numbers back from JSON as floats). In place.
func _fix(e: Dictionary) -> void:
	e["version"] = RECORD_VERSION
	var top := int(config.get("max_balance", 999999999))
	e["shards"] = clampi(int(e.get("shards", 0)), 0, top)
	var rc: Array = e["receipts"] if e.get("receipts") is Array else []
	var clean: Array = []
	for r: Variant in rc:
		if r is Dictionary:
			clean.append({"t": int(r.get("t", 0)), "delta": int(r.get("delta", 0)), "reason": str(r.get("reason", "")), "balance": int(r.get("balance", 0))})
	while clean.size() > int(config.get("receipts_max", 50)):
		clean.pop_front()
	e["receipts"] = clean
	var py: Dictionary = e["pity"] if e.get("pity") is Dictionary else {}
	for k: String in py.keys():
		py[k] = maxi(int(py[k]), 0)
	e["pity"] = py
	var fc: Dictionary = e["first_clears"] if e.get("first_clears") is Dictionary else {}
	e["first_clears"] = fc
	# build-1-40 A2: campaign copper sits beside the shards (only on records that have it; shards never revalued)
	if e.has("copper") or e.has("copper_receipts"):
		e["copper"] = clampi(int(e.get("copper", 0)), 0, top)
		var cr: Dictionary = e["copper_receipts"] if e.get("copper_receipts") is Dictionary else {}
		for k: String in cr.keys():
			cr[k] = int(cr[k])
		e["copper_receipts"] = cr


## The live record of `uid` (the roster character's own dictionary, made on first use). Edit it only through this API.
func record(uid: String = "") -> Dictionary:
	var u := resolve_uid(uid)
	var r := _roster()
	if r and u != "":
		var c: Dictionary = r.call("get_character", u)
		if not c.is_empty():
			if not (c.get("economy") is Dictionary):
				c["economy"] = _fresh()
			_fix(c["economy"])
			return c["economy"]
	if not _loose.has(u):
		_loose[u] = _fresh()
	_fix(_loose[u])
	return _loose[u]


# --- money ------------------------------------------------------------------------------------------------------------

func balance(uid: String = "") -> int:
	return int(record(uid)["shards"])


func can_afford(amount: int, uid: String = "") -> bool:
	return amount >= 0 and balance(uid) >= amount


## Adds `amount` (> 0) with a short reason. Returns the receipt, or {} when nothing was added.
func add(amount: int, reason: String, uid: String = "") -> Dictionary:
	if amount <= 0:
		return {}
	return _change(amount, reason, uid)


## Spends `amount` (> 0) if the character can afford it. Returns the receipt, or {} (nothing spent).
func spend(amount: int, reason: String, uid: String = "") -> Dictionary:
	if amount <= 0 or not can_afford(amount, uid):
		return {}
	return _change(-amount, reason, uid)


func _change(delta: int, reason: String, uid: String) -> Dictionary:
	var u := resolve_uid(uid)
	var e := record(u)
	var top := int(config.get("max_balance", 999999999))
	var before := int(e["shards"])
	var after := clampi(before + delta, 0, top)
	if after == before:
		return {}
	e["shards"] = after
	var rc := {"t": int(Time.get_unix_time_from_system()), "delta": after - before,
		"reason": reason.left(int(config.get("reason_max_len", 24))), "balance": after}
	var list: Array = e["receipts"]
	list.append(rc)
	while list.size() > int(config.get("receipts_max", 50)):
		list.pop_front()
	_mark_dirty()
	balance_changed.emit(u, after)
	return rc


## The last (up to 50) changes of a character, newest last: [{"t", "delta", "reason", "balance"}].
func receipts(uid: String = "") -> Array:
	return (record(uid)["receipts"] as Array).duplicate(true)


# --- campaign copper (build-1-40 A2, PROVISIONAL) -------------------------------------------------------------------------
# The adventure's currency: whole copper, 100 copper = 1 silver, 100 silver = 1 gold (canon opening_content_subset).
# Kept in the same character record as "copper" with a ledger "copper_receipts" {receipt_key: delta}: a receipt key
# pays once, ever. A new profile starts at 0. Legacy shards are untouched.

func copper(uid: String = "") -> int:
	return int(record(uid).get("copper", 0))


## Adds `amount` copper once per receipt key. {"key", "delta", "copper"}, or {} when refused (bad amount, empty or
## already used key).
func add_copper(receipt_key: String, amount: int, uid: String = "") -> Dictionary:
	if amount <= 0 or receipt_key == "":
		return {}
	return _copper_change(receipt_key, amount, uid)


## Spends `amount` copper once per receipt key if the character has it. Same result shape as add_copper.
func spend_copper(receipt_key: String, amount: int, uid: String = "") -> Dictionary:
	if amount <= 0 or receipt_key == "" or copper(uid) < amount:
		return {}
	return _copper_change(receipt_key, -amount, uid)


func has_copper_receipt(receipt_key: String, uid: String = "") -> bool:
	var cr: Variant = record(uid).get("copper_receipts", {})
	return cr is Dictionary and (cr as Dictionary).has(receipt_key)


func _copper_change(key: String, delta: int, uid: String) -> Dictionary:
	var u := resolve_uid(uid)
	var e := record(u)
	if not (e.get("copper_receipts") is Dictionary):
		e["copper_receipts"] = {}
	var cr: Dictionary = e["copper_receipts"]
	if cr.has(key):
		return {}
	var after := clampi(int(e.get("copper", 0)) + delta, 0, int(config.get("max_balance", 999999999)))
	cr[key] = after - int(e.get("copper", 0))
	e["copper"] = after
	_mark_dirty()
	copper_changed.emit(u, after)
	return {"key": key, "delta": int(cr[key]), "copper": after}


## 12000 -> "1 gold 20 silver"; 0 -> "0 copper"; 105 -> "1 silver 5 copper".
static func format_copper(n: int) -> String:
	var v := maxi(n, 0)
	var gold := floori(v / 10000.0)
	var silver := floori(v / 100.0) % 100
	var parts: PackedStringArray = []
	if gold > 0:
		parts.append("%d gold" % gold)
	if silver > 0:
		parts.append("%d silver" % silver)
	if v % 100 > 0 or parts.is_empty():
		parts.append("%d copper" % (v % 100))
	return " ".join(parts)


# --- counters kept per character ----------------------------------------------------------------------------------------

## Dry rolls so far (rolls since the last prize or better) for a counter name ("loot" by default).
func pity(uid: String = "", key: String = "loot") -> int:
	return int((record(uid)["pity"] as Dictionary).get(key, 0))


func set_pity(value: int, uid: String = "", key: String = "loot") -> void:
	(record(uid)["pity"] as Dictionary)[key] = maxi(value, 0)
	_mark_dirty()


func first_clear_done(id: String, uid: String = "") -> bool:
	return (record(uid)["first_clears"] as Dictionary).has(id)


func mark_first_clear(id: String, uid: String = "") -> void:
	(record(uid)["first_clears"] as Dictionary)[id] = true
	_mark_dirty()


# --- the Bag, counted and taken by id (used by vendors and scrap) -------------------------------------------------------------

func _inv() -> Node:
	return get_node_or_null(^"/root/Inventory")


## How many of `id` the character carries (photo keepsakes are not counted: they are pictures, not stock).
func count_item(id: String, uid: String = "") -> int:
	var inv := _inv()
	if inv == null or id == "keepsake_photo":
		return 0
	var n := 0
	for e: Dictionary in inv.call("bag", resolve_uid(uid)):
		if str(e["id"]) == id:
			n += int(e["count"])
	return n


## Takes `count` of `id` out of the Bag (plain cards first). All or nothing: returns true when it took them all.
func take_items(id: String, count: int, uid: String = "") -> bool:
	var inv := _inv()
	var u := resolve_uid(uid)
	if inv == null or count <= 0 or count_item(id, u) < count:
		return false
	var left := count
	var b: Array = inv.call("bag", u)
	var i := b.size() - 1
	while i >= 0 and left > 0:
		var e: Dictionary = b[i]
		if str(e["id"]) == id:
			var got: Dictionary = inv.call("take", i, mini(left, int(e["count"])), u)
			left -= int(got.get("count", 0))
		i -= 1
	return left == 0


# --- scrap has a use ----------------------------------------------------------------------------------------------------------

## Uses one scrap item: use = "burn" (fuel seconds), "grind" (pigment goes into the Bag) or "feed" (companion mood).
## Returns {"ok": bool, "reason": String, ...result}; the item is taken only when the use works.
func use_scrap(item_id: String, use: String, uid: String = "") -> Dictionary:
	var inv := _inv()
	if inv == null:
		return {"ok": false, "reason": "no bag"}
	var rec: Dictionary = inv.call("item", item_id)
	if rec.is_empty() or not (rec.get("uses", []) as Array).has(use):
		return {"ok": false, "reason": "not for that"}
	var table: Dictionary = scrap_uses.get(use, {})
	var r: Dictionary = table.get(item_id, table.get("default", {}))
	if r.is_empty():
		return {"ok": false, "reason": "no recipe"}
	var u := resolve_uid(uid)
	if count_item(item_id, u) < 1:
		return {"ok": false, "reason": "none carried"}
	if use == "grind":
		var gives := str(r.get("gives", ""))
		if gives == "" or not bool(inv.call("fits", u, gives, int(r.get("n", 1)))):
			return {"ok": false, "reason": "no room"}
	take_items(item_id, 1, u)
	var out := {"ok": true, "reason": "", "use": use, "item": item_id}
	if use == "grind":
		inv.call("add", str(r["gives"]), int(r.get("n", 1)), {}, u)
		out["gives"] = str(r["gives"])
		out["n"] = int(r.get("n", 1))
	elif use == "burn":
		out["fuel_s"] = float(r.get("fuel_s", 20.0))
	elif use == "feed":
		out["mood"] = int(r.get("mood", 1))
	return out


# --- saving -------------------------------------------------------------------------------------------------------------------

## What a save's `economy` section holds: every character's record.
func save_state() -> Dictionary:
	var chars: Dictionary = {}
	var r := _roster()
	if r:
		for c: Dictionary in (r.get("characters") as Array):
			chars[str(c["uid"])] = record(str(c["uid"])).duplicate(true)
	for u: String in _loose:
		if u != "" and not chars.has(u):
			chars[u] = (_loose[u] as Dictionary).duplicate(true)
	return {"version": STATE_VERSION, "characters": chars}


## Loads a save's economy section. A character missing from it keeps what it has; an unknown one is kept aside.
func load_state(d: Dictionary) -> void:
	if not (d.get("characters") is Dictionary):
		return
	var r := _roster()
	for u: String in d["characters"]:
		if not (d["characters"][u] is Dictionary):
			continue
		var e: Dictionary = (d["characters"][u] as Dictionary).duplicate(true)
		_fix(e)
		var c: Dictionary = r.call("get_character", u) if r else {}
		if not c.is_empty():
			c["economy"] = e
		else:
			_loose[u] = e
	_mark_dirty()
	var a := resolve_uid("")
	balance_changed.emit(a, balance(a))


## Writes the roster file soon (it holds the records between saves).
func _mark_dirty() -> void:
	if _dirty_t < 0.0:
		_dirty_t = 2.0


func flush() -> void:
	_dirty_t = -1.0
	var r := _roster()
	if r:
		r.call("save_roster")


func _process(delta: float) -> void:
	if _dirty_t >= 0.0:
		_dirty_t -= delta
		if _dirty_t < 0.0:
			flush()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and _dirty_t >= 0.0:
		flush()
