extends Node
## Drops (economy helper, Oct 13, 2026). Autoload "Drops": pays out what dies, from data/economy/drops.json.
## Hook: it watches the scene tree (node_added, plus every node already in group "combat_target") and connects the
## `died(target)` signal of anything that follows the combat contract (group "combat_target" or a hit_taken signal): the
## ambient monsters, the sparring targets, and future dungeon bosses and chests, without touching their scripts.
## On a death it picks the table (the node's `drop_table` if it has one, else its `kind`, else the sparring section, else a
## generic table by size tier from `size_tier` / `cfg.size` / `hit_radius`), rolls it, puts the items into the Bag and the
## shards into the character's purse (Economy), and posts ONE Notify toast. The active character gets the loot.
##
## For chests, nodes and bosses call:
##   Drops.open_table("chest", -1, 0.0, {})                    -> rolls, gives, toasts; returns the result
##   Drops.roll_table("secret_chest", 3, 1.0, {"uid": uid})    -> only rolls (nothing given); then Drops.grant(result)
## roll_table(table_id, rolls = -1 (the table's own), tier_shift = 0.0 (+1 = one tier better, dungeon tiers), opts) returns
##   {"table", "items": [{"id", "count", "tier"}], "shards": int, "mimic": bool, "first_clear": item id or "", "rolls": n, "dry": n}
## opts: uid (default the active character), level (monster/dungeon level, picks the level band), pity (false = none),
## persist (false = touch no saved counters: the test mode, give "dry" to start the pity count), rng, force_mimic,
## first_clear_id (once-per-boss key, default the table id), currency_mult, no_currency, bump_tier.
## Tiers (best curve): scrap, plain, fine, rare, prize, jackpot. Pity: after soft_after dry rolls the chance of a prize
## climbs; the roll at hard_at - 1 dry rolls is always a prize (the counter never passes the hard cap).
## build-1-40 B4 (2026-10-20, PROVISIONAL): the campaign encounter director (scripts/campaign/encounter_director.gd) lives
## here as the child "EncounterDirector" (encounters()). Campaign-owned actors never pay out through _on_died; their loot
## is rolled with roll_campaign(table_id, opts) (the typed "grant" block of a campaign table: materials, copper, boss
## token, equipment with rarity) and granted by the director through Campaign.submit, once per individual receipt.

signal dropped(target: Node, result: Dictionary)

const WoodlandSet := preload("res://scripts/campaign/woodland_set.gd")   ## build-1-40 (2026-10-23): LOOT_D13 woodland rule
const SafeFile := preload("res://scripts/save/safe_file.gd")
const DROPS := "res://data/economy/drops.json"
const DEBOUNCE_MS := 400
const DIRECTOR_PATH := "res://scripts/campaign/encounter_director.gd"
## Canon rarity weights (items_campaign "rarities"): the base roll and the bonus roll of campaign equipment.
const BASE_ROLL := {"D": 60.0, "C": 40.0}
const BONUS_ROLL := {"none": 80.0, "B": 15.0, "A": 4.0, "S": 0.9, "Legendary": 0.1}

var data: Dictionary = {}
var rng := RandomNumberGenerator.new()
var enabled: bool = true
var kills_paid: int = 0
var last_result: Dictionary = {}

var _hooked: Dictionary = {}      ## instance id -> true
var _last_death: Dictionary = {}  ## instance id -> msec of its last payout


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	rng.randomize()
	reload()
	get_tree().node_added.connect(_on_node_added)
	for n: Node in get_tree().get_nodes_in_group(&"combat_target"):
		_hook(n)
	# build-1-40 B4: loaded at run time so a broken director script can never take the legacy Drops down with it
	var ds: Variant = load(DIRECTOR_PATH) if ResourceLoader.exists(DIRECTOR_PATH) else null
	if ds is GDScript and (ds as GDScript).can_instantiate():
		var dir: Node = (ds as GDScript).new()
		dir.name = "EncounterDirector"
		add_child(dir)


