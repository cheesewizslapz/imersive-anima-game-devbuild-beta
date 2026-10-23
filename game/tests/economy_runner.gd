extends Node
## Economy test logic (economy helper, Oct 13, 2026). Run it either way:
##   godot --headless --path <proj> --script res://tests/test_economy.gd          (the SceneTree wrapper; exit code 0 = pass)
##   godot --headless --path <proj> res://tests/test_economy.tscn                  (the same logic as a scene: what the Godot MCP runs)
## Checks: every id in the data resolves; the tier curve over 10,000 rolls and over 10,000 kills of every size tier;
## chest / secret chest / mimic / boss / world-boss rules; pity never passes its hard cap; currency add / spend / receipts;
## the purse survives the roster file and a save (and an old save and an old roster with no economy field load with 0);
## the Drops hook fires on fake combat_targets (and not twice for one death); vendors and scrap.
## Prints lines starting with ECON and ends with "ECON RESULT PASS" or "ECON RESULT FAIL".

signal finished(ok: bool)

const DIR := "user://economy_test"
const UID := "chr-0000ec01"
const UID2 := "chr-0000ec02"
const FAKE := "res://tests/economy_fake_target.gd"

var fails := 0
var eco: Node
var drops: Node
var inv: Node
var roster: Node
var saves: Node
var notify: Node
var vend: Node


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("ECON %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _near(obs: float, expected: float, n: int) -> bool:
	var sd := sqrt(maxf(expected * (1.0 - expected), 1e-9) / float(maxi(n, 1)))
	return absf(obs - expected) <= 4.0 * sd + 0.001


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout


func _frames(n: int) -> void:
	for _i in n:
		await get_tree().process_frame


static func _rm_rf(p: String) -> void:
	var d := DirAccess.open(p)
	if d == null:
		return
	for f: String in d.get_files():
		DirAccess.remove_absolute(p.path_join(f))
	for s: String in d.get_directories():
		_rm_rf(p.path_join(s))
		DirAccess.remove_absolute(p.path_join(s))
	DirAccess.remove_absolute(p)


func _write(p: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(p.get_base_dir())
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _total(bag: Array) -> int:
	var n := 0
	for e: Dictionary in bag:
		n += int(e["count"])
	return n


func run() -> void:
	await get_tree().process_frame
	eco = get_node("/root/Economy")
	drops = get_node("/root/Drops")
	inv = get_node("/root/Inventory")
	roster = get_node("/root/CharacterRoster")
	saves = get_node("/root/SaveManager")
	notify = get_node("/root/Notify")
	vend = get_node("/root/Vendors")
	var gd := ProjectSettings.globalize_path(DIR)
	_rm_rf(gd)
	DirAccess.make_dir_recursive_absolute(gd + "/saves")
	# a scratch roster in the OLD format: two characters, no economy field at all
	_write(DIR + "/roster.json", JSON.stringify({"version": 1, "active": UID, "characters": [
		{"uid": UID, "name": "Tester One", "body": "gorran"}, {"uid": UID2, "name": "Tester Two", "body": "gorran"}]}))
	roster.set("path", DIR + "/roster.json")
	roster.call("load_roster")
	inv.set("path", DIR + "/inventory.json")
	inv.set("bags", {})
	saves.set("save_dir", DIR + "/saves/")
	saves.set("autosave_enabled", false)
	root_photos(gd)
	_data_checks()
	_curve_checks()
	_rule_checks()
	_pity_checks()
	_currency_checks()
	_persistence_checks()
	await _hook_checks()
	_vendor_checks()
	_rm_rf(gd)
	print("ECON failures: %d" % fails)
	print("ECON RESULT %s" % ("PASS" if fails == 0 else "FAIL"))
	finished.emit(fails == 0)


func root_photos(gd: String) -> void:
	var gp := get_node_or_null("/root/GamePhotos")
	if gp:
		gp.set("folder_override", gd + "/photos/")


# --- 1) the data ---------------------------------------------------------------------------------------------------------------

func _data_checks() -> void:
	var d: Dictionary = drops.get("data")
	var tables: Dictionary = d["tables"]
	var pools: Dictionary = d["pools"]
	var missing: Array[String] = []
	for pid: String in pools:
		for tier: String in (pools[pid]["tiers"] as Dictionary):
			for e: Array in pools[pid]["tiers"][tier]:
				if (inv.call("item", str(e[0])) as Dictionary).is_empty():
					missing.append("%s/%s/%s" % [pid, tier, e[0]])
	for tid: String in tables:
		var t: Dictionary = tables[tid]
		for key: String in ["signature", "first_clear"]:
			if t.has(key) and (inv.call("item", str((t[key] as Dictionary)["item"])) as Dictionary).is_empty():
				missing.append("%s/%s" % [tid, key])
		for pid: Variant in t.get("pools", []):
			if not pools.has(str(pid)):
				missing.append("%s/pool %s" % [tid, pid])
	var vd: Dictionary = vend.get("data")
	for vid: String in (vd["vendors"] as Dictionary):
		for e: Dictionary in vd["vendors"][vid]["stock"]:
			if (inv.call("item", str(e["item"])) as Dictionary).is_empty():
				missing.append("vendor %s/%s" % [vid, e["item"]])
	_check(missing.is_empty(), "every item id in the drop tables, signatures, first clears and vendor stock exists", str(missing))
	var want := ["rift_hound", "split_stag", "mirror_boar", "void_bear", "mirror_moth", "shard_crab", "gravity_bulb", "split_worm", "shell_titan",
		"hat_imp", "glass_crow", "hollow_giant", "ribbon_serpent", "rift_roc", "snap_bloom", "geode_golem", "mirror_spider", "gulp_toad",
		"shardfang", "bramblejaw", "generic_small", "generic_medium", "generic_large", "generic_very_large", "generic_boss",
		"world_boss_dragon", "world_boss_demon", "chest", "secret_chest"]
	var lacking: Array[String] = []
	for k: String in want:
		if not tables.has(k):
			lacking.append(k)
	_check(lacking.is_empty(), "a table exists for every requested kind, the size fallbacks, the world bosses and the chests", str(lacking))
	var bad_len: Array[String] = []
	for it: Dictionary in (JSON.parse_string(FileAccess.get_file_as_string("res://data/economy/items.json")) as Dictionary)["items"]:
		if str(it["id"]).length() > 24:
			bad_len.append(str(it["id"]))
	_check(bad_len.is_empty(), "new item ids are readable text of 24 characters or fewer", str(bad_len))
	_check(eco.call("currency_name") == "shards" and eco.call("format_amount", 1) == "1 shard" and eco.call("format_amount", 5) == "5 shards", "the currency name is one data string", str(eco.call("format_amount", 5)))


# --- 2) the curve ----------------------------------------------------------------------------------------------------------------

func _tier_counts(items: Array, skip: int) -> Dictionary:
	var c: Dictionary = {}
	for i: int in range(skip, items.size()):
		var t := str((items[i] as Dictionary)["tier"])
		c[t] = int(c.get(t, 0)) + 1
	return c


func _expected(shift: float) -> Array[float]:
	var w: Array[float] = drops.call("tier_weights", shift)
	var total := 0.0
	for x: float in w:
		total += x
	var out: Array[float] = []
	for x: float in w:
		out.append(x / total)
	return out


func _curve_checks() -> void:
	var names: Array = drops.call("tier_names")
	var r := RandomNumberGenerator.new()
	r.seed = 20261013
	# 10,000 rolls straight off the curve
	var res: Dictionary = drops.call("roll_table", "generic_small", 10000, 0.0, {"persist": false, "pity": false, "rng": r, "no_currency": true})
	var cnt := _tier_counts(res["items"], 0)
	var ex := _expected(0.0)
	var ok := true
	var line := ""
	for i: int in names.size():
		var obs := float(cnt.get(names[i], 0)) / 10000.0
		ok = ok and _near(obs, ex[i], 10000)
		line += "%s %.2f%% (table %.2f%%)  " % [names[i], obs * 100.0, ex[i] * 100.0]
	_check(ok and (res["items"] as Array).size() == 10000, "10,000 rolls match the tier curve (38 / 36 / 18 / 6 / 1.8 / 0.2)", line)
	_check(absf(ex[0] - 0.38) < 1e-6 and absf(ex[4] - 0.018) < 1e-6 and absf(ex[5] - 0.002) < 1e-6, "the shipped curve is the planned one")
	# 10,000 kills of every size tier
	for s: String in ["small", "medium", "large", "very_large", "boss"]:
		var tid := "generic_" + s
		var _t: Dictionary = drops.call("table", tid)
		var sz: Dictionary = (drops.get("data") as Dictionary)["sizes"][s]
		var shift := float(sz.get("tier_shift", 0.0))
		var g: Dictionary = sz.get("guaranteed", {})
		var skip := int(g.get("count", 0))
		var all: Array = []
		var lo_c := 1 << 30
		var hi_c := 0
		var rolls_ok := true
		var cur: Array = sz["currency"]
		for _k: int in 10000:
			var kr: Dictionary = drops.call("roll_table", tid, -1, 0.0, {"persist": false, "pity": false, "rng": r, "first_clear_done": true})
			var its: Array = kr["items"]
			rolls_ok = rolls_ok and its.size() >= skip + int((sz["rolls"] as Array)[0]) and its.size() <= skip + int((sz["rolls"] as Array)[1])
			if skip > 0:
				rolls_ok = rolls_ok and drops.call("tier_index", str((its[0] as Dictionary)["tier"])) >= drops.call("tier_index", str(g["tier"]))
			all.append_array(its.slice(skip))
			if int(kr["shards"]) > 0 or float(sz.get("currency_chance", 1.0)) >= 1.0:
				lo_c = mini(lo_c, int(kr["shards"]))
				hi_c = maxi(hi_c, int(kr["shards"]))
		var c2 := _tier_counts(all, 0)
		var e2 := _expected(shift)
		var good := true
		var ln := ""
		for i: int in names.size():
			var o := float(c2.get(names[i], 0)) / float(maxi(all.size(), 1))
			good = good and _near(o, e2[i], all.size())
			ln += "%s %.2f/%.2f  " % [names[i], o * 100.0, e2[i] * 100.0]
		_check(good and rolls_ok, "%s: 10,000 kills follow the curve (observed/table %%) and roll counts" % s, ln)
		var cur_ok := hi_c <= int(cur[1]) and (lo_c >= int(cur[0]) or float(sz.get("currency_chance", 1.0)) < 1.0)
		_check(cur_ok, "%s: shards stay in %d-%d" % [s, int(cur[0]), int(cur[1])], "saw %d-%d" % [lo_c, hi_c])
	# the shift and the level bands move odds the right way
	var base := _expected(0.0)
	var up := _expected(1.0)
	_check(up[4] + up[5] > base[4] + base[5] and up[0] < base[0], "a tier shift tilts the curve towards better tiers (dungeon tiers)", "prize+ %.2f%% -> %.2f%%" % [(base[4] + base[5]) * 100.0, (up[4] + up[5]) * 100.0])
	var lv1: Dictionary = drops.call("roll_table", "generic_large", 0, 0.0, {"persist": false, "pity": false, "rng": r, "level": 1})
	var shard_lo := 0
	var shard_hi := 0
	for _k: int in 300:
		shard_lo += int((drops.call("roll_table", "generic_large", 0, 0.0, {"persist": false, "pity": false, "rng": r, "level": 1}) as Dictionary)["shards"])
		shard_hi += int((drops.call("roll_table", "generic_large", 0, 0.0, {"persist": false, "pity": false, "rng": r, "level": 60}) as Dictionary)["shards"])
	_check(shard_hi > shard_lo * 4 and lv1.has("shards"), "a level 60 monster pays far more shards than level 1", "%d vs %d over 300 kills" % [shard_hi, shard_lo])


# --- 3) chests, bosses ---------------------------------------------------------------------------------------------------------

func _rule_checks() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 77
	var mim := 0
	var shape_ok := true
	var tier_sum_n := 0.0
	var tier_sum_m := 0.0
	var n_n := 0
	var n_m := 0
	for _k: int in 10000:
		var c: Dictionary = drops.call("roll_table", "chest", -1, 0.0, {"persist": false, "pity": false, "rng": r})
		var items: Array = c["items"]
		if bool(c["mimic"]):
			mim += 1
			shape_ok = shape_ok and items.size() == 3
			for it: Dictionary in items:
				tier_sum_m += float(drops.call("tier_index", str(it["tier"])))
				n_m += 1
		else:
			shape_ok = shape_ok and items.size() == 2
			for it: Dictionary in items:
				tier_sum_n += float(drops.call("tier_index", str(it["tier"])))
				n_n += 1
	_check(_near(float(mim) / 10000.0, 0.125, 10000), "a chest is a mimic 1 time in 8", "%.2f%%" % (float(mim) / 100.0))
	_check(shape_ok, "a chest gives 2 rolls; a mimic gives 3")
	_check(tier_sum_m / float(maxi(n_m, 1)) > tier_sum_n / float(maxi(n_n, 1)) + 0.5, "a mimic pays about one tier up", "avg tier %.2f vs %.2f" % [tier_sum_m / float(maxi(n_m, 1)), tier_sum_n / float(maxi(n_n, 1))])
	var floor_ok := true
	var count_ok := true
	for _k: int in 10000:
		var s: Dictionary = drops.call("roll_table", "secret_chest", -1, 0.0, {"persist": false, "pity": false, "rng": r})
		count_ok = count_ok and (s["items"] as Array).size() == 3
		for it: Dictionary in s["items"]:
			floor_ok = floor_ok and drops.call("tier_index", str(it["tier"])) >= 2
	_check(floor_ok and count_ok, "a secret chest gives 3 rolls and never anything below fine")
	var boss_ok := true
	for _k: int in 2000:
		var b: Dictionary = drops.call("roll_table", "generic_boss", -1, 0.0, {"persist": false, "pity": false, "rng": r, "first_clear_done": true})
		var its: Array = b["items"]
		boss_ok = boss_ok and its.size() == 4 and drops.call("tier_index", str((its[0] as Dictionary)["tier"])) >= 2
	_check(boss_ok, "a boss always gives a fine-or-better item plus 3 rolls")
	# first clears: once per character, per boss key
	var f1: Dictionary = drops.call("roll_table", "shell_titan", -1, 0.0, {"uid": UID, "pity": false, "rng": r})
	var f2: Dictionary = drops.call("roll_table", "shell_titan", -1, 0.0, {"uid": UID, "pity": false, "rng": r})
	var f3: Dictionary = drops.call("roll_table", "shell_titan", -1, 0.0, {"uid": UID2, "pity": false, "rng": r})
	_check(f1["first_clear"] == "keep_fc_shell_titan" and f2["first_clear"] == "" and f3["first_clear"] == "keep_fc_shell_titan", "the first-clear keepsake comes once per character", "%s / %s / %s" % [f1["first_clear"], f2["first_clear"], f3["first_clear"]])
	for wb: String in ["world_boss_dragon", "world_boss_demon"]:
		var okw := true
		var many := 0
		for _k: int in 500:
			var w: Dictionary = drops.call("roll_table", wb, -1, 0.0, {"persist": false, "pity": false, "rng": r, "first_clear_done": true})
			var wi: Array = w["items"]
			many = wi.size()
			okw = okw and wi.size() >= 8 + 2 and drops.call("tier_index", str((wi[0] as Dictionary)["tier"])) >= 2 and drops.call("tier_index", str((wi[1] as Dictionary)["tier"])) >= 2
		_check(okw, "%s: two guaranteed fine-or-better, many rolls" % wb, "%d items" % many)
	var d1: Dictionary = drops.call("roll_table", "world_boss_dragon", -1, 0.0, {"uid": UID, "pity": false, "rng": r})
	var d2: Dictionary = drops.call("roll_table", "world_boss_dragon", -1, 0.0, {"uid": UID, "pity": false, "rng": r})
	_check(d1["first_clear"] == "keep_fc_dragon" and d2["first_clear"] == "", "world_boss_dragon: first-clear keepsake once")
	eco.call("record", UID)["first_clears"].clear()
	eco.call("record", UID2)["first_clears"].clear()


# --- 4) pity ---------------------------------------------------------------------------------------------------------------------

func _pity_checks() -> void:
	var py: Dictionary = (drops.get("data") as Dictionary)["pity"]
	var hard := int(py["hard_at"])
	var soft := int(py["soft_after"])
	var prize_i := int(drops.call("tier_index", str(py["tier"])))
	var r := RandomNumberGenerator.new()
	r.seed = 4242
	# worst luck: prizes almost impossible, so pity alone must deliver one every hard_at rolls
	var dry := 0
	var streak := 0
	var max_run := 0
	var prizes := 0
	for _k: int in 2000:
		var one: Dictionary = drops.call("roll_table", "generic_small", 1, -8.0, {"persist": false, "rng": r, "dry": dry, "no_currency": true})
		dry = int(one["dry"])
		if drops.call("tier_index", str((one["items"][0] as Dictionary)["tier"])) >= prize_i:
			prizes += 1
			streak = 0
		else:
			streak += 1
			max_run = maxi(max_run, streak)
	_check(max_run <= hard - 1 and prizes >= int(2000.0 / hard) and dry < hard, "pity: even with no luck a prize comes before the %dth roll and the counter never passes the cap" % hard, "longest dry streak %d, %d prizes" % [max_run, prizes])
	# the hard cap on its own (soft pity switched off for this check): exactly every hard_at rolls
	var pyd: Dictionary = (drops.get("data") as Dictionary)["pity"]
	pyd["soft_after"] = 1000000
	dry = 0
	streak = 0
	max_run = 0
	prizes = 0
	for _k: int in 2000:
		var one3: Dictionary = drops.call("roll_table", "generic_small", 1, -8.0, {"persist": false, "rng": r, "dry": dry, "no_currency": true})
		dry = int(one3["dry"])
		if drops.call("tier_index", str((one3["items"][0] as Dictionary)["tier"])) >= prize_i:
			prizes += 1
			streak = 0
		else:
			streak += 1
			max_run = maxi(max_run, streak)
	pyd["soft_after"] = soft
	_check(max_run == hard - 1 and prizes == int(2000.0 / hard), "pity: the hard cap alone gives a prize on exactly the %dth dry roll, never later" % hard, "longest dry streak %d, %d prizes" % [max_run, prizes])
	# normal luck, 100,000 rolls
	dry = 0
	streak = 0
	max_run = 0
	prizes = 0
	var past_soft := 0
	for _k: int in 100000:
		var one2: Dictionary = drops.call("roll_table", "generic_small", 1, 0.0, {"persist": false, "rng": r, "dry": dry, "no_currency": true})
		dry = int(one2["dry"])
		if drops.call("tier_index", str((one2["items"][0] as Dictionary)["tier"])) >= prize_i:
			prizes += 1
			streak = 0
		else:
			streak += 1
			max_run = maxi(max_run, streak)
			if streak > soft:
				past_soft += 1
	var rate := float(prizes) / 100000.0
	_check(max_run < hard and dry < hard, "pity: over 100,000 normal rolls no dry streak reaches %d" % hard, "longest dry streak %d" % max_run)
	_check(rate >= 0.0195 and rate < 0.03, "pity: the prize rate is the table's 2%% plus a little", "%.2f%%, %d rolls ran past the soft start (%d)" % [rate * 100.0, past_soft, soft])
	# the saved counter, per character
	eco.call("set_pity", 0, UID)
	for _k: int in 400:
		drops.call("roll_table", "generic_small", 1, -8.0, {"uid": UID, "rng": r, "no_currency": true})
		if int(eco.call("pity", UID)) >= hard:
			break
	_check(int(eco.call("pity", UID)) < hard and int(eco.call("pity", UID2)) == 0, "the saved pity counter stays under the cap and is per character", "A %d, B %d" % [int(eco.call("pity", UID)), int(eco.call("pity", UID2))])


# --- 5) currency -------------------------------------------------------------------------------------------------------------------

func _currency_checks() -> void:
	_check(eco.call("balance", UID) == 0 and eco.call("balance", UID2) == 0, "a character with no economy field starts at 0 shards (old roster)")
	var rc: Dictionary = eco.call("add", 100, "test add", UID)
	_check(int(rc.get("delta", 0)) == 100 and int(rc.get("balance", 0)) == 100 and eco.call("balance", UID) == 100, "add pays in and gives a receipt", str(rc))
	var sp: Dictionary = eco.call("spend", 30, "test spend", UID)
	_check(int(sp.get("balance", -1)) == 70 and int(sp.get("delta", 0)) == -30, "spend takes shards and gives a receipt", str(sp))
	_check((eco.call("spend", 71, "too much", UID) as Dictionary).is_empty() and eco.call("balance", UID) == 70 and not bool(eco.call("can_afford", 71, UID)) and bool(eco.call("can_afford", 70, UID)), "spending more than you have is refused and changes nothing")
	_check((eco.call("add", 0, "zero", UID) as Dictionary).is_empty() and (eco.call("add", -5, "neg", UID) as Dictionary).is_empty() and (eco.call("spend", 0, "zero", UID) as Dictionary).is_empty(), "zero and negative amounts are refused")
	_check(eco.call("balance", UID2) == 0, "shards belong to the character, not the world")
	for i: int in 70:
		eco.call("add", 1, "bulk %d" % i, UID)
	var rcs: Array = eco.call("receipts", UID)
	_check(rcs.size() == 50 and str((rcs[49] as Dictionary)["reason"]) == "bulk 69" and int((rcs[49] as Dictionary)["balance"]) == 140, "receipts keep the last 50 changes, newest last", "%d kept" % rcs.size())
	eco.call("add", 5, "a very very long reason that goes on and on", UID)
	_check((eco.call("receipts", UID).back() as Dictionary)["reason"].length() <= 24, "a receipt's reason is cut to 24 characters")
	var top := int((eco.get("config") as Dictionary)["max_balance"])
	eco.call("record", UID2)["shards"] = top - 3
	var capped: Dictionary = eco.call("add", 100, "cap", UID2)
	_check(int(capped.get("delta", 0)) == 3 and eco.call("balance", UID2) == top, "the balance stops at its cap")
	eco.call("record", UID2)["shards"] = 0
	eco.call("record", UID2)["receipts"].clear()


# --- 6) saving and loading ---------------------------------------------------------------------------------------------------------

func _persistence_checks() -> void:
	var gd := ProjectSettings.globalize_path(DIR)
	var bal := int(eco.call("balance", UID))
	eco.call("set_pity", 17, UID)
	eco.call("mark_first_clear", "some_boss", UID)
	var state: Dictionary = eco.call("save_state")
	var text := JSON.stringify(state)
	var back: Dictionary = JSON.parse_string(text)
	eco.call("record", UID)["shards"] = 0
	eco.call("record", UID)["pity"].clear()
	eco.call("record", UID)["first_clears"].clear()
	eco.call("load_state", back)
	_check(eco.call("balance", UID) == bal and eco.call("pity", UID) == 17 and bool(eco.call("first_clear_done", "some_boss", UID)) and (eco.call("receipts", UID) as Array).size() == 50, "the purse, pity, first clears and receipts round-trip through save_state / JSON / load_state", "balance %d" % bal)
	# the roster file keeps it between saves
	eco.call("flush")
	roster.call("load_roster")
	_check(eco.call("balance", UID) == bal and eco.call("pity", UID) == 17, "the purse is in the roster file (survives a reload)", "balance %d" % eco.call("balance", UID))
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIR + "/roster.json"))
	_check(raw is Dictionary and int((((raw as Dictionary)["characters"] as Array)[0] as Dictionary).get("economy", {}).get("shards", -1)) == bal, "the roster file stores shards inside the character, not the player")
	# a real save slot
	var data: Dictionary = saves.call("gather", "slot_1", "manual")
	var sec: Variant = data.get("economy")
	_check(int((data["meta"] as Dictionary)["version"]) == 4 and sec is Dictionary and ((sec as Dictionary)["characters"] as Dictionary).has(UID), "a new save is version 4 with an economy section per character")
	_check(int(((data["player"] as Dictionary).get("shards", 0))) == 0 and not (data["player"] as Dictionary).has("shards"), "no money in the player section")
	_write(DIR + "/saves/slot_1.json", JSON.stringify(data, "\t"))
	var rd: Dictionary = saves.call("read_save", "slot_1")
	_check(not rd.is_empty() and ((rd["data"] as Dictionary)["economy"] as Dictionary)["characters"].has(UID), "a version 4 save reads back")
	# an old (version 3) save with no economy section
	var old: Dictionary = data.duplicate(true)
	old.erase("economy")
	(old["meta"] as Dictionary)["version"] = 3
	_write(DIR + "/saves/slot_2.json", JSON.stringify(old, "\t"))
	var ro: Dictionary = saves.call("read_save", "slot_2")
	var od: Dictionary = ro.get("data", {})
	_check(not od.is_empty() and int((od["meta"] as Dictionary)["version"]) == 4 and od["economy"] is Dictionary and (od["economy"] as Dictionary).is_empty(), "an old save with no economy field loads and is upgraded to version 4 (empty economy)")
	eco.call("load_state", od["economy"] as Dictionary)   # what load_slot does with it: nothing, since it is empty
	_check(eco.call("balance", UID) == bal, "an old save leaves each character's purse alone")
	# an old save whose section lacks a character: that character keeps what it has; a character with no entry reads 0
	var partial := {"version": 1, "characters": {UID2: {"shards": 55.0}}}
	eco.call("load_state", partial)
	_check(eco.call("balance", UID2) == 55 and eco.call("balance", UID) == bal and (eco.call("receipts", UID2) as Array).is_empty(), "a partial section (shards only, a float from JSON) loads safely")
	eco.call("record", UID2)["shards"] = 0
	DirAccess.remove_absolute(gd + "/saves/slot_1.json")
	DirAccess.remove_absolute(gd + "/saves/slot_2.json")


