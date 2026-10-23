extends Node
## ProfessionActions (build-1-40 B9, 2026-10-20, PROVISIONAL). The adventure's general-skill field actions and the
## profession tool belt, driven by canon data. Not an autoload: service() makes one node "/root/ProfessionActions" the
## first time anything asks (window pages, the hub module, tests) and it stays for the session.
##
## Data (read at runtime, nothing hand-copied except the four agility routes below):
##   res://data/canon/terrain_fit.json             every canon resource node (kind "resource") with its surveyed ground
##   res://data/canon/material_acquisition.json    which item each node yields, its count, tier and skill level
##   res://data/canon/gathering_equipment_contract  the 12 profession tool families and the skills each one serves
##   res://data/campaign/catalog/general_skills.json and items_campaign.json (through Inventory.item)
## Every change goes through Campaign.submit with a receipt, so nothing is paid twice and a checkpoint load rolls it back:
##   equip_tool(family, item)      command "profession_tool" (canon UI_CMD_equip slot profession_tool:<family>); state
##                                 section "professions".tools; the tool stays in the bag (equipping only selects it)
##   gather(node_id, now_ms, alt)  one finite yield: items + general XP in ONE grant (receipt FIELD:<node>:<ms>) and the
##                                 node's renewal clock in cooldown_ready_utc_ms "field:<node>", one revision
##   commission(source_id, now_ms) Relic Recovery custodian commission (no node in canon): one item + SK14 XP
##   complete_route(route, lap)    Agility: full XP the first time a route is completed, 25% for a practice lap
## Skills by action: field nodes SK01 Fishing, SK03 Mining, SK08 Woodcutting, SK10 Foraging, SK13 Hunting; commission
## SK14; agility routes SK16; the 11 recipe skills (SK02, SK04-07, SK09, SK11, SK12, SK14, SK15, SK17) at the crafting
## stations (scripts/campaign/crafting_station.gd). The homestead's starter trees and seams (SK08/SK03) stay in
## scripts/homestead/starter_resources.gd, which now pays its XP through Campaign too.
## Field XP = 15 + 30 * (material band - 1) per yield (canon skill_activity_specs field_xp); 10 s per yield and 300 s
## renewal (canon resource_node_contracts); the node's tool family must be equipped (band >= 1, equip level met).
## World: mount(parent) adds stand-in field nodes at their canon positions, the four agility routes, the custodian
## table and the public and family crafting stations. Every stand-in carries a "STAND-IN: <name>" label.

const CraftingStation := preload("res://scripts/campaign/crafting_station.gd")
const SELF_PATH := "res://scripts/campaign/profession_actions.gd"
const TERRAIN_FIT := "res://data/canon/terrain_fit.json"
const ACQUISITION := "res://data/canon/material_acquisition.json"
const TOOL_CONTRACT := "res://data/canon/gathering_equipment_contract.json"
const SKILLS := "res://data/campaign/catalog/general_skills.json"
const SECTION := "professions"
const COMMAND := &"profession_tool"
const FIXED_METHOD := "Fixed output school or harvest node"
const FIELD_SECONDS := 10.0
const COMMISSION_SECONDS := 45.0
const WORK_DRIFT_M := 0.3
const WORK_REACH_M := 3.2
const REPEAT_PRACTICE_PCT := 25
## Canon agility_routes.json (AGILITY01-04, skill levels 1-31) is not in res://data/canon yet: the rows inside level 40
## are copied here. AGILITY02 shares AGILITY01's anchor and route in canon; it is turned 180 degrees here (PROVISIONAL)
## so the two courses do not overlap.
const AGILITY_ROUTES: Array[Dictionary] = [
	{"id": "AGILITY01", "name": "Bankside Footing", "skill_level": 1, "anchor": "P01", "turn": 0.0},
	{"id": "AGILITY02", "name": "Reed Balance", "skill_level": 11, "anchor": "P01", "turn": 180.0},
	{"id": "AGILITY03", "name": "Quarry Traverse", "skill_level": 21, "anchor": "D01", "turn": 0.0},
	{"id": "AGILITY04", "name": "Mist Scramble", "skill_level": 31, "anchor": "D02", "turn": 0.0}]
const AGILITY_LOCAL: Array[Vector3] = [Vector3(-12, 0, 0), Vector3(0, 1.5, 8), Vector3(12, 2, 14), Vector3(22, 0, 22)]
## PROVISIONAL: the public custodian table stands beside the Old Crown Ford public bench (canon OPEN_PUBLIC_BENCH).
const CUSTODIAN_OFFSET := Vector3(3.0, 0.0, -6.0)

static var _svc: Node = null