## build-1-40 B4: the campaign encounter director (null when its script is missing).
func encounters() -> Node:
	return get_node_or_null(^"EncounterDirector")


func reload() -> void:
	var v: Variant = SafeFile.parse_json(FileAccess.get_file_as_string(DROPS)) if FileAccess.file_exists(DROPS) else null
	data = v if v is Dictionary else {}


# --- the hook ---------------------------------------------------------------------------------------------------------------

## True for a node that follows the combat contract and can die (never the player).
static func is_target(n: Node) -> bool:
	if n == null or not is_instance_valid(n) or n.is_in_group(&"player") or not n.has_signal("died"):
		return false
	return n.is_in_group(&"combat_target") or n.has_signal("hit_taken")


## True when Drops pays this node out (the Inventory leaves its old pickup tables to plain stand-ins only).
func owns(n: Node) -> bool:
	return enabled and is_target(n)


func _on_node_added(n: Node) -> void:
	if is_target(n):
		_hook(n)
	elif n.has_signal("died"):
		_late_check.call_deferred(n)   # it may join the group a moment after it enters the tree


func _late_check(n: Node) -> void:
	if is_instance_valid(n) and is_target(n):
		_hook(n)


func _hook(n: Node) -> void:
	if not is_target(n):
		return
	var id := n.get_instance_id()
	if _hooked.has(id) or n.is_connected("died", _on_died):
		return
	_hooked[id] = true
	n.connect("died", _on_died)
	n.tree_exiting.connect(_unhook.bind(id), CONNECT_ONE_SHOT)


func _unhook(id: int) -> void:
	_hooked.erase(id)
	_last_death.erase(id)


func hooked_count() -> int:
	return _hooked.size()


func _on_died(target: Node) -> void:
	if not enabled or target == null or not is_instance_valid(target):
		return
	if target.has_meta(&"campaign_owned") or target.is_in_group(&"campaign_actor"):
		return   # build-1-40 A2: a campaign-owned actor's loot and XP come from campaign receipts, never from here
	var id := target.get_instance_id()
	var now := Time.get_ticks_msec()
	if _last_death.has(id) and now - int(_last_death[id]) < DEBOUNCE_MS:
		return   # a signal sent twice for one death pays once
	_last_death[id] = now
	var eco := get_node_or_null(^"/root/Economy")
	var uid := str(eco.call("resolve_uid", "")) if eco else ""
	if uid == "":
		return   # no character is being played
	var key := table_for(target)
	var t := table(key)
	if target is Node3D:
		var inv := get_node_or_null(^"/root/Inventory")
		if inv and bool(inv.call("in_safe_zone", (target as Node3D).global_position)) and not bool(_cfg(t, "safe_zone_ok", false)):
			return   # nothing drops inside the home safe zone (the sparring targets and bosses are the exceptions)
	var lv := 1
	var lvv: Variant = target.get("level")
	if lvv is int or lvv is float:
		lv = maxi(int(lvv), 1)
	var opts := {"uid": uid, "level": lv}
	if bool(_cfg(t, "no_pity", false)):
		opts["pity"] = false   # creature-behaviour fix (Oct 14): a critter's material table never moves the pity count
	var res := roll_table(key, -1, 0.0, opts)
	grant(res, uid, "drop:" + key)
	_toast(res)
	kills_paid += 1
	last_result = res
	dropped.emit(target, res)


## Which table a dead node uses.
func table_for(target: Node) -> String:
	var tables: Dictionary = data.get("tables", {})
	var dt: Variant = target.get("drop_table")
	if dt != null and str(dt) != "" and tables.has(str(dt)):
		return str(dt)
	var sc: Script = target.get_script()
	if sc and sc.resource_path.contains("/sparring/"):
		var s := "sparring_" + str(target.get("section_name")) if target.get("section_name") != null else ""
		return s if tables.has(s) else "sparring_default"
	var k: Variant = target.get("kind")
	if k != null and tables.has(str(k)):
		return str(k)
	return "generic_" + size_of(target)