# --- 7) the hook -------------------------------------------------------------------------------------------------------------------

func _fake(kind: String, radius: float, group: bool, extra: Dictionary = {}) -> Node3D:
	var n := Node3D.new()
	n.set_script(load(FAKE))
	n.set("kind", kind)
	n.set("hit_radius", radius)
	for k: String in extra:
		n.set(k, extra[k])
	if group:
		n.add_to_group(&"combat_target")
	add_child(n)
	n.global_position = Vector3(420.0, 0.0, 420.0)
	return n


func _hook_checks() -> void:
	roster.set("active_uid", UID)
	inv.call("bag", UID)
	var h0 := int(drops.call("hooked_count"))
	var mon := _fake("rift_hound", 1.4, true)
	await _frames(2)
	_check(int(drops.call("hooked_count")) == h0 + 1, "the hook connects a new combat_target as it enters the tree")
	var s0 := int(eco.call("balance", UID))
	var b0 := _total(inv.call("bag", UID))
	var kp := int(drops.get("kills_paid"))
	var nh := (notify.get("history") as Array).size()
	mon.emit_signal("died", mon)
	await _frames(2)
	var res: Dictionary = drops.get("last_result")
	var gained := int(eco.call("balance", UID)) - s0
	var items_in := _total(inv.call("bag", UID)) - b0
	var want_items := 0
	for it: Dictionary in res.get("items", []):
		want_items += int(it["count"])
	_check(res.get("table") == "rift_hound" and int(drops.get("kills_paid")) == kp + 1, "a death rolls the kind's table (rift_hound)", str(res.get("table")))
	_check(gained == int(res["shards"]) and gained >= 6 and gained <= 16, "the shards land in the character's purse", "+%d" % gained)
	_check(items_in == want_items and want_items >= 1, "the items land in the Bag", "+%d items" % items_in)
	var hist: Array = notify.get("history")
	_check(hist.size() == nh + 1 and str((hist.back() as Dictionary)["lane"]) == "toast" and str((hist.back() as Dictionary)["text"]).contains("shard"), "exactly one Notify line is shown", str((hist.back() as Dictionary)["text"]) if not hist.is_empty() else "")
	_check(get_tree().get_nodes_in_group(&"bag_pickup").is_empty(), "no second set of old-style pickups for a node Drops pays")
	_check((eco.call("receipts", UID).back() as Dictionary)["reason"] == "drop:rift_hound", "the purse receipt says where it came from")
	mon.emit_signal("died", mon)
	await _frames(2)
	_check(int(drops.get("kills_paid")) == kp + 1, "one death signalled twice at once pays once")
	await _wait(0.5)
	mon.emit_signal("died", mon)   # respawned and killed again
	await _frames(2)
	_check(int(drops.get("kills_paid")) == kp + 2, "the same monster killed again later pays again")
	mon.queue_free()
	# an unknown kind falls back to the size tier by hit_radius
	var odd := _fake("mystery_thing", 3.5, true)
	await _frames(2)
	odd.emit_signal("died", odd)
	await _frames(2)
	_check((drops.get("last_result") as Dictionary).get("table") == "generic_very_large", "an unknown kind falls back to its size tier by hit_radius (3.5 m: very large)", str((drops.get("last_result") as Dictionary).get("table")))
	odd.queue_free()
	var tiny := _fake("", 0.5, true)
	await _frames(2)
	tiny.emit_signal("died", tiny)
	await _frames(2)
	_check((drops.get("last_result") as Dictionary).get("table") == "generic_small", "a tiny unknown thing uses generic_small", str((drops.get("last_result") as Dictionary).get("table")))
	tiny.queue_free()
	# a boss that only has the signals (not in the group), naming its own table
	var boss := _fake("", 6.0, false, {"drop_table": "world_boss_dragon"})
	await _frames(2)
	boss.emit_signal("died", boss)
	await _frames(2)
	var br: Dictionary = drops.get("last_result")
	_check(br.get("table") == "world_boss_dragon" and br.get("first_clear") == "keep_fc_dragon" and (br["items"] as Array).size() >= 12, "a boss with a hit_taken signal is hooked, uses its drop_table and pays its first-clear keepsake", "%d items" % (br["items"] as Array).size())
	var held := 0
	for e: Dictionary in inv.call("bag", UID):
		if str(e["id"]) == "keep_fc_dragon":
			held += int(e["count"])
	_check(held == 1, "the keepsake is in the Bag", str(held))
	boss.queue_free()
	# a level scales the pay
	var strong := _fake("shardfang", 1.4, true, {"level": 60})
	await _frames(2)
	var s1 := int(eco.call("balance", UID))
	strong.emit_signal("died", strong)
	await _frames(2)
	_check(int(eco.call("balance", UID)) - s1 >= 6 * 7, "a level 60 shardfang pays the level band's bigger shards", "+%d" % (int(eco.call("balance", UID)) - s1))
	strong.queue_free()
	# a bare stand-in (died only) is left to the Inventory's old pickup tables
	var bare := Node3D.new()
	bare.set_script(load("res://tests/bag_test_monster.gd"))
	add_child(bare)
	_check(not bool(drops.call("owns", bare)) and bool(drops.call("owns", _fake("x", 1.0, true))), "Drops owns contract nodes only; a died-only stand-in stays with the Inventory")
	bare.queue_free()
	# a real sparring target
	var cn: Node3D = load("res://scripts/sparring/crystal_construct.gd").new()
	cn.set("section_name", "construct")
	add_child(cn)
	cn.global_position = Vector3(420.0, 0.0, 420.0)
	await _frames(3)
	var kp2 := int(drops.get("kills_paid"))
	cn.call("take_hit", {"amount": 99999.0, "kind": "heavy", "element": "", "source": null, "point": cn.global_position, "dir": Vector3.FORWARD, "knockback": 0.0, "stagger": 0.0})
	await _frames(3)
	_check(int(drops.get("kills_paid")) == kp2 + 1 and (drops.get("last_result") as Dictionary).get("table") == "sparring_construct", "a real sparring construct pays from its sparring table", str((drops.get("last_result") as Dictionary).get("table")))
	cn.queue_free()
	# no active character: nothing is paid and nothing breaks
	roster.set("active_uid", "")
	var ghost := _fake("rift_hound", 1.4, true)
	await _frames(2)
	var kp3 := int(drops.get("kills_paid"))
	ghost.emit_signal("died", ghost)
	await _frames(2)
	_check(int(drops.get("kills_paid")) == kp3, "no active character: no payout, no error")
	ghost.queue_free()
	roster.set("active_uid", UID)
	# chests and nodes call open_table
	var s2 := int(eco.call("balance", UID))
	var cr: Dictionary = drops.call("open_table", "chest", -1, 0.0, {"uid": UID})
	_check(not cr.has("error") and int(eco.call("balance", UID)) - s2 == int(cr["shards"]) and (cr["items"] as Array).size() >= 2, "open_table('chest') rolls, gives and toasts in one call", "%d items, +%d" % [(cr["items"] as Array).size(), int(cr["shards"])])
	_check((drops.call("open_table", "no_such_table", -1, 0.0, {}) as Dictionary).has("error"), "an unknown table answers with an error, not a crash")


