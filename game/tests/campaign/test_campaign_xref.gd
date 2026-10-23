extends SceneTree
## Campaign cross-reference test (build-1-40 task B0-data, 2026-10-20). Every id the campaign data names must resolve in
## the data the runtime reads:
##   1. humanoid_enemies.json: one HUM_* row per canon-less enemy, every alias maps to one row, each has a stand-in and a
##      loot table;
##   2. stage_scripts_main/side.json: objective targets, givers, turn-ins, sites, encounter and dialogue refs, granted
##      items, skills, loadouts and equipment pools; provisional humanoids and encounter specs;
##   3. dungeon_encounters.json and data/dungeons/canon/D*.json: room actors, bosses, reinforcements, loot tables;
##   4. creatures_campaign drop tables and one species table per ordinary species;
##   5. drops.json campaign tables: every granted id is a campaign item, legacy Drops rolls nothing from them;
##   6. stand-in bindings for every actor a player talks to, escorts or fights (OPEN_WAGON, ROLE_* per origin, HUM_*);
##   7. one class curve (the catalog path, while it exists, is a byte-identical mirror of data/campaign/class_curve.json);
##   8. Gear resolves the canon equipment, and a canon weapon and armour piece equip from the Bag in an isolated
##      adventure profile through Inventory.equip_from_bag.
## Saves are isolated under user://xref_test (roster, inventory, saves, mirror, photos, profiles).
##   python -I tests/run_suite.py --job campaign_xref
const DIR := "user://xref_test"
const CANON := "res://data/canon/"
const MAIN := "res://data/campaign/stage_scripts_main.json"
const SIDE := "res://data/campaign/stage_scripts_side.json"
const ENC := "res://data/campaign/dungeon_encounters.json"
const HUM := "res://data/campaign/humanoid_enemies.json"
const DROPS := "res://data/economy/drops.json"
const ITEMS := "res://data/campaign/catalog/items_campaign.json"
const CREATURES := "res://data/campaign/catalog/creatures_campaign.json"
const SKILLS := "res://data/campaign/catalog/general_skills.json"
const CURVE := "res://data/campaign/class_curve.json"
const CURVE_MIRROR := "res://data/campaign/catalog/class_curve.json"
const LEGACY_GEAR := "res://data/gear/items.json"
const DUNGEON_DIR := "res://data/dungeons/canon/"
const HUM_IDS: Array[String] = ["HUM_CARGO_THIEF", "HUM_HOSTILE_SCAVENGER", "HUM_SMUGGLING_WATCH", "HUM_IVEN_ENFORCER"]
const ACTOR_TYPES: Array[String] = ["talk", "escort"]
const Gear := preload("res://scripts/character/gear.gd")
const StandIn := preload("res://scripts/campaign/standin_actor.gd")

var fails := 0
var checks := 0
var canon_ids: Dictionary = {}
var creature_ids: Dictionary = {}     # canon creatures.json + special_encounter_actors.json
var items: Dictionary = {}            # items_campaign id -> record
var hum_rows: Dictionary = {}
var hum_alias: Dictionary = {}        # any id or alias -> HUM id
var tables: Dictionary = {}
var enc_rooms: Dictionary = {}
var species: Dictionary = {}          # canon id -> creatures_campaign kind (variant species)
var classes: Array[String] = []
var origins: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	checks += 1
	if not ok:
		fails += 1
		print("XREF FAIL  %s  %s" % [what, detail])


## One check for a list of problems (prints at most 12 of them).
func _none(bad: Array, what: String) -> void:
	var shown: Array = bad.slice(0, 12)
	_check(bad.is_empty(), what, "%d: %s" % [bad.size(), ", ".join(PackedStringArray(shown.map(func(x: Variant) -> String: return str(x))))])


func _load(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(path)) != OK:
		_check(false, "parses: " + path, j.get_error_message())
		return null
	return j.data


func _arr(path: String) -> Array:
	var v: Variant = _load(path)
	return v if v is Array else []


func _dict(path: String) -> Dictionary:
	var v: Variant = _load(path)
	return v if v is Dictionary else {}