## The size tier of a node without a table: size_tier, cfg.size, or hit_radius.
func size_of(target: Node) -> String:
	var sizes: Dictionary = data.get("sizes", {})
	var st: Variant = target.get("size_tier")
	if st != null and sizes.has(str(st)):
		return str(st)
	var cfgv: Variant = target.get("cfg")
	if cfgv is Dictionary and sizes.has(str((cfgv as Dictionary).get("size", ""))):
		return str((cfgv as Dictionary)["size"])
	var hr: Variant = target.get("hit_radius")
	return size_for_radius(float(hr) if (hr is float or hr is int) else 1.0)


func size_for_radius(r: float) -> String:
	for pair: Array in data.get("size_by_radius", []):
		if r < float(pair[0]):
			return str(pair[1])
	return "boss"


func table(id: String) -> Dictionary:
	return (data.get("tables", {}) as Dictionary).get(id, {})


func has_table(id: String) -> bool:
	return (data.get("tables", {}) as Dictionary).has(id)


## A table's setting: the table's own, else its size tier's, else `fallback`.
func _cfg(t: Dictionary, key: String, fallback: Variant) -> Variant:
	if t.has(key):
		return t[key]
	var sz: Dictionary = (data.get("sizes", {}) as Dictionary).get(str(t.get("size", "")), {})
	return sz.get(key, fallback)


# --- the curve -----------------------------------------------------------------------------------------------------------------

func tier_names() -> Array:
	return data.get("tiers", ["scrap", "plain", "fine", "rare", "prize", "jackpot"])


func tier_index(tier: String, fallback: int = 0) -> int:
	var i := tier_names().find(tier)
	return i if i >= 0 else fallback


## The weight of every tier for a shift (0 = the curve itself; +1 tilts one step towards the better tiers).
func tier_weights(shift: float = 0.0) -> Array[float]:
	var curve: Dictionary = data.get("curve", {})
	var f := float(data.get("tier_shift_factor", 1.6))
	var out: Array[float] = []
	var names := tier_names()
	for i: int in names.size():
		out.append(float(curve.get(names[i], 0.0)) * pow(f, shift * float(i)))
	return out


func _draw_tier(w: Array[float], lo: int, hi: int) -> int:
	var total := 0.0
	for i: int in range(lo, hi + 1):
		total += w[i]
	if total <= 0.0:
		return lo
	var r := _rng_f() * total
	for i: int in range(lo, hi + 1):
		r -= w[i]
		if r < 0.0:
			return i
	return hi


var _use_rng: RandomNumberGenerator = null


func _rng_f() -> float:
	return (_use_rng if _use_rng else rng).randf()


func _rng_i(a: int, b: int) -> int:
	return (_use_rng if _use_rng else rng).randi_range(a, b)


func _band(level: int) -> Dictionary:
	for b: Dictionary in data.get("level_bands", []):
		if level >= int(b.get("min", 1)) and level <= int(b.get("max", 9999)):
			return b
	return {"currency_mult": 1.0, "tier_shift": 0.0}


## One item of tier index `ti` from the table's pools (a lower tier when that one is empty, then a higher one).
func _pick_item(pool_ids: Array, ti: int) -> Dictionary:
	var pools: Dictionary = data.get("pools", {})
	var names := tier_names()
	var order: Array[int] = []
	for i: int in range(ti, -1, -1):
		order.append(i)
	for i: int in range(ti + 1, names.size()):
		order.append(i)
	for i: int in order:
		var list: Array = []
		for pid: Variant in pool_ids:
			var p: Dictionary = pools.get(str(pid), {})
			list.append_array(((p.get("tiers", {}) as Dictionary).get(names[i], []) as Array))
		if list.is_empty():
			continue
		var total := 0.0
		for e: Array in list:
			total += float(e[1])
		var r := _rng_f() * total
		var chosen: Array = list[list.size() - 1]
		for e: Array in list:
			r -= float(e[1])
			if r < 0.0:
				chosen = e
				break
		var n := 1
		if chosen.size() >= 4:
			n = _rng_i(int(chosen[2]), int(chosen[3]))
		return {"id": str(chosen[0]), "count": n, "tier": str(names[ti])}
	return {}