var skill_names: Dictionary = {}     ## SK id -> name
var skill_rows: Dictionary = {}      ## SK id -> general_skills row
var family_skills: Dictionary = {}   ## tool family -> Array of SK ids (canon family_skill_routes)
var skill_families: Dictionary = {}  ## SK id -> Array of tool families
var families: Array[String] = []
var places: Dictionary = {}          ## terrain_fit id -> Vector3 (survey_xyz)
var nodes: Dictionary = {}           ## canon node id -> {"id", "pos", "skill", "level", "band", "family", "outputs", "alts", "xp", "renewal_s"}
var node_ids: Array[String] = []
var commissions: Dictionary = {}     ## material_acquisition id -> {"id", "item", "count", "skill", "level", "band", "xp", "renewal_s"}
var routes: Dictionary = {}          ## route id -> {"id", "name", "skill_level", "band", "xp", "points" (Array[Vector3])}
var load_errors: Array[String] = []
var work: Dictionary = {}            ## the one running field action {"kind", "id", "alt", "seconds", "progress", "start"}
var last_result: Dictionary = {}
var message: String = ""


## The one ProfessionActions node (made on first use; added to /root deferred when the root is busy).
static func service() -> Node:
	if _svc != null and is_instance_valid(_svc):
		return _svc
	var tree := Engine.get_main_loop() as SceneTree
	var existing: Node = tree.root.get_node_or_null(^"ProfessionActions") if tree else null
	if existing:
		_svc = existing
		return _svc
	var s: Script = load(SELF_PATH)
	var n: Node = s.new()
	n.name = "ProfessionActions"
	_svc = n
	n.call("load_data")
	if tree:
		tree.root.add_child.call_deferred(n)
	return n


func _ready() -> void:
	_register()
	var camp := _camp()
	if camp and camp.has_signal("profile_entered") and not camp.is_connected("profile_entered", _on_profile):
		camp.connect("profile_entered", _on_profile)


func _on_profile(_p: String) -> void:
	_register()
	work = {}


## Reads every data file (safe to call again).
func load_data() -> void:
	load_errors.clear()
	skill_names.clear()
	skill_rows.clear()
	var gs := _json(SKILLS)
	for s: Variant in gs.get("skills", []):
		var sd: Dictionary = s
		skill_names[str(sd.get("id", ""))] = str(sd.get("name", ""))
		skill_rows[str(sd.get("id", ""))] = sd
	family_skills.clear()
	skill_families.clear()
	families.clear()
	var tc := _json(TOOL_CONTRACT)
	var routes_d: Dictionary = tc.get("family_skill_routes", {})
	for fam: String in routes_d.keys():
		families.append(fam)
		var sk: Array[String] = []
		for r: Variant in routes_d[fam]:
			var sid := str((r as Dictionary).get("skill", ""))
			sk.append(sid)
			if not skill_families.has(sid):
				skill_families[sid] = []
			(skill_families[sid] as Array).append(fam)
		family_skills[fam] = sk
	families.sort()
	if families.is_empty():
		load_errors.append("no tool families in " + TOOL_CONTRACT)
	places.clear()
	var tf := _json(TERRAIN_FIT)
	for r: Variant in tf.get("records", []):
		var rd: Dictionary = r
		var xyz: Variant = rd.get("survey_xyz")
		if xyz is Array and (xyz as Array).size() == 3:
			var a: Array = xyz
			places[str(rd.get("id", ""))] = Vector3(float(a[0]), float(a[1]), float(a[2]))
	if places.is_empty():
		load_errors.append("no positions in " + TERRAIN_FIT)
	_build_nodes()
	_build_routes()


func _build_nodes() -> void:
	nodes.clear()
	node_ids.clear()
	commissions.clear()
	var inv := _inv()
	var rows: Variant = JSON.parse_string(FileAccess.get_file_as_string(ACQUISITION)) if FileAccess.file_exists(ACQUISITION) else null
	if not (rows is Array):
		load_errors.append("cannot read " + ACQUISITION)
		return
	var secs := RegEx.create_from_string("(\\d+)-second")
	for r: Variant in rows:
		var rd: Dictionary = r
		var item := str(rd.get("item", ""))
		if inv == null or (inv.call("item", item) as Dictionary).is_empty():
			continue   # outside the campaign catalog (material bands above 5)
		var skill := str(rd.get("skill", ""))
		var lv := maxi(int(rd.get("skill_level", 1)), 1)
		var band := maxi(int(rd.get("tier", 1)), 1)
		var count := maxi(int(rd.get("count", 1)), 1)
		var method := str(rd.get("method", ""))
		var ids: Array = rd.get("node_ids", [])
		if ids.is_empty():
			commissions[str(rd.get("id", ""))] = {"id": str(rd.get("id", "")), "item": item, "count": count, "skill": skill,
				"level": lv, "band": band, "xp": field_xp(band), "renewal_s": int(rd.get("respawn_seconds", 60)), "method": method}
			continue
		for nid: Variant in ids:
			var id := str(nid)
			if not places.has(id):
				continue
			if not nodes.has(id):
				nodes[id] = {"id": id, "pos": places[id], "skill": skill, "level": lv, "band": band, "outputs": [], "alts": [],
					"renewal_s": int(rd.get("respawn_seconds", 300))}
				node_ids.append(id)
			var n: Dictionary = nodes[id]
			if method == FIXED_METHOD:
				(n["outputs"] as Array).append({"id": item, "count": count})
				n["skill"] = skill
				n["level"] = maxi(int(n["level"]), lv) if (n["outputs"] as Array).size() > 1 else lv
				n["band"] = maxi(int(n["band"]), band) if (n["outputs"] as Array).size() > 1 else band
			else:
				var m := secs.search(method)
				(n["alts"] as Array).append({"id": item, "count": count, "level": lv, "band": band,
					"seconds": float(m.get_string(1)) if m else FIELD_SECONDS})
	for id: String in node_ids:
		var n: Dictionary = nodes[id]
		if (n["outputs"] as Array).is_empty() and not (n["alts"] as Array).is_empty():
			var a: Dictionary = (n["alts"] as Array).pop_front()
			(n["outputs"] as Array).append({"id": str(a["id"]), "count": int(a["count"])})
			n["level"] = int(a["level"])
			n["band"] = int(a["band"])
		var fams: Array = skill_families.get(str(n["skill"]), [])
		n["family"] = str(fams[0]) if not fams.is_empty() else ""
		n["xp"] = field_xp(int(n["band"]))
	node_ids.sort()