## Every "id" string anywhere inside `v` (canon definitions; references use other keys).
func _collect_ids(v: Variant, out: Dictionary) -> void:
	if v is Dictionary:
		var d: Dictionary = v
		if d.get("id") is String:
			out[str(d["id"])] = true
		for k: Variant in d:
			_collect_ids(d[k], out)
	elif v is Array:
		for x: Variant in v:
			_collect_ids(x, out)


## Every Dictionary stored under `key` anywhere inside `v`.
func _find_key(v: Variant, key: String, out: Array) -> void:
	if v is Dictionary:
		var d: Dictionary = v
		for k: Variant in d:
			if str(k) == key and d[k] is Dictionary:
				out.append(d[k])
			_find_key(d[k], key, out)
	elif v is Array:
		for x: Variant in v:
			_find_key(x, key, out)


func _gear_ok(id: String) -> bool:
	if Gear.item(id).is_empty() or not items.has(id):
		return false
	for s: String in Gear.slot_ids():
		if Gear.fits(id, s):
			return true
	return false


## A talk/escort/giver/turn-in actor needs a stand-in: a binding row or alias, or for ROLE_* a family row per origin.
func _actor_bound(id: String) -> bool:
	if id.begins_with("ROLE_"):
		for o: String in origins:
			if StandIn.family_binding(o, id).is_empty():
				return false
		return not origins.is_empty()
	return not StandIn.binding(id).is_empty()


func _hum(id: String) -> String:
	return str(hum_alias.get(id, ""))


func _campaign_table(id: String) -> bool:
	return tables.has(id) and bool((tables[id] as Dictionary).get("campaign", false))


func _run() -> void:
	var t0 := Time.get_ticks_msec()
	_universe()
	_humanoids()
	_stage_scripts()
	_dungeons()
	_creatures()
	_drops()
	_bindings()
	_class_curve()
	_gear()
	await _equip()
	print("XREF canon ids %d, items %d, campaign tables %d, checks %d, time_ms %d" % [canon_ids.size(), items.size(),
		tables.values().filter(func(t: Variant) -> bool: return t is Dictionary and bool((t as Dictionary).get("campaign", false))).size(),
		checks, Time.get_ticks_msec() - t0])
	print("XREF failures: %d" % fails)
	print("XREF RESULT %s" % ("PASS" if fails == 0 else "FAIL"))
	quit(0 if fails == 0 else 1)


# --- the universe -------------------------------------------------------------------------------------------------------

func _universe() -> void:
	for f: String in DirAccess.get_files_at(CANON):
		if f.ends_with(".json") and f != "manifest.json":
			_collect_ids(_load(CANON + f), canon_ids)
	_check(canon_ids.size() > 5000, "canon ids collected from res://data/canon", str(canon_ids.size()))
	for c: Variant in _arr(CANON + "creatures.json") + _arr(CANON + "special_encounter_actors.json"):
		creature_ids[str((c as Dictionary)["id"])] = true
	for it: Variant in _dict(ITEMS).get("items", []):
		items[str((it as Dictionary)["id"])] = it
	_check(items.size() > 500, "items_campaign loads", str(items.size()))
	for c: Variant in _arr(CANON + "classes.json"):
		classes.append(str((c as Dictionary)["id"]))
	for o: Variant in _arr(CANON + "origins.json"):
		origins.append(str((o as Dictionary)["id"]))
	_check(classes.size() == 7 and origins.size() >= 7, "canon classes and origins", "%d classes, %d origins" % [classes.size(), origins.size()])
	tables = _dict(DROPS).get("tables", {})
	var enc := _dict(ENC)
	for did: Variant in (enc.get("dungeons", {}) as Dictionary):
		for rid: Variant in ((enc["dungeons"][did] as Dictionary).get("rooms", {}) as Dictionary):
			enc_rooms[str(rid)] = enc["dungeons"][did]["rooms"][rid]
	_check(enc_rooms.size() >= 16, "dungeon_encounters rooms load", str(enc_rooms.size()))
	var kinds: Dictionary = _dict(CREATURES).get("kinds", {})
	for k: Variant in kinds:
		var kd: Dictionary = kinds[k]
		if str(kd.get("variant", "")) == "species":
			species[str(kd.get("canon_id", ""))] = str(k)
	_check(species.size() == 8, "creatures_campaign has the 8 species up to level 40", str(species.keys()))


# --- 1. humanoid enemies --------------------------------------------------------------------------------------------------