# --- rolling -------------------------------------------------------------------------------------------------------------------

func roll_table(table_id: String, rolls: int = -1, tier_shift: float = 0.0, opts: Dictionary = {}) -> Dictionary:
	var res := {"table": table_id, "items": [], "shards": 0, "mimic": false, "first_clear": "", "rolls": 0, "dry": 0}
	var t := table(table_id)
	if t.is_empty():
		res["error"] = "no table"
		return res
	_use_rng = opts["rng"] if opts.get("rng") is RandomNumberGenerator else null
	var eco := get_node_or_null(^"/root/Economy")
	var persist := bool(opts.get("persist", true)) and eco != null
	var uid := str(eco.call("resolve_uid", str(opts.get("uid", "")))) if eco else str(opts.get("uid", ""))
	var names := tier_names()
	var last := names.size() - 1
	var level := maxi(int(opts.get("level", 1)), 1)
	var band := _band(level)
	var pools: Array = t.get("pools", [])
	# how many curve rolls
	var rr: Array = _cfg(t, "rolls", [1, 1])
	var n_rolls := rolls if rolls >= 0 else _rng_i(int(rr[0]), int(rr[1]))
	var bump := int(opts.get("bump_tier", 0))
	var mim: Dictionary = t.get("mimic", {})
	if bool(opts.get("force_mimic", false)) or (not mim.is_empty() and _rng_f() < float(mim.get("chance", 0.0))):
		if not mim.is_empty():
			res["mimic"] = true
			n_rolls = maxi(n_rolls, int(mim.get("rolls", 3)))
			bump += int(mim.get("bump_tier", 1))
	var shift := tier_shift + float(_cfg(t, "tier_shift", 0.0)) + float(band.get("tier_shift", 0.0))
	var w := tier_weights(shift)
	var lo := tier_index(str(t.get("min_tier", "")), 0) if t.has("min_tier") else 0
	var hi := tier_index(str(t.get("max_tier", "")), last) if t.has("max_tier") else last
	# pity
	var py: Dictionary = data.get("pity", {})
	var use_pity := bool(opts.get("pity", true))
	var soft := int(py.get("soft_after", 40))
	var hard := int(py.get("hard_at", 90))
	var prize_i := tier_index(str(py.get("tier", "prize")), 4)
	var dry := int(eco.call("pity", uid)) if (persist and use_pity) else int(opts.get("dry", 0))
	# the guaranteed extras first (at least the tier), then the curve rolls
	var plan: Array[int] = []   # per roll: the lowest tier it may be
	var g: Dictionary = _cfg(t, "guaranteed", {}) if _cfg(t, "guaranteed", null) is Dictionary else {}
	for _i: int in int(g.get("count", 0)):
		plan.append(tier_index(str(g.get("tier", "fine")), 2))
	for _i: int in n_rolls:
		plan.append(lo)
	var items: Array = res["items"]
	for floor_i: int in plan:
		var floor_idx := clampi(maxi(floor_i, lo), 0, last)
		var ti := _draw_tier(w, floor_idx, maxi(hi, floor_idx))
		ti = mini(ti + bump, last)
		if use_pity and ti < prize_i and prize_i <= hi:
			if dry >= hard - 1:
				ti = prize_i
			elif dry >= soft and _rng_f() < float(dry - soft + 1) / float(maxi(hard - soft, 1)):
				ti = prize_i
		if ti >= prize_i:
			dry = 0
		else:
			dry += 1
		var it := _pick_item(pools, ti)
		if not it.is_empty():
			items.append(it)
	res["rolls"] = plan.size()
	# a signature keepsake, outside the curve
	var sig: Dictionary = t.get("signature", {})
	if not sig.is_empty() and _rng_f() < float(sig.get("chance", 0.0)):
		var sc: Array = sig.get("count", [1, 1])
		items.append({"id": str(sig["item"]), "count": _rng_i(int(sc[0]), int(sc[1])), "tier": "rare"})
	# the first-clear keepsake, once per character
	var fc: Dictionary = t.get("first_clear", {})
	if not fc.is_empty():
		var key := str(opts.get("first_clear_id", table_id))
		var done := bool(eco.call("first_clear_done", key, uid)) if (persist and eco) else bool(opts.get("first_clear_done", false))
		if not done:
			items.append({"id": str(fc["item"]), "count": 1, "tier": "jackpot"})
			res["first_clear"] = str(fc["item"])
			res["first_clear_key"] = key
			if persist:
				eco.call("mark_first_clear", key, uid)
	# shards
	if not bool(opts.get("no_currency", false)) and _rng_f() < float(_cfg(t, "currency_chance", 1.0)):
		var cur: Array = _cfg(t, "currency", [0, 0])
		var base := _rng_i(int(cur[0]), int(cur[1]))
		var mult := float(band.get("currency_mult", 1.0)) * float(opts.get("currency_mult", 1.0))
		res["shards"] = maxi(roundi(float(base) * mult), 0)
	if persist and use_pity:
		eco.call("set_pity", dry, uid)
	res["dry"] = dry
	_use_rng = null
	return res