func _build_routes() -> void:
	routes.clear()
	for r: Dictionary in AGILITY_ROUTES:
		var anchor := str(r["anchor"])
		if not places.has(anchor):
			load_errors.append("agility anchor %s missing" % anchor)
			continue
		var base: Vector3 = places[anchor]
		var pts: Array[Vector3] = []
		for p: Vector3 in AGILITY_LOCAL:
			pts.append(base + p.rotated(Vector3.UP, deg_to_rad(float(r["turn"]))))
		var lv := int(r["skill_level"])
		var band := int(float(lv - 1) / 10.0) + 1
		routes[str(r["id"])] = {"id": str(r["id"]), "name": str(r["name"]), "skill_level": lv, "band": band, "xp": field_xp(band), "points": pts}


## Canon field XP: 15 + 30 * (material band - 1).
static func field_xp(band: int) -> int:
	return 15 + 30 * (maxi(band, 1) - 1)


# --- Campaign registration ----------------------------------------------------------------------------------------

func _register() -> void:
	var camp := _camp()
	if camp == null:
		return
	camp.call("register_state_section", SECTION, {"tools": {}, "routes": {}})
	camp.call("register_command", COMMAND, _cmd_tool)


## Command "profession_tool" {"family", "instance"} (instance "" empties the slot). Runs on the staged state only.
func _cmd_tool(staged: Dictionary, c: Dictionary) -> Dictionary:
	var fam := str(c.get("family", ""))
	var inst := str(c.get("instance", ""))
	if not families.has(fam):
		return {"ok": false, "reason": "unknown_family"}
	if inst != "":
		if family_of(inst) != fam:
			return {"ok": false, "reason": "wrong_family"}
		if not owned_tools(fam).has(inst):
			return {"ok": false, "reason": "not_owned"}
		var need := int((_item(inst)).get("equip_level", 1))
		var best := 0
		var gs: Dictionary = staged.get("general_skills", {}) if staged.get("general_skills") is Dictionary else {}
		var camp := _camp()
		for sid: String in family_skills.get(fam, []):
			best = maxi(best, int(camp.call("general_level_for_xp", int(gs.get(sid, 0)))) if camp else 1)
		if best < need:
			return {"ok": false, "reason": "equip_level"}
	if not (staged.get(SECTION) is Dictionary):
		staged[SECTION] = {"tools": {}, "routes": {}}
	var sec: Dictionary = staged[SECTION]
	if not (sec.get("tools") is Dictionary):
		sec["tools"] = {}
	var tools: Dictionary = sec["tools"]
	var before := str(tools.get(fam, ""))
	tools[fam] = inst
	return {"ok": true, "slot": "profession_tool:" + fam, "instance": inst, "displaced": before}


# --- tools ---------------------------------------------------------------------------------------------------------

## "TOOL_01_FISHING_ROD" -> "FISHING_ROD" ("" for anything that is not a tool id).
static func family_of(item_id: String) -> String:
	if not item_id.begins_with("TOOL_"):
		return ""
	var parts := item_id.split("_", false, 2)
	return parts[2] if parts.size() == 3 else ""


## The tool ids of `family` in the campaign character's bag (each id once, lowest band first).
func owned_tools(family: String) -> Array[String]:
	var out: Array[String] = []
	var inv := _inv()
	if inv == null:
		return out
	for e: Variant in inv.call("bag"):
		var id := str((e as Dictionary).get("id", ""))
		if family_of(id) == family and not out.has(id):
			out.append(id)
	out.sort_custom(func(a: String, b: String) -> bool: return int(_item(a).get("material_band", 1)) < int(_item(b).get("material_band", 1)))
	return out