# --- 8) vendors and scrap ----------------------------------------------------------------------------------------------------------

func _count(id: String) -> int:
	return int(eco.call("count_item", id, UID))


func _vendor_checks() -> void:
	eco.call("record", UID)["shards"] = 100
	var p0 := _count("red_potion")
	var b: Dictionary = vend.call("buy", "gloop_scrapper", "red_potion", 2, UID)
	_check(bool(b["ok"]) and _count("red_potion") == p0 + 2 and eco.call("balance", UID) == 100 - 60 and int(b["spent"]) == 60, "buy: pays shards and puts the item in the Bag", str(b))
	var l0 := _count("lantern")
	var poor: Dictionary = vend.call("buy", "gloop_scrapper", "lantern", 1, UID)
	_check(not bool(poor["ok"]) and poor["reason"] == "cannot afford" and _count("lantern") == l0 and eco.call("balance", UID) == 40, "buy: refused when you cannot afford it, nothing changes", str(poor))
	_check(not bool(vend.call("buy", "gloop_scrapper", "moon_charm", 1, UID)["ok"]) and not bool(vend.call("buy", "nobody", "red_potion", 1, UID)["ok"]), "buy: an item the vendor does not stock, or no such vendor, is refused")
	var s: Dictionary = vend.call("sell", "gloop_scrapper", "red_potion", 2, UID)
	_check(bool(s["ok"]) and _count("red_potion") == p0 and int(s["earned"]) == 18 and eco.call("balance", UID) == 58, "sell: takes the items and pays shards (less than they cost)", str(s))
	_check(not bool(vend.call("sell", "gloop_scrapper", "red_potion", 1, UID)["ok"]), "sell: you cannot sell what you do not carry")
	_check(int(vend.call("sell_price", "gloop_scrapper", "junk_void_lint")) > int(vend.call("sell_price", "madam_odds", "junk_void_lint")) and int(vend.call("sell_price", "gloop_scrapper", "red_potion")) < int(vend.call("buy_price", "gloop_scrapper", "red_potion")), "the scrapper pays more for junk; every sale pays less than the matching purchase")
	var loop_ok := true
	for it: Dictionary in vend.call("stock", "gloop_scrapper") + vend.call("stock", "madam_odds"):
		for vid: String in ["gloop_scrapper", "madam_odds"]:
			var bp := int(vend.call("buy_price", vid, str(it["item"])))
			var sp := int(vend.call("sell_price", vid, str(it["item"])))
			if bp > 0 and sp >= bp:
				loop_ok = false
	_check(loop_ok, "no stocked item sells back for as much as it costs (no money loop)")
	# scrap has a use
	inv.call("add", "junk_cracked_mirror", 3, {}, UID)
	var m0 := _count("junk_cracked_mirror")
	var pg0 := _count("pigment_silver")
	var g: Dictionary = eco.call("use_scrap", "junk_cracked_mirror", "grind", UID)
	_check(bool(g["ok"]) and _count("pigment_silver") == pg0 + 2 and _count("junk_cracked_mirror") == m0 - 1, "scrap: a cracked mirror grinds into 2 silver pigment", str(g))
	inv.call("add", "junk_slime_rag", 1, {}, UID)
	inv.call("add", "junk_wobbly_tooth", 1, {}, UID)
	var r0 := _count("junk_slime_rag")
	var bn: Dictionary = eco.call("use_scrap", "junk_slime_rag", "burn", UID)
	var fd: Dictionary = eco.call("use_scrap", "junk_wobbly_tooth", "feed", UID)
	_check(bool(bn["ok"]) and float(bn["fuel_s"]) == 35.0 and bool(fd["ok"]) and int(fd["mood"]) == 2 and _count("junk_slime_rag") == r0 - 1, "scrap: burn gives fuel seconds, feed gives companion mood, and the item is used up", "%s %s" % [bn, fd])
	_check(not bool(eco.call("use_scrap", "scale", "burn", UID)["ok"]) and not bool(eco.call("use_scrap", "junk_slime_rag", "grind", UID)["ok"]), "scrap: only scrap with that use works")