## Gives a result to a character: items into the Bag, shards into the purse. Returns what actually went in.
func grant(res: Dictionary, uid: String = "", reason: String = "") -> Dictionary:
	var eco := get_node_or_null(^"/root/Economy")
	var inv := get_node_or_null(^"/root/Inventory")
	var u := str(eco.call("resolve_uid", uid)) if eco else uid
	var out := {"items": [], "shards": 0}
	if inv and u != "":
		for it: Dictionary in res.get("items", []):
			var n := int(inv.call("add", str(it["id"]), int(it["count"]), {}, u))
			if n > 0:
				(out["items"] as Array).append({"id": str(it["id"]), "count": n, "tier": str(it.get("tier", ""))})
	if eco and u != "" and int(res.get("shards", 0)) > 0:
		var rc: Dictionary = eco.call("add", int(res["shards"]), reason if reason != "" else "drop:" + str(res.get("table", "")), u)
		out["shards"] = int(rc.get("delta", 0))
	return out


# --- build-1-40 B4: campaign tables ------------------------------------------------------------------------------------

## True for a table that belongs to the campaign (legacy rolls give nothing from it).
func is_campaign_table(table_id: String) -> bool:
	return bool(table(table_id).get("campaign", false))


## Rolls the typed "grant" block of a campaign table (LOOT_*, CAMP_SPECIES_*, CAMP_HUM_*). Gives nothing: the encounter
## director grants the result through Campaign.submit under the individual's receipt. Returns
##   {"table", "items": [{"id", "count", "state"}], "copper": int}  ({"error"} for an unknown or non-campaign table).
## Every item id is checked against Inventory.item (unknown ids are left out and listed in "skipped").
## opts: rng (a RandomNumberGenerator, else Drops.rng), class_id (equipment usable by this class is preferred).
## Grant block (data/economy/drops.json campaign_tables): materials as [{id, chance, count [a, b]}] or
## {count, choose_from [ids]}; copper {chance, range [a, b]} or {at_level} (canon LOOT formula already evaluated);
## component_token {id, count}; equipment {chance (default 1), count, pool [ids], base_roll, bonus_roll}.
func roll_campaign(table_id: String, opts: Dictionary = {}) -> Dictionary:
	var res := {"table": table_id, "items": [], "copper": 0, "skipped": []}
	var t := table(table_id)
	if t.is_empty() or not bool(t.get("campaign", false)):
		res["error"] = "no campaign table"
		return res
	var r: RandomNumberGenerator = opts["rng"] if opts.get("rng") is RandomNumberGenerator else rng
	var g: Dictionary = t.get("grant", {}) if t.get("grant") is Dictionary else {}
	var inv := get_node_or_null(^"/root/Inventory")
	var out: Array = res["items"]
	var mats: Variant = g.get("materials")
	if mats is Array:
		for m: Variant in mats:
			if m is Dictionary and r.randf() < float((m as Dictionary).get("chance", 1.0)):
				var cr: Array = (m as Dictionary).get("count", [1, 1])
				_add_unit(out, str((m as Dictionary)["id"]), r.randi_range(int(cr[0]), int(cr[maxi(cr.size() - 1, 0)])), {})
	elif mats is Dictionary:
		var pick: Array = (mats as Dictionary).get("choose_from", [])
		for _i: int in int((mats as Dictionary).get("count", 0)):
			if not pick.is_empty():
				_add_unit(out, str(pick[r.randi_range(0, pick.size() - 1)]), 1, {})
	var tok: Dictionary = g.get("component_token", {}) if g.get("component_token") is Dictionary else {}
	if not tok.is_empty():
		_add_unit(out, str(tok.get("id", "")), int(tok.get("count", 1)), {})
	var eq: Dictionary = g.get("equipment", {}) if g.get("equipment") is Dictionary else {}
	if not eq.is_empty() and r.randf() < float(eq.get("chance", 1.0)):
		var pool: Array = (eq.get("pool", []) as Array).duplicate()
		var cid := str(opts.get("class_id", ""))
		if cid != "" and inv:
			var usable: Array = []
			for id: Variant in pool:
				var allowed: Variant = (inv.call("item", str(id)) as Dictionary).get("allowed_classes")
				if not (allowed is Array) or (allowed as Array).is_empty() or (allowed as Array).has(cid):
					usable.append(id)
			if not usable.is_empty():
				pool = usable
		for _i: int in int(eq.get("count", 1)):
			if pool.is_empty():
				break
			var id := str(pool[r.randi_range(0, pool.size() - 1)])
			var rank := _weighted(r, eq.get("base_roll", BASE_ROLL) as Dictionary)
			var bonus := _weighted(r, eq.get("bonus_roll", BONUS_ROLL) as Dictionary)
			if bonus != "none" and bonus != "":
				rank = bonus
			var lvl := int((inv.call("item", id) as Dictionary).get("equip_level", 1)) if inv else 1
			_add_unit(out, id, 1, {"rarity": rank, "equip_level": lvl})
	# Tyler's woodland set (2026-10-20): the D13 boss guarantees one class-matched weapon on the first clear, then 15%
	# each. The first-clear flag goes back in res.flags so the caller sets it in the same Campaign submit as the items.
	if g.get("woodland_set") is Dictionary:
		WoodlandSet.register()   # once per process; the Bag must know the items or they are skipped below
		var wl: Dictionary = WoodlandSet.roll_d13(str(opts.get("class_id", "")), not WoodlandSet.first_clear_done(), r, g["woodland_set"] as Dictionary)
		for it: Variant in wl.get("items", []):
			_add_unit(out, str((it as Dictionary)["id"]), int((it as Dictionary).get("count", 1)), (it as Dictionary).get("state", {}) as Dictionary)
		if str(wl.get("flag", "")) != "":
			res["flags"] = [str(wl["flag"])]
	var cu: Dictionary = g.get("copper", {}) if g.get("copper") is Dictionary else {}
	if cu.get("at_level") != null:
		res["copper"] = maxi(int(cu["at_level"]), 0)
	elif cu.get("range") is Array and r.randf() < float(cu.get("chance", 1.0)):
		var cr2: Array = cu["range"]
		res["copper"] = r.randi_range(int(cr2[0]), int(cr2[maxi(cr2.size() - 1, 0)]))
	# only ids the Bag knows (an unknown id would refuse the whole Campaign grant)
	var known: Array = []
	for it: Variant in out:
		var d: Dictionary = it
		if inv == null or not (inv.call("item", str(d["id"])) as Dictionary).is_empty():
			known.append(d)
		else:
			(res["skipped"] as Array).append(str(d["id"]))
	res["items"] = known
	return res