## The tool equipped in a family slot. A slot the player set (even to empty) is kept; a slot never set takes the
## lowest-band owned tool (PROVISIONAL, the same rule as the homestead belt). A tool that left the bag is gone.
func equipped_tool(family: String) -> String:
	var owned := owned_tools(family)
	var tools: Dictionary = (_section().get("tools", {}) as Dictionary) if _section().get("tools") is Dictionary else {}
	if tools.has(family):
		var v := str(tools[family])
		return v if owned.has(v) else ""
	return owned[0] if not owned.is_empty() else ""


## The equipped-tool transaction. {"ok", "slot", "instance", "displaced"} or {"ok": false, "reason"}.
func equip_tool(family: String, item_id: String) -> Dictionary:
	var camp := _camp()
	if camp == null or not bool(camp.call("is_active")):
		return {"ok": false, "reason": "no_campaign"}
	_register()
	var rid := "prof-tool-%s-%d-%d" % [family, int(camp.call("revision")), Time.get_ticks_usec()]
	var r: Dictionary = camp.call("submit_now", rid, {"type": str(COMMAND), "family": family, "instance": item_id, "save": false})
	if bool(r.get("ok", false)):
		var t := _tree()
		if t:
			for n: Node in t.get_nodes_in_group(&"use_priority"):
				if n.has_method("set_equipped_tool"):
					n.call("set_equipped_tool", family, item_id)   # keep the homestead belt (AXE/PICK) in step
	return r


## The tool a skill's work uses now: {"ok", "family", "item", "band"} or {"ok": false, "reason", "family"}.
func tool_for_skill(skill: String) -> Dictionary:
	var fams: Array = skill_families.get(skill, [])
	if fams.is_empty():
		return {"ok": true, "family": "", "item": "", "band": 1}
	for f: Variant in fams:
		var id := equipped_tool(str(f))
		if id != "":
			return {"ok": true, "family": str(f), "item": id, "band": int(_item(id).get("material_band", 1))}
	return {"ok": false, "reason": "no_tool", "family": str(fams[0])}


# --- field nodes ---------------------------------------------------------------------------------------------------

func field_node(node_id: String) -> Dictionary:
	return nodes.get(node_id, {})


## Canon field nodes of one skill (ids), nearest to `near` first when given.
func nodes_of(skill: String, near: Vector3 = Vector3.INF) -> Array[String]:
	var out: Array[String] = []
	for id: String in node_ids:
		if str((nodes[id] as Dictionary)["skill"]) == skill:
			out.append(id)
	if near != Vector3.INF:
		out.sort_custom(func(a: String, b: String) -> bool:
			return ((nodes[a] as Dictionary)["pos"] as Vector3).distance_to(near) < ((nodes[b] as Dictionary)["pos"] as Vector3).distance_to(near))
	return out


static func now_ms() -> int:
	return int(Time.get_unix_time_from_system() * 1000.0)


## Whole ms until the node renews (0 = ready).
func renew_left_ms(key: String, at_ms: int) -> int:
	var camp := _camp()
	if camp == null:
		return 0
	var cd: Dictionary = (camp.get("state") as Dictionary).get("cooldown_ready_utc_ms", {})
	return maxi(int(cd.get(key, 0)) - at_ms, 0) if cd.has(key) else 0


## Can the character work this node now? {"ok", "reason", "text"}.
func can_gather(node_id: String, at_ms: int = -1, alt_item: String = "") -> Dictionary:
	var camp := _camp()
	if camp == null or not bool(camp.call("is_active")):
		return {"ok": false, "reason": "no_campaign", "text": "Field work belongs to an adventure."}
	var n := field_node(node_id)
	if n.is_empty():
		return {"ok": false, "reason": "unknown_node", "text": "Nothing to gather here."}
	var t := at_ms if at_ms >= 0 else now_ms()
	if renew_left_ms("field:" + node_id, t) > 0:
		return {"ok": false, "reason": "depleted", "text": "Already harvested; it renews in %d s." % ceili(renew_left_ms("field:" + node_id, t) / 1000.0)}
	var skill := str(n["skill"])
	var need := int(n["level"])
	if alt_item != "":
		var a := _alt(n, alt_item)
		if a.is_empty():
			return {"ok": false, "reason": "unknown_output", "text": "That is not found here."}
		need = int(a["level"])
	var have := int(camp.call("general_skill_level", skill))
	if have < need:
		return {"ok": false, "reason": "skill_level", "text": "Requires %s %d (you have %d)." % [skill_name(skill), need, have]}
	var tool := tool_for_skill(skill)
	if not bool(tool.get("ok", false)):
		return {"ok": false, "reason": "no_tool", "text": "Equip a %s on the Professions window (K)." % str(tool.get("family", "")).to_lower().replace("_", " ")}
	return {"ok": true, "reason": "", "text": "", "tool": str(tool.get("item", ""))}