func _humanoids() -> void:
	var doc := _dict(HUM)
	hum_rows = doc.get("enemies", {})
	_check(hum_rows.size() == 4, "humanoid_enemies.json has one row per canon-less enemy", str(hum_rows.keys()))
	var bad: Array = []
	for hid: String in HUM_IDS:
		if not hum_rows.has(hid):
			bad.append("missing " + hid)
	for hid: Variant in hum_rows:
		var h: Dictionary = hum_rows[hid]
		if not str(hid).begins_with("HUM_"):
			bad.append("id %s is not HUM_*" % hid)
		hum_alias[str(hid)] = str(hid)
		for a: Variant in h.get("aliases", []):
			if hum_alias.has(str(a)) and hum_alias[str(a)] != str(hid):
				bad.append("alias %s maps to two rows" % a)
			hum_alias[str(a)] = str(hid)
		var role := str(h.get("standin_role", ""))
		if str(StandIn.binding(role).get("role", "")) != role:
			bad.append("%s stand-in role %s is not a binding row" % [hid, role])
		if str(StandIn.binding(str(hid)).get("role", "")) != role:
			bad.append("%s does not resolve to its stand-in row %s" % [hid, role])
		if not _campaign_table(str(h.get("drop_table", ""))):
			bad.append("%s drop table %s missing" % [hid, h.get("drop_table", "")])
		var stats: Dictionary = h.get("stats_by_level", {})
		for lv: Variant in h.get("levels_used", []):
			var st: Dictionary = stats.get(str(int(lv)), {})
			if int(st.get("hp", 0)) != roundi((100.0 + 24.0 * (int(lv) - 1)) * float(h.get("hp_multiplier", 0.0))):
				bad.append("%s level %d hp" % [hid, int(lv)])
			if (st.get("move_damage", []) as Array).size() != 3:
				bad.append("%s level %d moves" % [hid, int(lv)])
		if (h.get("moves", []) as Array).size() != 3 or not creature_ids.has(str((h.get("scale_ref", {}) as Dictionary).get("creature", ""))):
			bad.append("%s moves or scale_ref" % hid)
	for a: Variant in (doc.get("aliases", {}) as Dictionary):
		if _hum(str(a)) != str(doc["aliases"][a]):
			bad.append("top-level alias %s" % a)
	_none(bad, "every humanoid row and alias resolves (stand-in, loot table, stats)")


# --- 2. stage scripts ----------------------------------------------------------------------------------------------------

