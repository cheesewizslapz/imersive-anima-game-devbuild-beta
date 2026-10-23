extends SceneTree
## Professions and economy (build-1-40 B9, 2026-10-20). Suite job "professions", prefix PROFESSIONS, tier core.
##   python -I tests/run_suite.py --job professions
## Headless, no world scene, a scratch adventure profile (saves isolated as in tests/test_start_screen.gd:115-120).
## 1) data: canon field nodes, tool families, agility routes, commissions and 475 recipes load
## 2) the profession tool transaction: equip, wrong family, unowned, emptied slot blocks work, Campaign state holds it
## 3) all 17 general skills gain XP from their own action: field nodes (SK01, SK03, SK08, SK10, SK13) with exact
##    yields and renewal, the homestead gathering hand-off (SK03/SK08 through Campaign), the Relic Recovery commission
##    (SK14), an agility route (SK16: first completion, a 25% practice lap, a replayed lap pays nothing) and one level-1
##    recipe for each of the 11 recipe skills, each with exact inputs out and outputs in
## 4) a recipe crafts exactly once per receipt: replay is a duplicate that touches nothing; missing inputs and a skill
##    gate refuse without taking anything
## 5) vendors in copper: buy, replayed buy, sell (rounded down), buyback for exactly what was paid, 10 slots, 60 minutes,
##    keepsakes refused, the requirement shown, "1 gold 20 silver"
## 6) the Professions window (17 skills, 12 tool slots, copper), the Currency, Bag and Crafting pages during an adventure
## 7) the stand-in world: field nodes, agility checkpoints, the custodian table and 12 stations, all labelled STAND-IN

const OURS: Array[String] = ["scripts/campaign/profession_actions.gd", "scripts/campaign/crafting_station.gd",
	"scripts/economy/vendors.gd", "scripts/hud/window_pages.gd", "scripts/homestead/starter_resources.gd",
	"tests/campaign/test_professions.gd"]
const ProfessionActions := preload("res://scripts/campaign/profession_actions.gd")
const CraftingStation := preload("res://scripts/campaign/crafting_station.gd")
## window_pages.gd and starter_resources.gd name autoloads directly, so they are loaded inside _run (after the autoloads).
const STARTER_PATH := "res://scripts/homestead/starter_resources.gd"
const PAGES_PATH := "res://scripts/hud/window_pages.gd"
const RECIPE_SKILLS: Array[String] = ["SK02", "SK04", "SK05", "SK06", "SK07", "SK09", "SK11", "SK12", "SK14", "SK15", "SK17"]
const FIELD_SKILLS: Array[String] = ["SK01", "SK03", "SK08", "SK10", "SK13"]


class Catcher extends Logger:
	var ours: PackedStringArray = PackedStringArray()
	var files: Array[String] = []

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		for f: String in files:
			if file.contains(f) or code.contains(f) or rationale.contains(f):
				ours.append("%s %s:%d %s %s" % ["WARNING" if error_type == ERROR_TYPE_WARNING else "ERROR", file, line, code, rationale])
				return

	func _log_message(_message: String, _error: bool) -> void:
		pass


var catcher: Catcher = Catcher.new()
var fails := 0
var camp: Node
var inv: Node
var eco: Node
var vend: Node
var svc: Node