func _alt(n: Dictionary, item: String) -> Dictionary:
	for a: Variant in n.get("alts", []):
		if str((a as Dictionary)["id"]) == item:
			return a
	return {}


## One finite yield from a canon node: items and general XP in one grant, the renewal clock in the same batch.
## {"ok", "receipt", "items", "skill", "xp", "revision"} or {"ok": false, "reason", "text"}.
func gather(node_id: String, at_ms: int = -1, alt_item: String = "") -> Dictionary:
	var t := at_ms if at_ms >= 0 else now_ms()
	var chk := can_gather(node_id, t, alt_item)
	if not bool(chk.get("ok", false)):
		return chk
	var camp := _camp()
	var n := field_node(node_id)
	var outs: Array = []
	var band := int(n["band"])
	if alt_item != "":
		var a := _alt(n, alt_item)
		outs.append({"id": alt_item, "count": int(a["count"])})
		band = int(a["band"])
	else:
		for o: Variant in n["outputs"]:
			outs.append((o as Dictionary).duplicate())
	var skill := str(n["skill"])
	var xp := field_xp(band)
	var receipt := "FIELD:%s:%d" % [node_id, t]
	var before := int((camp.call("general_skill", skill) as Dictionary).get("xp", 0))
	var r: Dictionary = camp.call("submit_now", "field-%s-%d" % [node_id, t], {"type": "batch", "save": false, "commands": [
		{"type": "grant", "receipt": receipt, "items": outs, "general_xp": [{"skill": skill, "xp": xp}]},
		{"type": "set", "section": "cooldown_ready_utc_ms", "key": "field:" + node_id, "value": t + int(n["renewal_s"]) * 1000}]})
	if not bool(r.get("ok", false)):
		return {"ok": false, "reason": str(r.get("reason", "refused")), "text": "The harvest was refused."}
	var res: Array = r.get("results", [])
	var got: Array = ((res[0] as Dictionary).get("items", []) as Array) if not res.is_empty() and res[0] is Dictionary else []
	var gained := int((camp.call("general_skill", skill) as Dictionary).get("xp", 0)) - before
	var qr := _qr()
	if qr:
		for g: Variant in got:
			qr.call("notify", "gather", {"item": str((g as Dictionary)["id"]), "count": int((g as Dictionary)["count"]), "event_id": receipt + ":" + str((g as Dictionary)["id"])})
	last_result = {"ok": true, "receipt": receipt, "items": got, "skill": skill, "xp": gained, "revision": int(r.get("revision", 0)),
		"pending": ((res[0] as Dictionary).get("pending", []) as Array) if not res.is_empty() and res[0] is Dictionary else []}
	return last_result


# --- Relic Recovery commission (SK14) -------------------------------------------------------------------------------

## The commission available at the custodian table for the character's level (highest band unlocked), or {}.
func commission_for_level() -> Dictionary:
	var camp := _camp()
	var lv := int(camp.call("general_skill_level", "SK14")) if camp and bool(camp.call("is_active")) else 1
	var best: Dictionary = {}
	for k: String in commissions.keys():
		var c: Dictionary = commissions[k]
		if str(c["skill"]) == "SK14" and int(c["level"]) <= lv and (best.is_empty() or int(c["band"]) > int(best["band"])):
			best = c
	return best


func commission(source_id: String, at_ms: int = -1) -> Dictionary:
	var camp := _camp()
	if camp == null or not bool(camp.call("is_active")):
		return {"ok": false, "reason": "no_campaign", "text": "Commissions belong to an adventure."}
	var c: Dictionary = commissions.get(source_id, {})
	if c.is_empty():
		return {"ok": false, "reason": "unknown_commission", "text": "No such commission."}
	var t := at_ms if at_ms >= 0 else now_ms()
	if renew_left_ms("commission:" + source_id, t) > 0:
		return {"ok": false, "reason": "depleted", "text": "The custodian has no new piece yet."}
	var skill := str(c["skill"])
	if int(camp.call("general_skill_level", skill)) < int(c["level"]):
		return {"ok": false, "reason": "skill_level", "text": "Requires %s %d." % [skill_name(skill), int(c["level"])]}
	var receipt := "COMMISSION:%s:%d" % [source_id, t]
	var before := int((camp.call("general_skill", skill) as Dictionary).get("xp", 0))
	var r: Dictionary = camp.call("submit_now", "commission-%s-%d" % [source_id, t], {"type": "batch", "save": false, "commands": [
		{"type": "grant", "receipt": receipt, "items": [{"id": str(c["item"]), "count": int(c["count"])}], "general_xp": [{"skill": skill, "xp": int(c["xp"])}]},
		{"type": "set", "section": "cooldown_ready_utc_ms", "key": "commission:" + source_id, "value": t + int(c["renewal_s"]) * 1000}]})
	if not bool(r.get("ok", false)):
		return {"ok": false, "reason": str(r.get("reason", "refused")), "text": "The commission was refused."}
	var res: Array = r.get("results", [])
	last_result = {"ok": true, "receipt": receipt, "items": ((res[0] as Dictionary).get("items", []) as Array) if not res.is_empty() else [],
		"skill": skill, "xp": int((camp.call("general_skill", skill) as Dictionary).get("xp", 0)) - before, "revision": int(r.get("revision", 0))}
	return last_result


