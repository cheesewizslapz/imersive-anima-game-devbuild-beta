extends SceneTree
## Stage scripts data test (build 1-40, task D2, 2026-10-19). Pure data: no scene, no saves, no user:// writes.
## Loads res://data/campaign/stage_scripts_main.json (required) and stage_scripts_side.json (if present) and checks:
## schema fields and objective types; unique ids across both files; per quest order 1..n, one completes_stage record
## per stage and it is the stage's last record, one giver; requires flags granted earlier (same quest) or by another
## quest; provisional ids declared and used only by provisional records; rewards sum to the canon budgets (from
## res://data/canon/main_quests.json when imported, else the file's canon_budgets block); side formula rewards;
## MQ07 floor flag and MQ08 level gate; and, when res://data/canon/ exists, every npc, creature, item, dungeon and
## site reference. The full canon check is tools/check_stage_scripts.py. Prints the provisional share.
##   python -I tests/run_suite.py --job stage_scripts
const MAIN := "res://data/campaign/stage_scripts_main.json"
const SIDE := "res://data/campaign/stage_scripts_side.json"
const CANON := "res://data/canon/"
const TYPES: Array[String] = ["talk", "goto", "kill", "collect", "gather", "craft", "deliver", "interact",
	"escort", "survive", "dungeon", "rest", "choose"]
const KEYS: Array[String] = ["id", "quest", "stage", "order", "completes_stage", "title", "text", "objective",
	"giver", "turn_in", "requires", "grants", "dialogue_ref", "encounter_ref", "level_band", "urgency",
	"provisional", "source"]
const FORMULA_XP := "formula:side_class_xp"
const FORMULA_CU := "formula:side_copper"

var fails := 0
var warns := 0
var prov_ids: Dictionary = {}
var record_ids: Dictionary = {}
var granted_by: Dictionary = {}  # flag -> {quest: true}


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
		print("STAGES FAIL  %s  %s" % [what, detail])


func _warn(what: String) -> void:
	warns += 1
	print("STAGES WARN  %s" % what)