func _add_unit(out: Array, id: String, count: int, state: Dictionary) -> void:
	if id == "" or count <= 0:
		return
	if state.is_empty():
		for e: Variant in out:
			var d: Dictionary = e
			if str(d["id"]) == id and (d.get("state", {}) as Dictionary).is_empty():
				d["count"] = int(d["count"]) + count
				return
	out.append({"id": id, "count": count, "state": state})


func _weighted(r: RandomNumberGenerator, w: Dictionary) -> String:
	var total := 0.0
	for k: Variant in w.keys():
		total += maxf(float(w[k]), 0.0)
	if total <= 0.0:
		return ""
	var x := r.randf() * total
	for k: Variant in w.keys():
		x -= maxf(float(w[k]), 0.0)
		if x <= 0.0:
			return str(k)
	return str(w.keys()[w.size() - 1])


## Rolls, gives and toasts in one call: the thing a chest, a node or a boss calls.
func open_table(table_id: String, rolls: int = -1, tier_shift: float = 0.0, opts: Dictionary = {}) -> Dictionary:
	var res := roll_table(table_id, rolls, tier_shift, opts)
	if res.has("error"):
		return res
	grant(res, str(opts.get("uid", "")), "drop:" + table_id)
	_toast(res)
	last_result = res
	return res