# --- Agility routes (SK16) ------------------------------------------------------------------------------------------

## A completed route: full XP once per route (receipt AGILITY:<route>), a practice lap pays 25% (receipt per lap).
func complete_route(route_id: String, lap_id: String) -> Dictionary:
	var camp := _camp()
	if camp == null or not bool(camp.call("is_active")):
		return {"ok": false, "reason": "no_campaign"}
	var rt: Dictionary = routes.get(route_id, {})
	if rt.is_empty():
		return {"ok": false, "reason": "unknown_route"}
	if int(camp.call("general_skill_level", "SK16")) < int(rt["skill_level"]):
		return {"ok": false, "reason": "skill_level", "text": "Requires Agility %d." % int(rt["skill_level"])}
	_register()
	var done: Dictionary = (_section().get("routes", {}) as Dictionary) if _section().get("routes") is Dictionary else {}
	var first := not done.has(route_id)
	var xp := int(rt["xp"]) if first else maxi(floori(float(int(rt["xp"]) * REPEAT_PRACTICE_PCT) / 100.0), 1)
	var receipt := "AGILITY:%s" % route_id if first else "AGILITY:%s:%s" % [route_id, lap_id]
	if bool(camp.call("has_receipt", receipt)):
		return {"ok": true, "first": false, "receipt": receipt, "xp": 0, "laps": int(done.get(route_id, 0)), "duplicate": true}
	var laps := int(done.get(route_id, 0)) + 1
	var newdone := done.duplicate(true)
	newdone[route_id] = laps
	var before := int((camp.call("general_skill", "SK16") as Dictionary).get("xp", 0))
	var r: Dictionary = camp.call("submit_now", "agility-%s-%s" % [route_id, lap_id], {"type": "batch", "save": false, "commands": [
		{"type": "general_xp", "skill": "SK16", "xp": xp, "receipt": receipt},
		{"type": "set", "section": SECTION, "key": "routes", "value": newdone}]})
	if not bool(r.get("ok", false)):
		return {"ok": false, "reason": str(r.get("reason", "refused"))}
	return {"ok": true, "first": first, "receipt": receipt, "xp": int((camp.call("general_skill", "SK16") as Dictionary).get("xp", 0)) - before,
		"laps": laps, "revision": int(r.get("revision", 0)), "duplicate": bool(r.get("duplicate", false))}


# --- what each skill does (for the Professions window) ---------------------------------------------------------------

func skill_name(skill: String) -> String:
	return str(skill_names.get(skill, skill))


## One line saying where a skill is trained.
func skill_action(skill: String) -> String:
	var parts: PackedStringArray = []
	var nn := nodes_of(skill).size()
	if nn > 0:
		parts.append("%d canon field nodes" % nn)
	if skill == "SK16":
		parts.append("%d agility routes" % routes.size())
	if skill == "SK14" and not commissions.is_empty():
		parts.append("custodian commissions")
	var st: Array[String] = CraftingStation.stations_for_skill(skill)
	if not st.is_empty():
		parts.append("stations: " + ", ".join(PackedStringArray(st)))
	return " · ".join(parts) if not parts.is_empty() else "no action in levels 1-40 yet"


# --- world -----------------------------------------------------------------------------------------------------------

## Adds the stand-in professions world under `parent` (a node at the world origin, as the hub world is; positions are
## set as local = world coordinates): field nodes at canon positions, agility routes, the custodian
## table, the Old Crown Ford public workshop (all 10 station kinds) and the homestead family hearth and bench.
static func mount(parent: Node) -> Node3D:
	var svc := service()
	var root := Node3D.new()
	root.name = "Professions"
	parent.add_child(root)
	var fn_holder := Node3D.new()
	fn_holder.name = "FieldNodes"
	root.add_child(fn_holder)
	var d: Dictionary = svc.get("nodes")
	for id: String in svc.get("node_ids"):
		var f := FieldNode.new()
		f.svc = svc
		f.node_id = id
		f.name = id
		fn_holder.add_child(f)
		f.position = (d[id] as Dictionary)["pos"]
	var rts: Dictionary = svc.get("routes")
	for rid: String in rts.keys():
		var a := AgilityCourse.new()
		a.svc = svc
		a.route_id = rid
		a.name = rid
		root.add_child(a)
	var places_d: Dictionary = svc.get("places")
	var bench: Vector3 = places_d.get("OPEN_PUBLIC_BENCH", Vector3(-1057.0, -26.559, 1189.0))
	var ct := CustodianTable.new()
	ct.svc = svc
	ct.name = "CustodianTable"
	root.add_child(ct)
	ct.position = bench + CUSTODIAN_OFFSET
	CraftingStation.mount_public(root, bench)
	var home: Vector3 = places_d.get("OPEN_HOME_GATE", Vector3(-1496.0, -14.351, 912.0))
	CraftingStation.mount_family(root, home)
	return root