func _stage_scripts() -> void:
	var skills := {}
	for s: Variant in _dict(SKILLS).get("skills", []):
		skills[str((s as Dictionary)["id"])] = true
	var loadouts := {}
	for l: Variant in _arr(CANON + "opening_build_loadouts.json"):
		loadouts[str((l as Dictionary)["id"])] = l
	var pools := {}
	for p: Variant in _arr(CANON + "opening_reward_pools.json"):
		pools[str((p as Dictionary)["id"])] = p
	var n_records := 0
	for path: String in [MAIN, SIDE]:
		var doc := _dict(path)
		var tag := path.get_file().get_basename()
		var prov: Dictionary = doc.get("provisional_ids", {})
		var bad: Array = []
		for pid: Variant in prov:
			var p: Dictionary = prov[pid]
			var kind := str(p.get("kind", ""))
			if kind == "humanoid" and _hum(str(pid)) == "":
				bad.append("humanoid %s has no humanoid_enemies row" % pid)
			var sp: Dictionary = p.get("spec", {}) if p.get("spec") is Dictionary else {}
			if kind == "encounter":
				var cr := str(sp.get("creature", "")) if sp.get("creature") != null else ""
				var hu := str(sp.get("humanoid", "")) if sp.get("humanoid") != null else ""
				if cr != "" and not (creature_ids.has(cr) and species.has(cr)):
					bad.append("%s creature %s is not a campaign species" % [pid, cr])
				if hu != "" and _hum(hu) == "":
					bad.append("%s humanoid %s unknown" % [pid, hu])
				if cr == "" and hu == "":
					bad.append("%s names no actor" % pid)
				var room: Variant = sp.get("room")
				if room != null and str(room) != "" and not enc_rooms.has(str(room)) and not canon_ids.has(str(room)):
					bad.append("%s room %s" % [pid, room])
				var site: Variant = sp.get("site_id")
				if site != null and not canon_ids.has(str(site)):
					bad.append("%s site %s" % [pid, site])
		for rv: Variant in doc.get("records", []):
			var r: Dictionary = rv
			n_records += 1
			var rid := str(r.get("id", ""))
			var o: Dictionary = r.get("objective", {})
			var t := str(o.get("type", ""))
			for tg: Variant in o.get("targets", []):
				var id := str(tg)
				if t == "kill":
					if not ((creature_ids.has(id) and species.has(id)) or _hum(id) != ""):
						bad.append("%s kill %s" % [rid, id])
				elif ACTOR_TYPES.has(t):
					if not _actor_bound(id):
						bad.append("%s %s %s has no stand-in" % [rid, t, id])
				elif t == "dungeon" or t == "survive":
					if not (enc_rooms.has(id) or canon_ids.has(id) or prov.has(id)):
						bad.append("%s %s %s" % [rid, t, id])
				elif not (canon_ids.has(id) or prov.has(id) or items.has(id) or not StandIn.binding(id).is_empty()):
					bad.append("%s %s target %s" % [rid, t, id])
			for k: String in ["giver", "turn_in"]:
				var v: Variant = r.get(k)
				if v != null and str(v) != "" and not _actor_bound(str(v)):
					bad.append("%s %s %s has no stand-in" % [rid, k, v])
			var site: Variant = o.get("site_id")
			if site != null and str(site) != "" and not (canon_ids.has(str(site)) or prov.has(str(site))):
				bad.append("%s site %s" % [rid, site])
			for k: String in ["encounter_ref", "dialogue_ref"]:
				var v: Variant = r.get(k)
				if v != null and str(v) != "" and not (canon_ids.has(str(v)) or prov.has(str(v))):
					bad.append("%s %s %s" % [rid, k, v])
			var g: Dictionary = r.get("grants", {})
			for it: Variant in g.get("items", []):
				if not items.has(str((it as Dictionary).get("id", ""))):
					bad.append("%s grants item %s" % [rid, (it as Dictionary).get("id", "")])
			for s: Variant in g.get("skill_xp", []):
				if not skills.has(str((s as Dictionary).get("skill", ""))):
					bad.append("%s skill %s" % [rid, (s as Dictionary).get("skill", "")])
			if g.get("loadout") is String:
				for c: String in classes:
					var lid := str(g["loadout"]).replace("{class}", c)
					var lo: Dictionary = loadouts.get(lid, {})
					if lo.is_empty():
						bad.append("%s loadout %s" % [rid, lid])
						continue
					for gid: Variant in lo.get("gear", []):
						if not _gear_ok(str(gid)):
							bad.append("%s loadout %s gear %s does not equip" % [rid, lid, gid])
					for mid: Variant in (lo.get("common_items", {}) as Dictionary):
						if not items.has(str(mid)):
							bad.append("%s loadout %s item %s" % [rid, lid, mid])
			if g.get("equipment_choice") is Dictionary:
				var pool := str((g["equipment_choice"] as Dictionary).get("pool", ""))
				var ids: Array = []
				if pool.begins_with("EQUIP_BAND:"):
					var pre := pool.trim_prefix("EQUIP_BAND:") + "_"
					for iid: Variant in items:
						if str(iid).begins_with(pre):
							ids.append(str(iid))
					if ids.size() != 18:
						bad.append("%s band %s has %d pieces" % [rid, pool, ids.size()])
				else:
					for c: String in classes:
						var pr: Dictionary = pools.get(pool.replace("{class}", c), {})
						if pr.is_empty():
							bad.append("%s pool %s" % [rid, pool.replace("{class}", c)])
						ids.append_array(pr.get("item_ids", []))
				for gid: Variant in ids:
					if not _gear_ok(str(gid)):
						bad.append("%s reward %s does not equip" % [rid, gid])
		_none(bad, tag + ": every referenced id resolves")
	_check(n_records == 177, "stage scripts hold 177 records", str(n_records))


# --- 3. dungeons ---------------------------------------------------------------------------------------------------------

