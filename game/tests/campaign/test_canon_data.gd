extends SceneTree
## Canon data import test (build-1-40, D1-canon-import, 2026-10-19). Pure data: no scene, no saves, nothing written.
## Checks res://data/canon/ (the verbatim canon copies: every file parses and matches its manifest sha256) and the
## catalogs tools/canon_to_game.py writes in res://data/campaign/catalog/: everything parses; no duplicate ids; every
## recipe input and output and every vendor item exists in items; gear slots exist; XP curves strictly rise and equal
## canon; the counts match canon (recomputed here from the canon copies, not read from the catalogs' own counts).
##   python -I tests/run_suite.py --job canon_data
const CANON := "res://data/canon/"
const CAT := "res://data/campaign/catalog/"
## build-1-40 C0b: the one class curve (the catalog mirror was retired to _to_delete).
const CLASS_CURVE := "res://data/campaign/class_curve.json"
const REVISION := "2026-10-18-consolidated-v1"
const LEVEL_CAP := 40
const BAND_CAP := 5
const REGIONS: Array[String] = ["R01", "R02", "R03"]
const BAG_CATEGORIES: Array[String] = ["gear", "weapons", "materials", "keepsakes"]
const KIND_KEYS: Array[String] = ["name", "models", "size", "temper", "level_band", "hp", "hit_radius", "notice_m",
	"lose_m", "roar_s", "speed_walk", "speed_chase", "reach_m", "cone_deg", "windup_s", "recover_s", "damage",
	"respawn_s", "weight", "moves", "standin"]