# --- the one toast line ----------------------------------------------------------------------------------------------------------

func item_name(id: String) -> String:
	var inv := get_node_or_null(^"/root/Inventory")
	var rec: Dictionary = inv.call("item", id) if inv else {}
	return str(rec.get("name", id.replace("_", " ").capitalize()))


## "+14 shards  |  Rift Silk, Wobbly Tooth" (best items first, at most a few named).
func toast_text(res: Dictionary) -> String:
	var parts: Array[String] = []
	var eco := get_node_or_null(^"/root/Economy")
	if int(res.get("shards", 0)) > 0:
		parts.append("+" + (str(eco.call("format_amount", int(res["shards"]))) if eco else "%d shards" % int(res["shards"])))
	var items: Array = (res.get("items", []) as Array).duplicate()
	items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return tier_index(str(a.get("tier", ""))) > tier_index(str(b.get("tier", ""))))
	var show := int(((config_notify()).get("show_items_max", 3)))
	var names: Array[String] = []
	for i: int in mini(show, items.size()):
		var it: Dictionary = items[i]
		names.append(item_name(str(it["id"])) + (" x%d" % int(it["count"]) if int(it["count"]) > 1 else ""))
	if items.size() > show:
		names.append("+%d more" % (items.size() - show))
	var text := ", ".join(parts)
	if not names.is_empty():
		text += ("   " if text != "" else "") + ", ".join(names)
	if bool(res.get("mimic", false)):
		text = "Mimic! " + text
	return text


func config_notify() -> Dictionary:
	var eco := get_node_or_null(^"/root/Economy")
	return ((eco.get("config") as Dictionary).get("notify", {}) as Dictionary) if eco else {}


func _toast(res: Dictionary) -> void:
	var text := toast_text(res)
	var nt := get_node_or_null(^"/root/Notify")
	if text == "" or nt == null:
		return
	var cn := config_notify()
	nt.call("post", str(cn.get("lane", "toast")), text, {"key": "loot_%d" % Time.get_ticks_msec(), "priority": 1, "seconds": float(cn.get("seconds", 3.0))})