func _dungeons() -> void:
	var enc := _dict(ENC)
	var bad: Array = []
	for rid: Variant in enc_rooms:
		var r: Dictionary = enc_rooms[rid]
		for e: Variant in r.get("encounters", []):
			var cid := str((e as Dictionary).get("creature", ""))
			if not creature_ids.has(cid) and _hum(cid) == "":
				bad.append("%s actor %s" % [rid, cid])
		if r.get("boss") is Dictionary:
			var b: Dictionary = r["boss"]
			if not creature_ids.has(str(b.get("creature", ""))):
				bad.append("%s boss %s" % [rid, b.get("creature", "")])
			if not _campaign_table(str(b.get("loot_table", ""))):
				bad.append("%s loot table %s" % [rid, b.get("loot_table", "")])
			var calls: Array = []
			_find_key(b, "reinforcements", calls)
			for rf: Dictionary in calls:
				if _hum(str(rf.get("creature", ""))) == "":
					bad.append("%s reinforcements %s" % [rid, rf.get("creature", "")])
	var pa: Dictionary = enc.get("provisional_actors", {})
	for k: Variant in pa:
		if _hum(str(k)) == "" or _hum(str(k)) != str((pa[k] as Dictionary).get("humanoid_id", "")):
			bad.append("provisional actor %s -> %s" % [k, (pa[k] as Dictionary).get("humanoid_id", "")])
	_none(bad, "dungeon_encounters: every actor, boss, reinforcement and loot table resolves")
	bad = []
	var n := 0
	for did: String in ["D13", "D01", "D02", "D03"]:
		var d := _dict(DUNGEON_DIR + did + ".json")
		if d.is_empty():
			bad.append("missing " + did)
			continue
		n += 1
		for lid: Variant in (d.get("loot", {}) as Dictionary):
			if not _campaign_table(str(lid)):
				bad.append("%s loot %s" % [did, lid])
		for cid: Variant in (d.get("creatures", {}) as Dictionary):
			if not creature_ids.has(str(cid)) and _hum(str(cid)) == "":
				bad.append("%s creature %s" % [did, cid])
		if not creature_ids.has(str(d.get("boss_id", ""))):
			bad.append("%s boss %s" % [did, d.get("boss_id", "")])
	_none(bad, "data/dungeons/canon D13 D01 D02 D03: loot tables, creatures and bosses resolve (%d files)" % n)


# --- 4. creatures ----------------------------------------------------------------------------------------------------------

func _creatures() -> void:
	var kinds: Dictionary = _dict(CREATURES).get("kinds", {})
	var bad: Array = []
	for k: Variant in kinds:
		var dt := str((kinds[k] as Dictionary).get("drop_table", ""))
		if dt != "" and not _campaign_table(dt):
			bad.append("%s drop_table %s" % [k, dt])
	for cid: Variant in species:
		if not _campaign_table("CAMP_SPECIES_" + str(cid)):
			bad.append("no CAMP_SPECIES_" + str(cid))
	for lid: String in ["LOOT_D13", "LOOT_D01", "LOOT_D02", "LOOT_D03", "LOOT_W01", "LOOT_W02"]:
		if not _campaign_table(lid):
			bad.append("no " + lid)
	_none(bad, "creatures_campaign drop tables, the six LOOT_* tables and a species table per species exist")
	var band_bad := _loot_bands(kinds, tables)
	_none(band_bad, "LOOT_* materials and token use the canon material band and local units; equipment the equip-level band")
	# In-memory mutation (never touch the shared file): the pre-fix tables used band_for(level) for materials, which
	# this check must catch.
	var mut: Dictionary = tables.duplicate(true)
	var g1: Dictionary = mut["LOOT_D01"]["grant"]
	g1["material_band"] = 3
	g1["component_token"] = {"id": "BOSS_TOKEN_03", "count": 1}
	g1["materials"] = {"count": 3, "choose_from": ["M_MINING_03", "MAT_03_STONE", "MAT_03_CLAY"]}
	var g3: Dictionary = mut["LOOT_D03"]["grant"]
	g3["material_band"] = 5
	g3["component_token"] = {"id": "BOSS_TOKEN_05", "count": 1}
	g3["materials"] = {"count": 3, "choose_from": ["M_FISHING_05", "MAT_05_SAND", "MAT_05_CLAY"]}
	var caught := _loot_bands(kinds, mut)
	_check(caught.any(func(x: Variant) -> bool: return str(x).begins_with("LOOT_D01"))
			and caught.any(func(x: Variant) -> bool: return str(x).contains("MAT_05_SAND is not a R02 source")),
		"the band check catches the pre-fix band (in-memory mutation)", str(caught.size()))