var fails := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("CANONDATA %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _load(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(path))


## Ids in `rows` (Array of Dictionary) that appear more than once.
func _dupes(rows: Array, key: String = "id") -> Array:
	var seen := {}
	var out: Array = []
	for r: Dictionary in rows:
		var id := str(r.get(key, ""))
		if seen.has(id):
			out.append(id)
		seen[id] = true
	return out


func _band_ok(v: Variant) -> bool:
	return v != null and (v is float or v is int) and int(v) >= 1 and int(v) <= BAND_CAP


## True when the cumulative XP rows strictly rise and every to_next is the next step.
func _rising(levels: Array) -> String:
	for i in range(1, levels.size()):
		var a: Dictionary = levels[i - 1]
		var b: Dictionary = levels[i]
		if int(b["level"]) != int(a["level"]) + 1:
			return "level gap at %d" % int(b["level"])
		if int(b["cumulative_xp"]) <= int(a["cumulative_xp"]):
			return "not rising at %d" % int(b["level"])
		if int(b["cumulative_xp"]) - int(a["cumulative_xp"]) != int(a["to_next"]):
			return "to_next mismatch at %d" % int(a["level"])
	return ""


func _run() -> void:
	# --- 1. canon copies: manifest, parse, sha256 -----------------------------------------------------------------
	var man: Variant = _load(CANON + "manifest.json")
	_check(man is Dictionary, "canon manifest parses")
	if not (man is Dictionary):
		_finish()
		return
	_check(str(man.get("revision", "")) == REVISION, "canon revision", str(man.get("revision", "")))
	var canon := {}
	var bad_parse: Array = []
	var bad_hash: Array = []
	for f: Dictionary in man.get("files", []):
		var p := CANON + str(f["file"])
		var d: Variant = _load(p)
		if d == null:
			bad_parse.append(f["file"])
			continue
		canon[str(f["file"]).get_basename()] = d
		if FileAccess.get_sha256(p) != str(f["sha256"]):
			bad_hash.append(f["file"])
	_check((man.get("files", []) as Array).size() >= 100, "canon files listed", str((man.get("files", []) as Array).size()))
	_check(bad_parse.is_empty(), "every canon copy parses", str(bad_parse))
	_check(bad_hash.is_empty(), "every canon copy matches its manifest sha256", str(bad_hash))
	for need: String in ["items", "recipes", "skills", "classes", "class_abilities", "xp_curves", "creatures",
			"creature_attacks", "vendors", "vendor_stock", "opening_build_loadouts"]:
		_check(canon.has(need), "canon copy present: " + need)
	# --- 2. catalogs parse ----------------------------------------------------------------------------------------
	var cat := {}
	for n: String in ["items_campaign", "recipes_campaign", "class_abilities", "general_skills", "class_curve",
			"creatures_campaign", "vendors_campaign"]:
		var d: Variant = _load(CLASS_CURVE if n == "class_curve" else CAT + n + ".json")
		_check(d is Dictionary, "catalog parses: " + n)
		if d is Dictionary:
			cat[n] = d
			_check(str((d as Dictionary).get("revision", "")) == REVISION, "catalog revision: " + n)
	if cat.size() < 7 or canon.size() < 11:
		_finish()
		return
	# --- 3. items -------------------------------------------------------------------------------------------------
	var items: Array = cat["items_campaign"]["items"]
	var ids := {}
	for it: Dictionary in items:
		ids[str(it["id"])] = it
	_check(_dupes(items).is_empty(), "items: no duplicate ids", str(_dupes(items)))
	var canon_items := {}
	for it: Dictionary in canon["items"]:
		canon_items[str(it["id"])] = it
	var missing_band: Array = []
	for id: String in canon_items:
		if _band_ok(canon_items[id].get("material_band")) and not ids.has(id):
			missing_band.append(id)
	_check(missing_band.is_empty(), "items: every canon band 1-%d item is in the catalog" % BAND_CAP, str(missing_band.slice(0, 5)))
	var not_canon: Array = []
	var drift: Array = []
	var bad_shape: Array = []
	var slot_values := {}
	for s: Dictionary in (_load("res://data/gear/slots.json") as Dictionary).get("slots", []):
		for a: String in s.get("accepts", []):
			slot_values[a] = true
	var bad_slot: Array = []
	for id: String in ids:
		var it: Dictionary = ids[id]
		if not canon_items.has(id):
			not_canon.append(id)
			continue
		var c: Dictionary = canon_items[id]
		if str(it.get("name")) != str(c["name"]) or int(it.get("stack", 0)) != int(c["stack"]) \
				or int(it.get("value_copper", -1)) != int(c["value_copper"]):
			drift.append(id)
		if not BAG_CATEGORIES.has(str(it.get("category", ""))) or not it.has("picture") or not it.has("shape") \
				or (it.get("colour", []) as Array).size() != 3 or int(it.get("stack", 0)) < 1:
			bad_shape.append(id)
		if it.has("slot") and (not slot_values.has(str(it["slot"])) or not bool(it.get("loot_only", false))):
			bad_slot.append(id)
		var b: Variant = c.get("material_band")
		if b != null and int(b) > BAND_CAP:
			not_canon.append(id + "(band)")
	_check(not_canon.is_empty(), "items: every catalog item is a canon item of band <= %d or a referenced one" % BAND_CAP, str(not_canon.slice(0, 5)))
	_check(drift.is_empty(), "items: name, stack and value_copper equal canon", str(drift.slice(0, 5)))
	_check(bad_shape.is_empty(), "items: Inventory record keys (category, stack, picture, shape, colour)", str(bad_shape.slice(0, 5)))
	_check(bad_slot.is_empty(), "items: gear slots exist in data/gear/slots.json and gear is loot_only", str(bad_slot.slice(0, 5)))
	var weapons := 0
	for it: Dictionary in items:
		if str(it.get("canon_category", "")) == "weapon" and it.has("slot"):
			weapons += 1
	_check(weapons == 60, "items: 60 weapons (12 forms x 5 bands) have a slot", str(weapons))
	# starter kits and reward pools
	var kits: Dictionary = cat["items_campaign"]["opening"]["starter_kits"]
	_check(kits.size() == (canon["opening_build_loadouts"] as Array).size() and kits.size() == 7, "items: 7 starter kits", str(kits.size()))
	var kit_missing: Array = []
	for cl: String in kits:
		for e: Dictionary in (kits[cl]["gear"] as Array) + (kits[cl]["common"] as Array):
			if not ids.has(str(e["id"])):
				kit_missing.append(e["id"])
		for e: Dictionary in kits[cl]["gear"]:
			if str((e["state"] as Dictionary).get("rarity", "")) != "D":
				kit_missing.append(str(e["id"]) + "(rarity)")
	_check(kit_missing.is_empty(), "items: starter-kit items exist, gear rarity D per instance", str(kit_missing))
	var open_missing: Array = []
	for id: String in (canon["opening_content_subset"][0]["item_ids"] as Array) + ["ITEM_HOME_KEEPSAKE", "M_HUNTING_01"]:
		if not ids.has(id):
			open_missing.append(id)
	_check(open_missing.is_empty(), "items: opening subset, home keepsake and Ruvashi hide exist", str(open_missing))
	# --- 4. recipes -----------------------------------------------------------------------------------------------
	var recipes: Array = cat["recipes_campaign"]["recipes"]
	_check(_dupes(recipes).is_empty(), "recipes: no duplicate ids", str(_dupes(recipes)))
	var want_r := 0
	for r: Dictionary in canon["recipes"]:
		if int(r["material_tier"]) <= BAND_CAP:
			want_r += 1
	_check(recipes.size() == want_r and want_r > 0, "recipes: count equals canon tier 1-%d" % BAND_CAP, "%d / %d" % [recipes.size(), want_r])
	var r_missing: Array = []
	var stations := {}
	for s: Dictionary in cat["recipes_campaign"]["stations"]:
		stations[str(s["id"])] = true
	for r: Dictionary in recipes:
		for i: String in (r["inputs"] as Dictionary).keys() + (r["outputs"] as Dictionary).keys():
			if not ids.has(i):
				r_missing.append("%s:%s" % [r["id"], i])
		if not stations.has(str(r["station"])) or str(r.get("skill", "")) == "" or int(r.get("skill_level", 0)) < 1:
			r_missing.append(str(r["id"]) + "(station/skill)")
	_check(r_missing.is_empty(), "recipes: every input and output exists in items; station and skill set", str(r_missing.slice(0, 5)))
	# --- 5. vendors -----------------------------------------------------------------------------------------------
	var vend: Dictionary = cat["vendors_campaign"]["vendors"]
	var want_v := {}
	for v: Dictionary in canon["vendors"]:
		if REGIONS.has(str(v["region"])):
			want_v[str(v["id"])] = true
	var want_rows := 0
	for r: Dictionary in canon["vendor_stock"]:
		if want_v.has(str(r["vendor"])):
			want_rows += 1
	var rows: Array = []
	var v_missing: Array = []
	for vid: String in vend:
		if not want_v.has(vid):
			v_missing.append(vid + "(not R01-R03)")
		for r: Dictionary in vend[vid]["stock"]:
			rows.append(r)
			if not ids.has(str(r["item"])):
				v_missing.append(r["item"])
			if r.has("required_item") and not ids.has(str(r["required_item"])):
				v_missing.append(r["required_item"])
			var p: Variant = r.get("price_copper")
			if not (p is float or p is int) or float(p) != floorf(float(p)) or float(p) < 0.0 or int(p) != int(r.get("price", -1)):
				v_missing.append(str(r["id"]) + "(price)")
	_check(vend.size() == want_v.size() and vend.size() == 10, "vendors: count equals canon R01-R03 vendors", "%d / %d" % [vend.size(), want_v.size()])
	_check(rows.size() == want_rows, "vendors: stock rows equal canon", "%d / %d" % [rows.size(), want_rows])
	_check(_dupes(rows).is_empty(), "vendors: no duplicate stock row ids", str(_dupes(rows)))
	_check(v_missing.is_empty(), "vendors: every stock item exists in items, prices are whole copper", str(v_missing.slice(0, 5)))
	# --- 6. class abilities ---------------------------------------------------------------------------------------
	var ab: Array = cat["class_abilities"]["abilities"]
	var want_a := 0
	for a: Dictionary in canon["class_abilities"]:
		if int(a["level"]) <= LEVEL_CAP:
			want_a += 1
	_check(_dupes(ab).is_empty(), "abilities: no duplicate ids", str(_dupes(ab)))
	_check(ab.size() == want_a and want_a > 0, "abilities: count equals canon up to level %d" % LEVEL_CAP, "%d / %d" % [ab.size(), want_a])
	_check((cat["class_abilities"]["classes"] as Dictionary).size() == (canon["classes"] as Array).size() and (canon["classes"] as Array).size() == 7, "abilities: all 7 classes")
	var a_bad: Array = []
	for a: Dictionary in ab:
		if int(a["level"]) > LEVEL_CAP or not ["campaign", "pending"].has(str(a.get("runner", ""))) \
				or not a.has("cost") or not a.has("cooldown_s") or str((a.get("targeting", {}) as Dictionary).get("mode", "")) == "":
			a_bad.append(a["id"])
	_check(a_bad.is_empty(), "abilities: level <= 40, cost, cooldown, targeting mode, runner set", str(a_bad.slice(0, 5)))
	# --- 7. curves ------------------------------------------------------------------------------------------------
	var canon_curve := {"class": [], "general": []}
	for r: Dictionary in canon["xp_curves"]:
		(canon_curve[str(r["track"])] as Array).append(r)
	var gs: Dictionary = cat["general_skills"]
	_check((gs["skills"] as Array).size() == (canon["skills"] as Array).size() and (gs["skills"] as Array).size() == 17, "skills: 17 general skills")
	_check(_dupes(gs["skills"]).is_empty(), "skills: no duplicate ids")
	var gl: Array = gs["curve"]["levels"]
	var why := _rising(gl)
	_check(gl.size() == 100 and why == "", "skills: general curve 1-100 strictly rises", why)
	_check(gl.size() == (canon_curve["general"] as Array).size() and int(gl[39]["cumulative_xp"]) == int(_row(canon_curve["general"], 40)["cumulative_xp"]), "skills: general curve equals canon")
	var cl: Array = cat["class_curve"]["levels"]
	why = _rising(cl)
	_check(cl.size() == 100 and why == "", "class curve: 1-100 strictly rises", why)
	var same := cl.size() == (canon_curve["class"] as Array).size()
	for r: Dictionary in cl:
		if same and int(r["cumulative_xp"]) != int(_row(canon_curve["class"], int(r["level"]))["cumulative_xp"]):
			same = false
	_check(same, "class curve: equals canon at every level")
	_check(int(cl[LEVEL_CAP - 1]["cumulative_xp"]) == 116480, "class curve: level 40 = 116480 XP", str(cl[LEVEL_CAP - 1]["cumulative_xp"]))
	# --- 8. creatures ---------------------------------------------------------------------------------------------
	var kinds: Dictionary = cat["creatures_campaign"]["kinds"]
	var want_c := {}
	for c: Dictionary in canon["creatures"]:
		if int(c["level"]) <= LEVEL_CAP and REGIONS.has(str(c["region"])):
			want_c[str(c["id"])] = c
	var species := {}
	var k_bad: Array = []
	for k: String in kinds:
		var kd: Dictionary = kinds[k]
		for key: String in KIND_KEYS:
			if not kd.has(key):
				k_bad.append("%s.%s" % [k, key])
		if float(kd.get("hp", 0)) <= 0.0 or float(kd.get("damage", 0)) <= 0.0 or int(kd.get("weight", 1)) != 0:
			k_bad.append(k + "(hp/damage/weight)")
		var models: Array = kd.get("models", [])
		if models.is_empty() or not ResourceLoader.exists(str(models[0])):
			k_bad.append(k + "(model)")
		if str(kd.get("variant", "")) == "species":
			if species.has(str(kd["canon_id"])):
				k_bad.append(k + "(duplicate species)")
			species[str(kd["canon_id"])] = true
			var c: Dictionary = want_c.get(str(kd["canon_id"]), {})
			var lv := int(c.get("level", 0))
			if c.is_empty() or int(kd["hp"]) != roundi((100 + 24 * (lv - 1)) * float(c["health_multiplier"])) \
					or (kd["moves"] as Array).size() != 3:
				k_bad.append(k + "(canon hp/moves)")
	_check(species.size() == want_c.size() and species.size() == 8, "creatures: species count equals canon (level <= 40, R01-R03)", "%d / %d" % [species.size(), want_c.size()])
	_check(k_bad.is_empty(), "creatures: AmbientMonster keys, canon hp, 3 moves, stand-in model exists, weight 0", str(k_bad.slice(0, 6)))
	_finish()


func _row(rows: Array, level: int) -> Dictionary:
	for r: Dictionary in rows:
		if int(r["level"]) == level:
			return r
	return {}


func _finish() -> void:
	print("CANONDATA RESULT %s" % ("PASS" if fails == 0 else "FAIL"))
	quit(0 if fails == 0 else 1)