func _initialize() -> void:
	catcher.files = OURS
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("PROFESSIONS %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _count(id: String) -> int:
	var n := 0
	for e: Variant in inv.call("bag"):
		if str((e as Dictionary).get("id", "")) == id:
			n += int((e as Dictionary).get("count", 0))
	return n


func _xp(skill: String) -> int:
	return int((camp.call("general_skill", skill) as Dictionary).get("xp", 0))


func _level1_node(skill: String) -> String:
	for id: String in svc.call("nodes_of", skill):
		var n: Dictionary = svc.call("field_node", id)
		if int(n["level"]) == 1 and int(n["band"]) == 1:
			return id
	return ""


func _run() -> void:
	await process_frame
	camp = root.get_node_or_null("Campaign")
	inv = root.get_node("Inventory")
	eco = root.get_node("Economy")
	vend = root.get_node("Vendors")
	var dir := "user://professions_test_%d" % Time.get_ticks_usec()
	for sub: String in ["characters", "saves", "mirror", "photos", "profiles"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir.path_join(sub)))
	var roster := root.get_node("CharacterRoster")
	roster.set("path", dir + "/characters/roster.json")
	roster.set("saves_dir_override", dir + "/saves/")
	roster.call("load_roster")
	(inv.get("bags") as Dictionary).clear()
	inv.set("path", dir + "/characters/inventory.json")
	var saves := root.get_node("SaveManager")
	saves.set("save_dir", dir + "/saves/")
	saves.set("autosave_enabled", false)
	root.get_node("SaveMirror").set("folder_override", dir + "/mirror/")
	root.get_node("GamePhotos").set("folder_override", dir + "/photos/")
	camp.set("profiles_dir", dir + "/profiles/")
	var cr: Dictionary = camp.call("create_profile", {"name": "Profession Tester", "body": "warrior_orange"})
	_check(bool(cr.get("ok", false)) and bool(camp.call("is_active")), "an adventure profile is entered", str(cr))
	if not bool(camp.call("is_active")):
		return _end()
	svc = ProfessionActions.service()
	await process_frame
	await process_frame

	# --- 1) data ---
	var errs: Array = svc.get("load_errors")
	var node_ids: Array = svc.get("node_ids")
	var fams: Array = svc.get("families")
	var by_skill := {}
	for id: Variant in node_ids:
		var sk := str((svc.call("field_node", str(id)) as Dictionary)["skill"])
		by_skill[sk] = int(by_skill.get(sk, 0)) + 1
	_check(errs.is_empty() and node_ids.size() >= 150 and fams.size() == 12 and (svc.get("routes") as Dictionary).size() == 4
		and not (svc.get("commissions") as Dictionary).is_empty() and CraftingStation.recipe_count() == 475,
		"canon nodes, 12 tool families, 4 agility routes, commissions and 475 recipes load",
		"errors %s, nodes %d %s, families %d, recipes %d" % [str(errs), node_ids.size(), str(by_skill), fams.size(), CraftingStation.recipe_count()])
	_check(root.get_node_or_null("ProfessionActions") == svc, "the ProfessionActions service sits at /root")

	# --- 2) the profession tool transaction ---
	for t: String in ["TOOL_01_FISHING_ROD", "TOOL_01_PICK", "TOOL_01_AXE", "TOOL_01_FORAGE_SHEARS", "TOOL_01_FIELD_KNIFE"]:
		inv.call("add", t, 1)
	var rev0 := int(camp.call("revision"))
	var e1: Dictionary = svc.call("equip_tool", "FISHING_ROD", "TOOL_01_FISHING_ROD")
	var tools: Dictionary = (camp.call("section", "professions") as Dictionary).get("tools", {})
	_check(bool(e1.get("ok", false)) and str(e1.get("slot", "")) == "profession_tool:FISHING_ROD" and str(tools.get("FISHING_ROD", "")) == "TOOL_01_FISHING_ROD"
		and int(camp.call("revision")) == rev0 + 1, "equipping a rod is one Campaign command into the professions state", str(e1))
	var e2: Dictionary = svc.call("equip_tool", "FISHING_ROD", "TOOL_01_AXE")
	var e3: Dictionary = svc.call("equip_tool", "FORAGE_SHEARS", "TOOL_02_FORAGE_SHEARS")
	_check(str(e2.get("reason", "")) == "wrong_family" and str(e3.get("reason", "")) == "not_owned" and str(svc.call("equipped_tool", "FISHING_ROD")) == "TOOL_01_FISHING_ROD",
		"a wrong-family or unowned tool is refused and the old tool stays", "%s / %s" % [str(e2), str(e3)])
	var e4: Dictionary = svc.call("equip_tool", "FIELD_KNIFE", "")
	var hunt := _level1_node("SK13")
	var blocked: Dictionary = svc.call("can_gather", hunt)
	_check(bool(e4.get("ok", false)) and str(blocked.get("reason", "")) == "no_tool" and str(svc.call("equipped_tool", "FIELD_KNIFE")) == "",
		"an emptied knife slot stays empty and blocks hunting", str(blocked))
	svc.call("equip_tool", "FIELD_KNIFE", "TOOL_01_FIELD_KNIFE")
	_check(str(svc.call("equipped_tool", "PICK")) == "TOOL_01_PICK", "a never-set slot takes the owned band-1 tool")

	# --- 3) every general skill gains XP from its action ---
	var gained := {}
	var t0 := int(ProfessionActions.now_ms())
	for sk: String in FIELD_SKILLS:
		var nid := _level1_node(sk)
		var n: Dictionary = svc.call("field_node", nid)
		var before := {}
		for o: Variant in n.get("outputs", []):
			before[str((o as Dictionary)["id"])] = _count(str((o as Dictionary)["id"]))
		var x0 := _xp(sk)
		var r: Dictionary = svc.call("gather", nid, t0)
		var exact := bool(r.get("ok", false))
		for o: Variant in n.get("outputs", []):
			var od: Dictionary = o
			exact = exact and _count(str(od["id"])) == int(before[str(od["id"])]) + int(od["count"])
		gained[sk] = _xp(sk) - x0
		_check(exact and int(gained[sk]) == 15, "%s field node %s: exact yield %s and 15 XP" % [sk, nid, str(n.get("outputs", []))], str(r).left(220))
	var fish := _level1_node("SK01")
	var again: Dictionary = svc.call("gather", fish, t0 + 1000)
	var renewed: Dictionary = svc.call("gather", fish, t0 + 301000)
	_check(str(again.get("reason", "")) == "depleted" and bool(renewed.get("ok", false)), "a harvested node waits 300 s, then renews",
		"%s / %s" % [str(again.get("reason", "")), str(renewed.get("reason", "ok"))])
	# the homestead hand-off: starter_resources pays SK08/SK03 through Campaign now
	var starter: Script = load(STARTER_PATH)
	var sr: Node = starter.new()
	root.add_child(sr)
	var x8 := _xp("SK08")
	var fake := {"id": "TEST_TREE", "item": "M_WOODCUTTING_01", "contract": {"yield_count": 3, "gathering_skill": "SK08", "xp": 15}}
	sr.call("_pay", fake, 1000.0)
	sr.call("_pay", fake, 1000.0)
	_check(_xp("SK08") == x8 + 15 and int((sr.get("xp") as Dictionary).get("SK08", -1)) == _xp("SK08"),
		"homestead gathering XP goes to Campaign once per yield and the module only mirrors it", "campaign %d, mirror %s" % [_xp("SK08"), str(sr.get("xp"))])
	sr.queue_free()
	# SK14 commission
	var com: Dictionary = svc.call("commission_for_level")
	var x14 := _xp("SK14")
	var rc: Dictionary = svc.call("commission", str(com.get("id", "")), t0)
	_check(bool(rc.get("ok", false)) and _xp("SK14") == x14 + 15 and _count("M_RELIC_RECOVERY_01") == 1, "the custodian commission gives a Wayfarer Fitting and Relic Recovery XP", str(rc).left(200))
	gained["SK14"] = _xp("SK14") - x14
	# SK16 agility
	var x16 := _xp("SK16")
	var a1: Dictionary = svc.call("complete_route", "AGILITY01", "lap-1")
	var a2: Dictionary = svc.call("complete_route", "AGILITY01", "lap-2")
	var x16b := _xp("SK16")
	var a3: Dictionary = svc.call("complete_route", "AGILITY01", "lap-2")
	var a4: Dictionary = svc.call("complete_route", "AGILITY02", "lap-1")
	_check(bool(a1.get("first", false)) and int(a1.get("xp", 0)) == 15 and int(a2.get("xp", 0)) == 3 and x16b == x16 + 18 and _xp("SK16") == x16b
		and str(a4.get("reason", "")) == "skill_level", "agility: first completion 15 XP, practice lap 25%, a replayed lap pays nothing, Reed Balance needs level 11",
		"%s / %s / %s / %s" % [str(a1), str(a2), str(a3).left(80), str(a4)])
	gained["SK16"] = x16b - x16
	# the 11 recipe skills
	for sk: String in RECIPE_SKILLS:
		var rid := CraftingStation.first_recipe_of(sk)
		var rec: Dictionary = CraftingStation.recipe(rid)
		var ins: Dictionary = rec.get("inputs", {})
		var outs: Dictionary = rec.get("outputs", {})
		for id: String in ins.keys():
			inv.call("add", id, int(ins[id]))
		var snap := {}
		for id: String in ins.keys():
			snap[id] = _count(id)
		for id: String in outs.keys():
			snap[id] = _count(id)
		var x0 := _xp(sk)
		var r: Dictionary = CraftingStation.craft(rid, "t-" + rid, 1, str(rec.get("station", "")))
		var exact := bool(r.get("ok", false))
		var delta := {}
		for id: String in snap.keys():
			delta[id] = int(outs.get(id, 0)) - int(ins.get(id, 0))
		for id: String in snap.keys():
			exact = exact and _count(id) == int(snap[id]) + int(delta[id])
		gained[sk] = _xp(sk) - x0
		_check(exact and int(gained[sk]) == int(rec.get("xp", 0)) and int(rec.get("skill_level", 0)) == 1,
			"%s recipe %s at the %s: exact inputs out, outputs in, %d XP" % [sk, rid, str(rec.get("station", "")), int(rec.get("xp", 0))], str(r).left(200))
	var all17: Array[String] = []
	for sk: String in camp.call("general_skill_ids"):
		if int(gained.get(sk, 0)) > 0:
			all17.append(sk)
	_check(all17.size() == 17, "all 17 general skills gained XP from their own action", ",".join(PackedStringArray(all17)))

	# --- 4) once per receipt ---
	for id: String in ["M_FISHING_01", "M_FARMING_01", "M_COOKING_01"]:
		var have := _count(id)
		if have > 0:
			eco.call("take_items", id, have)
	inv.call("add", "M_FISHING_01", 1)
	inv.call("add", "M_FARMING_01", 2)
	var x2 := _xp("SK02")
	var c1 := CraftingStation.craft("REC_MEAL_01", "once-1", 1, "hearth")
	var after1 := [_count("M_FISHING_01"), _count("M_FARMING_01"), _count("M_COOKING_01"), _xp("SK02")]
	var c2 := CraftingStation.craft("REC_MEAL_01", "once-1", 1, "hearth")
	var after2 := [_count("M_FISHING_01"), _count("M_FARMING_01"), _count("M_COOKING_01"), _xp("SK02")]
	_check(bool(c1.get("ok", false)) and after1 == [0, 0, 2, x2 + 15], "Uvren Stew: 1 Uvren and 2 produce become exactly 2 stews and 15 Cooking XP", str(after1))
	_check(bool(c2.get("duplicate", false)) and after2 == after1, "replaying the same request is a duplicate that takes and pays nothing", str(c2).left(160))
	inv.call("add", "M_FISHING_01", 1)
	var c3 := CraftingStation.craft("REC_MEAL_01", "once-2", 1, "hearth")
	var c4 := CraftingStation.craft("REC_MEAL_01", "once-3", 1, "forge")
	var c5 := CraftingStation.craft("REC_BUILD_01_WORKBENCH", "once-4", 1, "")
	_check(str(c3.get("reason", "")) == "missing_inputs" and _count("M_FISHING_01") == 1 and str(c4.get("reason", "")) == "wrong_station"
		and str(c5.get("reason", "")) == "skill_level", "missing inputs, the wrong station and a level-9 recipe refuse without taking anything",
		"%s / %s / %s" % [str(c3.get("reason", "")), str(c4.get("reason", "")), str(c5.get("reason", ""))])

	# --- 5) vendors in copper ---
	_check(str(eco.call("format_copper", 12000)) == "1 gold 20 silver", "12000 copper reads 1 gold 20 silver")
	eco.call("add_copper", "TEST:seed", 1000)
	var cu0 := int(eco.call("copper"))
	var stew0 := _count("M_COOKING_01")
	var q: Dictionary = vend.call("quote", "VENDOR01", "M_COOKING_01", 2)
	_check(bool(q.get("ok", false)) and int(q.get("unit", 0)) == 20 and int(q.get("total", 0)) == 40 and str(q.get("requirement", "")) != "" and int(q.get("owned", -1)) == stew0,
		"the quote shows unit and total copper, the owned amount and the requirement", str(q).left(240))
	var b1: Dictionary = vend.call("buy_copper", "VENDOR01", "M_COOKING_01", 2, "t-buy-1")
	var b2: Dictionary = vend.call("buy_copper", "VENDOR01", "M_COOKING_01", 2, "t-buy-1")
	_check(bool(b1.get("ok", false)) and int(eco.call("copper")) == cu0 - 40 and _count("M_COOKING_01") == stew0 + 2 and bool(b2.get("duplicate", false)),
		"buying 2 stews costs 40 copper once; the replayed request pays nothing", "%s / %s" % [str(b1), str(b2)])
	var ts := 1_900_000_000_000
	var s1: Dictionary = vend.call("sell_copper", "VENDOR01", "M_COOKING_01", 2, "t-sell-1", "", ts)
	var bb: Array = vend.call("buyback_list", ts)
	_check(bool(s1.get("ok", false)) and int(s1.get("earned", 0)) == 10 and int(eco.call("copper")) == cu0 - 30 and _count("M_COOKING_01") == stew0
		and bb.size() == 1 and int((bb[0] as Dictionary).get("paid", 0)) == 10, "selling 2 stews pays floor(20 x 0.25) = 5 copper each and opens a buyback slot", str(s1))
	var k1: Dictionary = vend.call("buyback", "t-sell-1", "t-bb-1", "", ts + 1000)
	_check(bool(k1.get("ok", false)) and int(eco.call("copper")) == cu0 - 40 and _count("M_COOKING_01") == stew0 + 2 and (vend.call("buyback_list", ts + 1000) as Array).is_empty(),
		"buyback returns the exact stews for exactly the 10 copper paid", str(k1))
	inv.call("add", "M_COOKING_01", 11)
	for i: int in 11:
		vend.call("sell_copper", "VENDOR01", "M_COOKING_01", 1, "t-many-%d" % i, "", ts + 2000 + i)
	var many: Array = vend.call("buyback_list", ts + 3000)
	var late: Array = vend.call("buyback_list", ts + 2000 + 61 * 60000)
	var k2: Dictionary = vend.call("buyback", "t-many-10", "t-bb-2", "", ts + 2000 + 61 * 60000)
	_check(many.size() == 10 and str((many[0] as Dictionary).get("id", "")) == "t-many-1" and late.is_empty() and not bool(k2.get("ok", true)),
		"buyback keeps the newest 10 sales for 60 minutes", "%d slots, %d after 61 min, %s" % [many.size(), late.size(), str(k2)])
	inv.call("add", "ITEM_HOME_KEEPSAKE", 1)
	var s2: Dictionary = vend.call("sell_copper", "VENDOR01", "ITEM_HOME_KEEPSAKE", 1, "t-keep")
	_check(not bool(s2.get("ok", true)) and _count("ITEM_HOME_KEEPSAKE") == 1, "a keepsake is never bought", str(s2))
	var commerce: Dictionary = camp.call("section", "commerce")
	_check((commerce.get("buyback", []) as Array).size() == 10, "the buyback slots live in the Campaign state (rolled back with a checkpoint)")

	# --- 6) the windows during an adventure ---
	var pages: Script = load(PAGES_PATH)
	var w := Control.new()
	root.add_child(w)
	var prof: Control = pages.call("build", {"page": "skills", "group": "gathering"}, w)
	w.add_child(prof)
	var rows := prof.find_children("Skill_SK*", "", true, false)
	var slots := prof.find_children("Tool_*", "OptionButton", true, false)
	var purse := prof.find_child("Copper", true, false) as Label
	_check(rows.size() == 17 and slots.size() == 12 and purse != null and purse.text.contains(str(eco.call("format_copper", int(eco.call("copper"))))),
		"the Professions window lists 17 skills, 12 tool slots and the copper", "%d rows, %d slots, %s" % [rows.size(), slots.size(), purse.text if purse else "no purse"])
	var rod_slot: OptionButton = null
	for s: Node in slots:
		if str(s.name) == "Tool_FISHING_ROD":
			rod_slot = s as OptionButton
	_check(rod_slot != null and str(rod_slot.get_item_metadata(rod_slot.selected)) == "TOOL_01_FISHING_ROD", "the rod slot shows the equipped rod")
	var cur: Control = pages.call("build", {"page": "currency"}, w)
	w.add_child(cur)
	var tot := cur.find_child("CopperTotal", true, false) as Label
	var bag: Control = pages.call("build", {"page": "bag", "cat": ""}, w)
	w.add_child(bag)
	var bag_cu := bag.find_child("Copper", true, false) as Label
	var craft: Control = pages.call("build", {"page": "layout", "layout": "crafting", "label": "Crafting"}, w)
	w.add_child(craft)
	_check(tot != null and tot.text == str(eco.call("format_copper", int(eco.call("copper")))) and bag_cu != null and craft.find_child("Crafting", true, false) != null,
		"the Currency tab and the Bags window show copper; the Crafting tab lists the stations", tot.text if tot else "no total")
	w.queue_free()

	# --- 7) the stand-in world ---
	var holder := Node3D.new()
	root.add_child(holder)
	var world := ProfessionActions.mount(holder)
	await process_frame
	var fn := world.get_node("FieldNodes").get_child_count()
	var stations := world.find_children("*", "Node3D", false, false).filter(func(n: Node) -> bool: return n.get_script() == CraftingStation)
	var labels := world.find_children("*", "Label3D", true, false)
	var unlabelled := 0
	for l: Node in labels:
		if not (l as Label3D).text.begins_with("STAND-IN: "):
			unlabelled += 1
	var bench := world.get_node_or_null("Public_bench") as Node3D
	_check(fn == node_ids.size() and stations.size() == 12 and world.get_node_or_null("CustodianTable") != null and world.get_node_or_null("AGILITY01") != null
		and unlabelled == 0 and bench != null and bench.position.distance_to(Vector3(-1057.0, -26.559, 1189.0)) < 20.0,
		"mount places every field node, 12 stations, the custodian table and the agility routes, all labelled STAND-IN",
		"%d nodes, %d stations, %d labels, %d unlabelled" % [fn, stations.size(), labels.size(), unlabelled])
	holder.queue_free()
	await process_frame
	_end()


func _end() -> void:
	_check(catcher.ours.is_empty(), "no script errors or warnings from the professions files", "\n".join(catcher.ours).left(1200))
	if camp and bool(camp.call("is_active")):
		camp.call("leave_profile")
	print("PROFESSIONS RESULT %s  (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
