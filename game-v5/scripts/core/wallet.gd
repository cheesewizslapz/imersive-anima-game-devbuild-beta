extends Node
## Campaign wallet (first-playable S1, 2026-10-29). Integer copper only: 100 copper = 1 silver, 100 silver = 1 gold
## (canon 44:109, 55:17). A new campaign profile starts at 0 copper (55:21). Copper is credited once per receipt.
## Pending rewards: an item reward that does not fit the bag (or is unchosen) is kept here under its receipt and never
## blocks the story (canon 55:9-17, opening_build_rewards.grant_rule). claim_pending() retries it later.
## Items reach the bag through an adapter Callable(id: String, count: int) -> int (how many fitted); see
## scripts/core/inventory_adapter.gd. Without an adapter every item waits as pending.

signal copper_changed(total: int, delta: int, receipt: String)
signal pending_changed()

const COPPER_PER_SILVER := 100
const SILVER_PER_GOLD := 100

var copper: int = 0
var receipts: Dictionary = {}   ## receipt key -> copper paid
var pending: Dictionary = {}    ## receipt key -> Array of {"id", "count", "state"}


func _init() -> void:
	name = "Wallet"


func setup(_pilot: Node = null) -> void:
	pass


## Credits copper once per receipt. Returns the copper added (0 for a repeat or a non-positive amount).
func add_copper(receipt: String, amount: int) -> int:
	if amount <= 0 or receipt == "" or receipts.has(receipt):
		return 0
	receipts[receipt] = amount
	copper += amount
	copper_changed.emit(copper, amount, receipt)
	return amount


## Spends copper (a purchase). False when there is not enough; nothing changes then.
func spend(amount: int) -> bool:
	if amount < 0 or amount > copper:
		return false
	copper -= amount
	copper_changed.emit(copper, -amount, "")
	return true


## {"gold", "silver", "copper"} for display (whole-number division is intended).
static func split(total: int) -> Dictionary:
	var g := int(float(total) / float(COPPER_PER_SILVER * SILVER_PER_GOLD))
	var rest := total % (COPPER_PER_SILVER * SILVER_PER_GOLD)
	return {"gold": g, "silver": int(float(rest) / float(COPPER_PER_SILVER)), "copper": rest % COPPER_PER_SILVER}


static func format(total: int) -> String:
	var s := split(total)
	return "%dg %ds %dc" % [s.gold, s.silver, s.copper]


## Gives items now where they fit; the rest waits under the receipt. Returns {"given": [...], "pending": [...]}.
func give_items(receipt: String, items: Array, bag_add: Callable) -> Dictionary:
	var out := {"given": [], "pending": []}
	for it: Variant in items:
		var e: Dictionary = it
		var want := maxi(int(e.get("count", 1)), 1)
		var n := clampi(int(bag_add.call(str(e["id"]), want)), 0, want) if bag_add.is_valid() else 0
		if n > 0:
			(out.given as Array).append({"id": str(e["id"]), "count": n})
		if n < want:
			var left := {"id": str(e["id"]), "count": want - n, "state": e.get("state", {})}
			(out.pending as Array).append(left)
			if not pending.has(receipt):
				pending[receipt] = []
			(pending[receipt] as Array).append(left)
	if not (out.pending as Array).is_empty():
		pending_changed.emit()
	return out


## Retries every pending item. Returns how many items moved into the bag.
func claim_pending(bag_add: Callable) -> int:
	var moved := 0
	for key: String in pending.keys():
		var keep: Array = []
		for e: Dictionary in pending[key]:
			var want := int(e["count"])
			var n := clampi(int(bag_add.call(str(e["id"]), want)), 0, want) if bag_add.is_valid() else 0
			moved += n
			if n < want:
				var left := e.duplicate(true)
				left["count"] = want - n
				keep.append(left)
		if keep.is_empty():
			pending.erase(key)
		else:
			pending[key] = keep
	if moved > 0:
		pending_changed.emit()
	return moved


func to_dict() -> Dictionary:
	return {"copper": copper, "receipts": receipts.duplicate(true)}


func from_dict(d: Dictionary, pending_rewards: Dictionary = {}) -> void:
	copper = maxi(int(d.get("copper", 0)), 0)
	receipts = {}
	var r: Variant = d.get("receipts", {})
	if r is Dictionary:
		for k: Variant in r:
			receipts[str(k)] = int(r[k])
	pending = {}
	for k: Variant in pending_rewards:
		var list: Array = []
		for e: Variant in pending_rewards[k]:
			if e is Dictionary:
				var c := (e as Dictionary).duplicate(true)
				c["count"] = int(c.get("count", 1))
				list.append(c)
		pending[str(k)] = list