func _load(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var txt := FileAccess.get_file_as_string(path)
	var j := JSON.new()
	if j.parse(txt) != OK:
		_check(false, "parse " + path, j.get_error_message())
		return null
	return j.data


func _ids(name: String) -> Dictionary:
	var out: Dictionary = {}
	var d: Variant = _load(CANON + name + ".json")
	if d == null:
		return out
	var rows: Array = []
	if d is Array:
		rows = d
	elif d is Dictionary:
		var dd: Dictionary = d
		var found := false
		for key: String in ["records", "sites", "rows"]:
			if dd.get(key) is Array:
				rows = dd[key]
				found = true
				break
		if not found:
			for k: Variant in dd.keys():
				if dd[k] is Dictionary:
					out[str(k)] = true
			return out
	for r: Variant in rows:
		if r is Dictionary and (r as Dictionary).has("id"):
			out[str((r as Dictionary)["id"])] = true
	return out


func _is_whole(v: Variant) -> bool:
	return (typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT) and float(v) == floorf(float(v))


func _side_xp(lv: int) -> int:
	return roundi((180.0 + 35.0 * lv + 4.0 * lv * lv) * 0.18)


func _run() -> void:
	var docs: Array = []
	var main_doc: Variant = _load(MAIN)
	_check(main_doc is Dictionary, "main stage script file loads as an object", MAIN)
	if main_doc is Dictionary:
		docs.append(["main", main_doc])
	var side_doc: Variant = _load(SIDE)
	if side_doc is Array:
		side_doc = {"records": side_doc}
	if side_doc is Dictionary:
		docs.append(["side", side_doc])
	else:
		print("STAGES NOTE  side file not present; main only")
	var canon_ok := DirAccess.dir_exists_absolute(CANON) and FileAccess.file_exists(CANON + "main_quests.json")
	print("STAGES NOTE  canon %s" % ("found at " + CANON if canon_ok else "not imported; references checked against declared ids only, budgets against canon_budgets"))

	# pass 1: ids, provisional ids, granted flags
	var all: Array = []
	for pair: Array in docs:
		var doc: Dictionary = pair[1]
		var pids: Dictionary = doc.get("provisional_ids", {})
		for pid: String in pids:
			prov_ids[pid] = pids[pid]
		for r: Variant in doc.get("records", []):
			_check(r is Dictionary, "record is an object")
			if not r is Dictionary:
				continue
			var rec: Dictionary = r
			all.append([pair[0], rec])
			var rid := str(rec.get("id", "?"))
			_check(not record_ids.has(rid), "unique record id", rid)
			record_ids[rid] = true
			var g: Dictionary = rec.get("grants", {})
			for fl: Variant in g.get("flags", []):
				if not granted_by.has(str(fl)):
					granted_by[str(fl)] = {}
				var gb: Dictionary = granted_by[str(fl)]
				gb[str(rec.get("quest", ""))] = true
	_check(all.size() > 0, "records present")

	# canon id sets (empty when canon is not imported)
	var npcs := _ids("npcs")
	npcs.merge(_ids("opening_family_roles"))
	var creatures := _ids("creatures")
	creatures.merge(_ids("special_encounter_actors"))
	var items := _ids("items")
	var dungeons := _ids("dungeons")
	dungeons.merge(_ids("dungeon_rooms"))
	var sites := _ids("sites_1_45")
	if sites.is_empty():
		sites = _ids("terrain_fit")
	var main_q: Dictionary = {}
	if canon_ok:
		for q: Variant in _load(CANON + "main_quests.json"):
			main_q[str((q as Dictionary)["id"])] = q

	# pass 2: per record
	var by_quest: Dictionary = {}
	for pair: Array in all:
		var rec: Dictionary = pair[1]
		var rid := str(rec.get("id", "?"))
		var missing: Array = []
		for k: String in KEYS:
			if not rec.has(k):
				missing.append(k)
		_check(missing.is_empty(), "record has every schema field", "%s missing %s" % [rid, missing])
		if not missing.is_empty():
			continue
		var prov := bool(rec["provisional"])
		var q := str(rec["quest"])
		if not by_quest.has(q):
			by_quest[q] = []
		(by_quest[q] as Array).append(rec)
		var o: Dictionary = rec["objective"]
		var t := str(o.get("type", ""))
		_check(t in TYPES, "objective type is in the schema", "%s %s" % [rid, t])
		_check(_is_whole(o.get("count")) and int(o.get("count", 0)) >= 1, "objective count >= 1", rid)
		_check(float(o.get("radius_m", 0.0)) > 0.0, "objective radius > 0", rid)
		if prov:
			_check(str(rec.get("provisional_notes", "")).strip_edges() != "", "provisional record explains why", rid)
		var band: Array = rec["level_band"]
		_check(band.size() == 2 and int(band[0]) <= int(band[1]), "level_band is [lo, hi]", rid)
		# references: canon when imported, else must be a declared provisional id or look like a canon id
		var refs: Array = []
		var site: Variant = o.get("site_id")
		if site != null:
			refs.append(["site", str(site), sites])
		refs.append(["giver", str(rec["giver"]), npcs])
		if rec["turn_in"] != null:
			refs.append(["turn_in", str(rec["turn_in"]), npcs])
		for tg: Variant in o.get("targets", []):
			match t:
				"talk":
					refs.append(["talk target", str(tg), npcs])
				"kill":
					refs.append(["kill target", str(tg), creatures])
				"dungeon":
					refs.append(["dungeon target", str(tg), dungeons])
				_:
					refs.append(["target", str(tg), {}])
		if rec["encounter_ref"] != null:
			refs.append(["encounter", str(rec["encounter_ref"]), {}])
		for it: Variant in (rec["grants"] as Dictionary).get("items", []):
			refs.append(["item", str((it as Dictionary).get("id", "")), items])
		for ref: Array in refs:
			var val: String = ref[1]
			var pool: Dictionary = ref[2]
			if prov_ids.has(val):
				_check(prov, "provisional id used only by a provisional record", "%s %s" % [rid, val])
			elif val.begins_with("ENC_") or val.begins_with("HUM_"):
				# our naming for invented encounters and humanoids (canon has none): these must be declared
				_check(false, "invented id is declared in provisional_ids", "%s %s" % [rid, val])
			elif canon_ok and not pool.is_empty():
				_check(pool.has(val), "%s exists in canon" % ref[0], "%s %s" % [rid, val])
		# requires
		for req: Variant in rec["requires"]:
			var s := str(req)
			if s.begins_with("class_level>="):
				_check(s.trim_prefix("class_level>=").is_valid_int(), "level token is class_level>=N", rid)
				continue
			if s.ends_with("_done"):
				_check(record_ids.has(s.trim_suffix("_done")), "step flag names a real record", "%s %s" % [rid, s])
			if not granted_by.has(s):
				_warn("%s requires %s, which no loaded record grants" % [rid, s])

	# pass 3: per quest
	var prov_n := 0
	for q: String in by_quest:
		var rs: Array = by_quest[q]
		var stage_last: Dictionary = {}
		var stage_done: Dictionary = {}
		var givers: Dictionary = {}
		var seen: Dictionary = {}
		var xp := 0
		var cu := 0
		var fx := 0
		var fc := 0
		var ints := true
		for i: int in rs.size():
			var rec: Dictionary = rs[i]
			if bool(rec["provisional"]):
				prov_n += 1
			_check(int(rec["order"]) == i + 1, "order is 1..n in file order", "%s order %s" % [rec["id"], rec["order"]])
			givers[str(rec["giver"])] = true
			var st := str(rec["stage"])
			stage_last[st] = rec["id"]
			if bool(rec["completes_stage"]):
				_check(not stage_done.has(st), "one completes_stage record per stage", st)
				stage_done[st] = rec["id"]
			for req: Variant in rec["requires"]:
				var s := str(req)
				if granted_by.has(s) and (granted_by[s] as Dictionary).size() == 1 and (granted_by[s] as Dictionary).has(q):
					_check(seen.has(s), "required flag is granted by an earlier record of the quest", "%s %s" % [rec["id"], s])
			var g: Dictionary = rec["grants"]
			for fl: Variant in g.get("flags", []):
				seen[str(fl)] = true
			var gx: Variant = g.get("class_xp", 0)
			var gc: Variant = g.get("copper", 0)
			if str(gx) == FORMULA_XP:
				fx += 1
			elif _is_whole(gx):
				xp += int(gx)
			else:
				ints = false
			if str(gc) == FORMULA_CU:
				fc += 1
			elif _is_whole(gc):
				cu += int(gc)
			else:
				ints = false
		_check(ints, "rewards are integers or formula tokens", q)
		for st: String in stage_last:
			_check(stage_done.get(st, "") == stage_last[st], "stage completes on its last record", "%s %s" % [q, st])
		_check(givers.size() == 1, "one giver per quest", "%s %s" % [q, givers.keys()])
		# budgets
		if q.begins_with("MQ"):
			var want_xp := -1
			var want_cu := -1
			var budget: Dictionary = {}
			for pair: Array in docs:
				var b: Dictionary = (pair[1] as Dictionary).get("canon_budgets", {})
				if b.has(q):
					budget = b[q]
			if main_q.has(q):
				want_xp = int((main_q[q] as Dictionary)["class_xp"])
				want_cu = int((main_q[q] as Dictionary)["reward_currency_copper"])
				if not budget.is_empty():
					_check(int(budget.get("class_xp", -1)) == want_xp and int(budget.get("copper", -1)) == want_cu, "canon_budgets block matches canon", q)
			elif not budget.is_empty():
				want_xp = int(budget.get("class_xp", -1))
				want_cu = int(budget.get("copper", -1))
			_check(want_xp >= 0, "budget known for main quest", q)
			_check(xp == want_xp and cu == want_cu, "rewards sum to the canon budget", "%s got %d XP %d copper, want %d / %d" % [q, xp, cu, want_xp, want_cu])
		elif q.begins_with("QRIDE"):
			_check(xp == 0 and cu == 0, "riding qualification grants no class XP or copper", q)
		elif fx > 0 or fc > 0:
			_check(fx == 1 and fc == 1 and xp == 0 and cu == 0, "side formula rewards appear once each", q)
		else:
			var band: Array = (rs[0] as Dictionary)["level_band"]
			var hit := false
			for lv: int in range(int(band[0]), int(band[1]) + 1):
				if xp == _side_xp(lv) and cu == (15 + 2 * lv) * 100:
					hit = true
			_check(hit, "side rewards match the canon formula at a level in the band", "%s %d XP %d copper" % [q, xp, cu])

	# specific canon rules
	if by_quest.has("MQ07"):
		var floor_ok := false
		for rec: Dictionary in by_quest["MQ07"]:
			if "completion_level_floor_40" in (rec["grants"] as Dictionary).get("flags", []):
				floor_ok = true
		_check(floor_ok, "MQ07 carries the level-40 floor grant flag")
	if by_quest.has("MQ08"):
		_check("class_level>=40" in ((by_quest["MQ08"] as Array)[0] as Dictionary)["requires"], "MQ08 opens at class level 40")
	if main_doc is Dictionary:
		var main_quests: Dictionary = {}
		for r: Variant in (main_doc as Dictionary).get("records", []):
			main_quests[str((r as Dictionary).get("quest", ""))] = true
		for q: String in ["MQ01", "MQ02", "MQ03", "MQ04", "MQ05", "MQ06", "MQ07", "MQ08", "QRIDE01"]:
			_check(main_quests.has(q), "main file covers " + q)

	var n := all.size()
	print("STAGES records %d, quests %d, provisional %d (%.1f %%), warnings %d" % [n, by_quest.size(), prov_n, 100.0 * prov_n / maxf(n, 1.0), warns])
	print("STAGES failures: %d" % fails)
	print("STAGES RESULT %s" % ("PASS" if fails == 0 else "FAIL"))
	quit(0 if fails == 0 else 1)
