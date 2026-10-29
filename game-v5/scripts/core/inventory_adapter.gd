extends RefCounted
## Inventory adapter (first-playable S1, 2026-10-29). Lets campaign rewards reach the existing gathering inventory
## (starter_resources.inventory, a plain {item_id: count} dictionary) without rewriting starter_resources.gd.
## Like canon's Inventory (55:17) it rejects unknown item IDs: known = the opening content subset
## (res://data/campaign/opening_content_subset.json item_ids) plus any ID already in the bag.
## capacity = how many different stacks the bag holds; 0 = no limit. Canon gives no opening bag size, so the game
## uses no limit (PROVISIONAL); tests set a small capacity to prove a full bag keeps rewards pending.
## The gathering study saves its own file; a reward put here is written by that file's next save. PROVISIONAL.

const SUBSET := "res://data/campaign/opening_content_subset.json"

var target: Object = null      ## any object with an `inventory` Dictionary property (starter_resources), or null
var bag: Dictionary = {}       ## used when there is no target (tests)
var capacity: int = 0
var known: Dictionary = {}


func _init(owner: Object = null, stack_capacity: int = 0) -> void:
	target = owner
	capacity = stack_capacity
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(SUBSET)) == OK and j.data is Array:
		for row: Variant in j.data:
			for id: Variant in (row as Dictionary).get("item_ids", []):
				known[str(id)] = true


func items() -> Dictionary:
	if target != null and is_instance_valid(target) and target.get("inventory") is Dictionary:
		return target.get("inventory")
	return bag


func count(id: String) -> int:
	return int(items().get(id, 0))


## Adds up to `n` of `id`. Returns how many went in (0 for an unknown ID or a full bag).
func add(id: String, n: int) -> int:
	var inv := items()
	if n <= 0 or not (known.has(id) or inv.has(id)):
		return 0
	if not inv.has(id) and capacity > 0 and inv.size() >= capacity:
		return 0
	inv[id] = int(inv.get(id, 0)) + n
	return n


func adder() -> Callable:
	return add

## S4 (2026-10-29): writes the bag to disk now. The gathering study only saved its file on its own events, so a kit
## or reward put here was lost on a restart while the campaign receipt said it was paid (found by the playthrough
## job, OPEN_TEST04). Called by campaign_state right after items land in the bag. Returns true when a save ran.
func flush() -> bool:
	if target != null and is_instance_valid(target) and target.has_method("_save_state"):
		target.call("_save_state")
		return true
	return false
