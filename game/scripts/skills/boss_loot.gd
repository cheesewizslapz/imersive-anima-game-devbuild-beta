extends RefCounted
## Boss loot rolls (skills helper, Oct 12, 2026) from data/inventory/boss_loot.json: a guaranteed roll, rolls_main
## rolls on the tier curve (junk to jackpot) and a bonus roll; inside a tier the entries are picked by weight.
## Pure data in, list out: roll() returns [{"item", "tier", "count"}], so tests can seed it.

const PATH := "res://data/inventory/boss_loot.json"


static func data() -> Dictionary:
	if not FileAccess.file_exists(PATH):
		return {}
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	return v if v is Dictionary else {}


## wear: an optional Callable(item_id) -> bool, true when the active character can wear it; with it, gear picks favour
## the active character (rules.json drop_favour_active, about 85 %) over the rest of the roster.
static func roll(table_id: String, rng: RandomNumberGenerator, d: Dictionary = {}, wear: Callable = Callable(), favour: float = 0.85) -> Array:
	var dd := d if not d.is_empty() else data()
	var t: Dictionary = (dd.get("tables", {}) as Dictionary).get(table_id, {})
	var out: Array = []
	if t.is_empty():
		return out
	var g: Dictionary = t.get("guaranteed", {})
	if not g.is_empty():
		_add(out, _pick(t, str(g.get("tier", "common")), rng, wear, favour), rng, g.get("count", [1, 1]))
	for i: int in int(t.get("rolls_main", 1)):
		_add(out, _pick(t, _tier(t.get("curve", {}), rng), rng, wear, favour), rng)
	if rng.randf() < float(t.get("bonus_chance", 0.0)):
		_add(out, _pick(t, _tier(t.get("bonus_curve", {}), rng), rng, wear, favour), rng)
	return out


static func _tier(curve: Dictionary, rng: RandomNumberGenerator) -> String:
	var total := 0.0
	for k: String in curve:
		total += float(curve[k])
	var r := rng.randf() * total
	for k: String in curve:
		r -= float(curve[k])
		if r <= 0.0:
			return k
	return str(curve.keys()[0]) if not curve.is_empty() else "common"


static func _pick(t: Dictionary, tier: String, rng: RandomNumberGenerator, wear: Callable = Callable(), favour: float = 0.85) -> Dictionary:
	var pool: Array = []
	for e: Dictionary in t.get("entries", []):
		if str(e.get("tier", "")) == tier:
			pool.append(e)
	if wear.is_valid() and not pool.is_empty():
		# the fit dial: pick from what the active character can wear `favour` of the time, else from the rest
		var mine: Array = pool.filter(func(e: Dictionary) -> bool: return bool(wear.call(str(e["item"]))))
		var rest: Array = pool.filter(func(e: Dictionary) -> bool: return not bool(wear.call(str(e["item"]))))
		if not mine.is_empty() and not rest.is_empty():
			pool = mine if rng.randf() < favour else rest
	var total := 0.0
	for e: Dictionary in pool:
		total += float(e.get("weight", 1.0))
	if pool.is_empty():
		return {}
	var r := rng.randf() * total
	for e: Dictionary in pool:
		r -= float(e.get("weight", 1.0))
		if r <= 0.0:
			return e
	return pool[pool.size() - 1]


static func _add(out: Array, e: Dictionary, rng: RandomNumberGenerator, count: Variant = null) -> void:
	if e.is_empty():
		return
	var c: Array = e.get("count", [1, 1]) if count == null else count
	out.append({"item": str(e["item"]), "tier": str(e.get("tier", "common")), "count": rng.randi_range(int(c[0]), int(c[c.size() - 1]))})


static func glow(tier: String, d: Dictionary = {}) -> float:
	var dd := d if not d.is_empty() else data()
	return float(((dd.get("tiers", {}) as Dictionary).get(tier, {}) as Dictionary).get("glow", 1.0))