## Boss loot materials follow canon: the material band is the boss's canon creatures.json material_band (no canon row:
## ceil(level/10) inside the region's dominant tiers), the token has the same band, and every material unit is a
## SOURCE_ of the boss's region (carcass units of a creature boss excepted). Equipment stays at the equip-level band.
func _loot_bands(kinds: Dictionary, tbl: Dictionary) -> Array:
	var cr: Dictionary = {}
	for c: Variant in _arr(CANON + "creatures.json"):
		cr[str((c as Dictionary)["id"])] = c
	var reg: Dictionary = {}
	for r: Variant in _arr(CANON + "regional_resource_tiers.json"):
		reg[str((r as Dictionary)["region"])] = r
	var bad: Array = []
	var seen := 0
	for k: Variant in kinds:
		var kd: Dictionary = kinds[k]
		var lid := str(kd.get("drop_table", ""))
		if not lid.begins_with("LOOT_") or not tbl.has(lid):
			continue
		seen += 1
		var g: Dictionary = (tbl[lid] as Dictionary).get("grant", {})
		var cid := str(kd.get("canon_id", ""))
		var level := int(kd.get("level", 0))
		var rr: Dictionary = reg.get(str(kd.get("region", "")), {})
		var tiers: Array = rr.get("dominant_material_tiers", [])
		var want := 0
		if cr.has(cid):
			want = int((cr[cid] as Dictionary)["material_band"])
		elif not tiers.is_empty():
			want = clampi(ceili(level / 10.0), int(tiers.min()), int(tiers.max()))
		if want == 0 or int(g.get("material_band", -1)) != want:
			bad.append("%s band %s, canon %d" % [lid, g.get("material_band"), want])
		var tok := str((g.get("component_token", {}) as Dictionary).get("id", ""))
		if tok != "BOSS_TOKEN_%02d" % want:
			bad.append("%s token %s" % [lid, tok])
		var srcs: Array = rr.get("source_ids", [])
		for u: Variant in ((g.get("materials", {}) as Dictionary).get("choose_from", []) as Array):
			var su := str(u)
			var carcass := cr.has(cid) and (su == "M_HUNTING_%02d" % want or su == "MAT_%02d_PROTEIN" % want)
			if not srcs.has("SOURCE_" + su) and not carcass:
				bad.append("%s unit %s is not a %s source" % [lid, su, kd.get("region")])
			if not su.contains("%02d" % want):
				bad.append("%s unit %s is not band %d" % [lid, su, want])
		var eb := mini(5, 1 + floori(level / 10.0))
		for e: Variant in ((g.get("equipment", {}) as Dictionary).get("pool", []) as Array):
			if int((items.get(str(e), {}) as Dictionary).get("material_band", 0)) != eb:
				bad.append("%s equipment %s not equip band %d" % [lid, e, eb])
	if seen != 6:
		bad.append("%d creatures_campaign kinds carry a LOOT_* table, expected 6" % seen)
	return bad


# --- 5. drops -----------------------------------------------------------------------------------------------------------