## Starts the one running field action (a press of Use on a node, table or nothing).
func start_work(kind: String, id: String, seconds: float, at: Vector3, alt: String = "") -> void:
	if not work.is_empty() and str(work.get("id", "")) == id:
		work = {}
		message = "Stopped."
		return
	work = {"kind": kind, "id": id, "alt": alt, "seconds": seconds, "progress": 0.0, "start": at}
	message = ""


func _process(delta: float) -> void:
	if work.is_empty():
		return
	var pl := _player()
	if pl == null or pl.global_position.distance_to(work["start"] as Vector3) > WORK_DRIFT_M:
		work = {}
		message = "Moving stopped the work."
		return
	work["progress"] = float(work["progress"]) + delta
	if float(work["progress"]) < float(work["seconds"]):
		return
	var w := work
	work = {}
	var r: Dictionary = {}
	if str(w["kind"]) == "field":
		r = gather(str(w["id"]), -1, str(w["alt"]))
	elif str(w["kind"]) == "commission":
		r = commission(str(w["id"]))
	if bool(r.get("ok", false)):
		var names: PackedStringArray = []
		for g: Variant in r.get("items", []):
			names.append("%d %s" % [int((g as Dictionary)["count"]), str(_item(str((g as Dictionary)["id"])).get("name", ""))])
		message = "Collected %s · +%d %s XP" % [", ".join(names), int(r.get("xp", 0)), skill_name(str(r.get("skill", "")))]
	else:
		message = str(r.get("text", r.get("reason", "")))
	_toast(message)


func work_hint() -> String:
	if work.is_empty():
		return ""
	return "Working %d / %d s" % [int(float(work["progress"])), int(float(work["seconds"]))]


func _toast(text: String) -> void:
	var n := get_node_or_null(^"/root/Notify") if is_inside_tree() else null
	if n and n.has_method("post") and text != "":
		n.call("post", "toast", text)
	elif text != "":
		print("PROFESSIONS ", text)


# --- helpers ---------------------------------------------------------------------------------------------------------

func _section() -> Dictionary:
	var camp := _camp()
	return camp.call("section", SECTION) if camp else {}


func _tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree


func _camp() -> Node:
	var t := _tree()
	return t.root.get_node_or_null(^"Campaign") if t else null


func _inv() -> Node:
	var t := _tree()
	return t.root.get_node_or_null(^"Inventory") if t else null


func _qr() -> Node:
	var t := _tree()
	return t.root.get_node_or_null(^"QuestRunner") if t else null


func _player() -> Node3D:
	var t := _tree()
	return t.get_first_node_in_group(&"player") as Node3D if t else null


func _item(id: String) -> Dictionary:
	var inv := _inv()
	return inv.call("item", id) if inv else {}


static func _json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return v if v is Dictionary else {}


static func _standin_label(host: Node3D, text: String, height: float) -> void:
	var l := Label3D.new()
	l.text = "STAND-IN: " + text
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size = 28
	l.pixel_size = 0.004
	l.position = Vector3(0, height, 0)
	l.visibility_range_end = 45.0
	l.no_depth_test = false
	host.add_child(l)


static func _standin_mesh(host: Node3D, mesh: PrimitiveMesh, colour: Color, y: float) -> void:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = colour
	m.material_override = mat
	m.position = Vector3(0, y, 0)
	m.visibility_range_end = 120.0
	host.add_child(m)