func _drops() -> void:
	var bad: Array = []
	var unsafe: Array = []
	var n := 0
	for tid: Variant in tables:
		var t: Dictionary = tables[tid]
		if not bool(t.get("campaign", false)):
			continue
		n += 1
		var rolls: Array = t.get("rolls", [])
		var no_rolls := rolls.size() == 2 and int(rolls[0]) == 0 and int(rolls[1]) == 0
		if not no_rolls or not (t.get("pools", [1]) as Array).is_empty() or float(t.get("currency_chance", 1.0)) != 0.0 \
				or not (t.get("guaranteed", {"x": 1}) as Dictionary).is_empty():
			unsafe.append(str(tid))
		var g: Dictionary = t.get("grant", {})
		if g.is_empty():
			bad.append("%s has no grant" % tid)
		var ids: Array = []
		var mats: Variant = g.get("materials")
		if mats is Array:
			for m: Variant in mats:
				ids.append(str((m as Dictionary).get("id", "")))
		elif mats is Dictionary:
			ids.append_array((mats as Dictionary).get("choose_from", []))
		if g.get("component_token") is Dictionary:
			ids.append(str((g["component_token"] as Dictionary).get("id", "")))
		for iid: Variant in ids:
			if not items.has(str(iid)):
				bad.append("%s item %s" % [tid, iid])
		if g.get("equipment") is Dictionary:
			var pool: Array = (g["equipment"] as Dictionary).get("pool", [])
			if pool.is_empty():
				bad.append("%s empty equipment pool" % tid)
			for gid: Variant in pool:
				if not _gear_ok(str(gid)):
					bad.append("%s equipment %s does not equip" % [tid, gid])
		if str(tid).begins_with("LOOT_") and (t.get("canon", {}) as Dictionary).get("id") != tid:
			bad.append("%s canon row" % tid)
	_check(n == 18, "drops.json holds 18 campaign tables", str(n))
	_none(bad, "every id a campaign drop table grants is a campaign item (equipment equips)")
	_none(unsafe, "campaign tables are legacy-safe (rolls [0,0], no pools, no currency, no guaranteed roll)")
	var drops := root.get_node_or_null("Drops")
	_check(drops != null, "the Drops autoload exists")
	if drops:
		var res: Dictionary = drops.call("roll_table", "LOOT_D13", -1, 0.0, {"persist": false, "pity": false})
		_check((res.get("items", [1]) as Array).is_empty() and int(res.get("shards", 1)) == 0 and not res.has("error"),
			"legacy Drops.roll_table on a campaign table gives nothing", str(res))
		var legacy: Dictionary = drops.call("roll_table", "rift_hound", -1, 0.0, {"persist": false, "pity": false, "level": 5})
		_check(not legacy.has("error") and int(legacy.get("rolls", 0)) > 0, "a legacy table still rolls", str(legacy))


# --- 6. bindings ----------------------------------------------------------------------------------------------------------

func _bindings() -> void:
	_check(str(StandIn.binding("OPEN_WAGON").get("role", "")) == "PROP_WAGON", "OPEN_WAGON is an alias of PROP_WAGON",
		str(StandIn.binding("OPEN_WAGON").get("role", "")))
	var bad: Array = []
	for hid: String in HUM_IDS:
		if StandIn.binding(hid).is_empty():
			bad.append(hid)
	for role: String in ["ROLE_PARENT_A", "ROLE_PARENT_B", "ROLE_BROTHER", "ROLE_SISTER"]:
		if not _actor_bound(role):
			bad.append(role)
	_none(bad, "HUM_* ids and the four family roles (every origin) resolve to stand-ins")


# --- 7. class curve --------------------------------------------------------------------------------------------------------

func _class_curve() -> void:
	var cur := _dict(CURVE)
	var lv: Array = cur.get("levels", [])
	_check(lv.size() == 100 and int((lv[39] as Dictionary).get("cumulative_xp", 0)) == 116480, "the class curve runs 1-100 with level 40 = 116480 XP")
	_check(str(cur.get("authority", "")).contains("Authoritative file: res://data/campaign/class_curve.json"), "data/campaign/class_curve.json says it is authoritative")
	if FileAccess.file_exists(CURVE_MIRROR):
		_check(FileAccess.get_sha256(CURVE_MIRROR) == FileAccess.get_sha256(CURVE), "the catalog class curve is a byte-identical mirror (no drift)")
	var ads := root.get_node_or_null("AdventureSkills")
	if ads:
		var cc: PackedInt64Array = ads.get("class_curve")
		_check(cc.size() == 101 and cc[40] == 116480, "AdventureSkills reads the authoritative class curve", str(cc.size()))


# --- 8. gear ---------------------------------------------------------------------------------------------------------------

func _gear() -> void:
	var accepted := {}
	for s: Dictionary in Gear.slots():
		for a: Variant in s.get("accepts", []):
			accepted[str(a)] = true
	var want := 0
	var eq := 0
	var bad: Array = []
	for id: Variant in items:
		var it: Dictionary = items[id]
		if accepted.has(str(it.get("slot", ""))):
			want += 1
		if str(id).begins_with("EQ_"):
			eq += 1
			if not _gear_ok(str(id)):
				bad.append(str(id))
	_check(eq == 90 and Gear.canon_items().size() == want and want == 95, "Gear resolves the 90 EQ_* and 5 TRINKET_* pieces", "%d EQ, %d canon pieces, %d with a slot" % [eq, Gear.canon_items().size(), want])
	_none(bad, "every EQ_* record resolves through Gear.item and fits a slot")
	var legacy: Array = _dict(LEGACY_GEAR).get("items", [])
	var leaked: Array = Gear.items().keys().filter(func(k: Variant) -> bool: return str(k).begins_with("EQ_") or str(k).begins_with("TRINKET_"))
	_check(Gear.items().size() == legacy.size() and leaked.is_empty(), "Gear.items() is still exactly the legacy list", "%d vs %d, leaked %s" % [Gear.items().size(), legacy.size(), leaked])
	_check(Gear.item("TOOL_01_AXE").is_empty(), "tools are not paper-doll gear")
	var spec := Gear.weapon_spec("EQ_01_LONGSWORD", "right", 1.8)
	_check(bool(spec.get("standin", false)) and ResourceLoader.exists(str(spec.get("file", ""))), "a canon weapon gets the stand-in of its kind in the hand", str(spec.get("file", "")))


func _equip() -> void:
	var roster := root.get_node("CharacterRoster")
	var inv := root.get_node("Inventory")
	var saves := root.get_node("SaveManager")
	var mirror := root.get_node("SaveMirror")
	var camp := root.get_node_or_null("Campaign")
	_check(camp != null, "the Campaign autoload exists")
	if camp == null:
		return
	OS.execute("rm", ["-rf", ProjectSettings.globalize_path(DIR)])
	for sub: String in ["characters", "saves", "mirror", "photos", "profiles"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR.path_join(sub)))
	roster.set("path", DIR + "/characters/roster.json")
	roster.set("saves_dir_override", DIR + "/saves/")
	roster.call("load_roster")
	(inv.get("bags") as Dictionary).clear()
	inv.set("path", DIR + "/characters/inventory.json")
	saves.set("save_dir", DIR + "/saves/")
	saves.set("autosave_enabled", false)
	mirror.set("folder_override", DIR + "/mirror/")
	root.get_node("GamePhotos").set("folder_override", DIR + "/photos/")
	camp.set("profiles_dir", DIR + "/profiles/")
	await process_frame
	var made: Dictionary = camp.call("create_profile", {"name": "Xref Tester", "body": "warrior_orange"}, {"profile": "xref_tester"})
	_check(bool(made.get("ok", false)) and bool(camp.call("is_active")), "an isolated adventure profile is entered", str(made))
	if not bool(made.get("ok", false)):
		return
	var uid := str(made["uid"])
	_check(str(roster.get("path")).begins_with(DIR), "the roster points inside the test folder", str(roster.get("path")))
	_check((inv.call("bag", uid) as Array).is_empty(), "the adventure character starts with an empty Bag")
	for pair: Array in [["EQ_01_LONGSWORD", "main_hand"], ["EQ_01_HEADGUARD", "head"], ["EQ_01_SHIELD", "off_hand"]]:
		var id := str(pair[0])
		var slot := str(pair[1])
		_check(int(inv.call("add", id, 1, {}, uid)) == 1, "a canon piece goes into the Bag: " + id)
		var bag: Array = inv.call("bag", uid)
		var idx := -1
		for i: int in bag.size():
			if str((bag[i] as Dictionary)["id"]) == id:
				idx = i
		_check(str(inv.call("wear_reason", id, uid)) == "", "nothing stops wearing " + id, str(inv.call("wear_reason", id, uid)))
		var ok := bool(inv.call("equip_from_bag", idx, slot, uid))
		var worn := str((roster.call("gear_of", uid) as Dictionary).get(slot, ""))
		var left := (inv.call("bag", uid) as Array).filter(func(e: Variant) -> bool: return str((e as Dictionary)["id"]) == id).size()
		_check(ok and worn == id and left == 0, "Inventory.equip_from_bag equips canon %s in %s" % [id, slot], "ok %s worn %s left %d" % [ok, worn, left])
	_check(bool(inv.call("unequip_to_bag", "main_hand", uid)) and (inv.call("bag", uid) as Array).size() == 1, "unequip puts the canon weapon back in the Bag")
	camp.call("leave_profile")
	await process_frame
	_check(not bool(camp.call("is_active")), "the profile is left")