## A canon field node stand-in (group "usable": Use starts one finite 10 s yield; Use again stops it).
class FieldNode extends Node3D:
	const WORK_S := 10.0
	const REACH_M := 3.2
	var svc: Node
	var node_id: String = ""

	func _ready() -> void:
		add_to_group(&"usable")
		var n: Dictionary = (svc.get("nodes") as Dictionary).get(node_id, {})
		var skill := str(n.get("skill", ""))
		var outs: Array = n.get("outputs", [])
		var item := str((outs[0] as Dictionary)["id"]) if not outs.is_empty() else ""
		var nm := str((svc.call("_item", item) as Dictionary).get("name", item))
		var mesh: PrimitiveMesh = null
		var col := Color(0.5, 0.5, 0.5)
		match skill:
			"SK01":
				var c := CylinderMesh.new(); c.top_radius = 0.9; c.bottom_radius = 0.9; c.height = 0.05; mesh = c; col = Color(0.3, 0.55, 0.85)
			"SK10":
				var s := SphereMesh.new(); s.radius = 0.35; s.height = 0.5; mesh = s; col = Color(0.4, 0.75, 0.35)
			"SK13":
				var b := BoxMesh.new(); b.size = Vector3(0.6, 0.3, 0.9); mesh = b; col = Color(0.55, 0.4, 0.25)
			"SK08":
				var t := CylinderMesh.new(); t.top_radius = 0.2; t.bottom_radius = 0.3; t.height = 3.0; mesh = t; col = Color(0.45, 0.32, 0.2)
			_:
				var r := BoxMesh.new(); r.size = Vector3(0.9, 0.7, 0.9); mesh = r; col = Color(0.55, 0.55, 0.6)
		svc.call("_standin_mesh", self, mesh, col, mesh.get_aabb().size.y * 0.5)
		svc.call("_standin_label", self, "%s (%s, %s)" % [nm, svc.call("skill_name", skill), node_id], 2.0 if skill != "SK08" else 3.4)

	func interact_position() -> Vector3:
		return global_position

	func use() -> void:
		var chk: Dictionary = svc.call("can_gather", node_id)
		if not bool(chk.get("ok", false)):
			svc.call("_toast", str(chk.get("text", "")))
			return
		var pl: Node3D = svc.call("_player")
		if pl == null or pl.global_position.distance_to(global_position) > REACH_M:
			return
		svc.call("start_work", "field", node_id, WORK_S, pl.global_position)

	func use_hint() -> String:
		var w: String = svc.call("work_hint")
		if w != "" and str((svc.get("work") as Dictionary).get("id", "")) == node_id:
			return w
		var chk: Dictionary = svc.call("can_gather", node_id)
		return "Use: gather (10 s)" if bool(chk.get("ok", false)) else str(chk.get("text", ""))


## The public custodian table: Use starts the 45 s Relic Recovery commission of the highest unlocked band.
class CustodianTable extends Node3D:
	const WORK_S := 45.0
	var svc: Node

	func _ready() -> void:
		add_to_group(&"usable")
		var b := BoxMesh.new()
		b.size = Vector3(1.6, 0.9, 0.8)
		svc.call("_standin_mesh", self, b, Color(0.6, 0.5, 0.35), 0.45)
		svc.call("_standin_label", self, "Custodian table (Relic Recovery commissions)", 1.8)

	func interact_position() -> Vector3:
		return global_position

	func use() -> void:
		var c: Dictionary = svc.call("commission_for_level")
		var pl: Node3D = svc.call("_player")
		if c.is_empty() or pl == null:
			return
		svc.call("start_work", "commission", str(c["id"]), WORK_S, pl.global_position)

	func use_hint() -> String:
		var w: String = svc.call("work_hint")
		return w if w != "" else "Use: custodian commission (45 s)"


## An agility course: walk its checkpoints in order (no teleport credit) to complete the route.
class AgilityCourse extends Node3D:
	var svc: Node
	var route_id: String = ""
	var next_cp: int = 0
	var last_pos: Vector3 = Vector3.INF
	var started_ms: int = 0
	const CP_RADIUS := 1.6
	const LAP_LIMIT_MS := 120000
	const TELEPORT_M := 12.0

	func _ready() -> void:
		var rt: Dictionary = (svc.get("routes") as Dictionary).get(route_id, {})
		var pts: Array = rt.get("points", [])
		for i: int in pts.size():
			var m := Node3D.new()
			add_child(m)
			m.position = pts[i] as Vector3
			var c := CylinderMesh.new()
			c.top_radius = 0.5
			c.bottom_radius = 0.6
			c.height = 0.25
			svc.call("_standin_mesh", m, c, Color(0.85, 0.75, 0.3), 0.12)
			svc.call("_standin_label", m, "%s %s · checkpoint %d/%d (Agility %d)" % [route_id, str(rt.get("name", "")), i + 1, pts.size(), int(rt.get("skill_level", 1))], 1.4)

	func _process(_delta: float) -> void:
		var pl: Node3D = svc.call("_player")
		if pl == null:
			return
		var p := pl.global_position
		if last_pos != Vector3.INF and p.distance_to(last_pos) > TELEPORT_M:
			next_cp = 0   # teleporting over checkpoints gives no credit (canon ACTIVITY_SK16)
		last_pos = p
		var rt: Dictionary = (svc.get("routes") as Dictionary).get(route_id, {})
		var pts: Array = rt.get("points", [])
		if pts.is_empty():
			return
		var now := Time.get_ticks_msec()
		if next_cp > 0 and now - started_ms > LAP_LIMIT_MS:
			next_cp = 0
		if p.distance_to(pts[next_cp] as Vector3) <= CP_RADIUS:
			if next_cp == 0:
				started_ms = now
			next_cp += 1
			if next_cp >= pts.size():
				next_cp = 0
				var r: Dictionary = svc.call("complete_route", route_id, str(svc.call("now_ms")))
				svc.call("_toast", ("%s complete · +%d Agility XP" % [str(rt.get("name", "")), int(r.get("xp", 0))]) if bool(r.get("ok", false)) else str(r.get("text", r.get("reason", ""))))
