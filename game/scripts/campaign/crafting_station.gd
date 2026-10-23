extends Node3D
## Crafting station (build-1-40 B9, 2026-10-20, PROVISIONAL). One stand-in station of a canon kind (alembic, animal
## shelter, bench, cultivated bed, flow workstation, forge, hearth, inscription table, kiln, lapidary wheel) reading
## res://data/campaign/catalog/recipes_campaign.json (475 recipes, material tiers 1-5). Group "usable": Use opens its
## recipe list; recipes above the character's level are previewed with the unmet requirement shown (canon unlock_rule).
##
## The craft transaction (canon CRAFT_TRANSACTION_V1, static, so tests and other systems call it without a station):
##   preview(recipe, batch, station) -> {"ok", "reason", "inputs", "outputs", "have", "missing", "skill", "level_needed",
##                                       "level", "xp"}: skill level and EXACT inputs in the bag
##   craft(recipe, request_id, batch, station) -> once per request: receipt CRAFT:<request_id>. A request whose receipt
##       exists returns the stored receipt (duplicate) and touches nothing. Otherwise the exact inputs leave the bag, then
##       ONE Campaign grant pays the outputs and the recipe XP x batch to the recipe's general skill (overflow waits in
##       the Campaign pending tray, never dropped). A refused grant puts the inputs back.
## PROVISIONAL: crafting does not require the profession tool (the opening kit has no field knife for REC_ASSEMBLY_01);
## no queue or timers (each craft commits at once; canon seconds are shown only).

const RECIPES := "res://data/campaign/catalog/recipes_campaign.json"
const BATCH_LIMIT := 99
const PREVIEW_AHEAD := 9      ## levels above the character's level still listed (greyed, requirement shown)
const CLOSE_DISTANCE_M := 4.5
## Old Crown Ford public workshop (canon station_contracts public_access): all ten kinds in a row beside the public bench.
const PUBLIC_KINDS: Array[String] = ["bench", "forge", "kiln", "hearth", "alembic", "inscription table", "lapidary wheel",
	"flow workstation", "cultivated bed", "animal shelter"]
const PUBLIC_STEP := Vector3(2.6, 0.0, 0.0)
const PUBLIC_FIRST_OFFSET := Vector3(-14.0, 0.0, -6.0)
## Homestead (canon opening_crafting_access): the family hearth and the family-owned bench, outside the gate (PROVISIONAL).
const FAMILY_HEARTH_OFFSET := Vector3(-5.0, 0.0, 6.0)
const FAMILY_BENCH_OFFSET := Vector3(5.0, 0.0, 6.0)

static var _recipes: Dictionary = {}       ## id -> recipe row
static var _order: Array[String] = []      ## ids by station, skill level, id
static var _station_skills: Dictionary = {} ## station kind -> Array of SK ids

var kind: String = "bench"
var title: String = ""
var _layer: CanvasLayer
var _list: VBoxContainer
var _status: Label


# --- data ------------------------------------------------------------------------------------------------------------

static func _load() -> void:
	if not _recipes.is_empty():
		return
	if not FileAccess.file_exists(RECIPES):
		return
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(RECIPES))
	if not (v is Dictionary):
		return
	var d: Dictionary = v
	for r: Variant in d.get("recipes", []):
		var rd: Dictionary = r
		_recipes[str(rd.get("id", ""))] = rd
		var st := str(rd.get("station", ""))
		if not _station_skills.has(st):
			_station_skills[st] = []
		if not (_station_skills[st] as Array).has(str(rd.get("skill", ""))):
			(_station_skills[st] as Array).append(str(rd.get("skill", "")))
	for k: String in _recipes.keys():
		_order.append(k)
	_order.sort_custom(func(a: String, b: String) -> bool:
		var ra: Dictionary = _recipes[a]
		var rb: Dictionary = _recipes[b]
		if int(ra.get("skill_level", 1)) != int(rb.get("skill_level", 1)):
			return int(ra.get("skill_level", 1)) < int(rb.get("skill_level", 1))
		return a < b)


static func recipe(id: String) -> Dictionary:
	_load()
	return _recipes.get(id, {})


static func recipe_count() -> int:
	_load()
	return _recipes.size()


## Recipe ids made at a station kind ("" = all), lowest skill level first.
static func recipes_at(station: String) -> Array[String]:
	_load()
	var out: Array[String] = []
	for id: String in _order:
		if station == "" or str((_recipes[id] as Dictionary).get("station", "")) == station:
			out.append(id)
	return out


static func station_kinds() -> Array[String]:
	_load()
	var out: Array[String] = []
	for k: String in _station_skills.keys():
		out.append(k)
	out.sort()
	return out


static func stations_for_skill(skill: String) -> Array[String]:
	_load()
	var out: Array[String] = []
	for k: String in _station_skills.keys():
		if (_station_skills[k] as Array).has(skill):
			out.append(k)
	out.sort()
	return out


## The first recipe of a skill at the lowest level (tests and the Professions window).
static func first_recipe_of(skill: String) -> String:
	for id: String in recipes_at(""):
		if str((_recipes[id] as Dictionary).get("skill", "")) == skill:
			return id
	return ""


# --- the transaction -------------------------------------------------------------------------------------------------

static func _root_node(path: String) -> Node:
	var t := Engine.get_main_loop() as SceneTree
	return t.root.get_node_or_null(NodePath(path)) if t else null


static func _no(reason: String, extra: Dictionary = {}) -> Dictionary:
	var o := {"ok": false, "reason": reason}
	o.merge(extra, true)
	return o


static func _scaled(d: Variant, batch: int) -> Dictionary:
	var out := {}
	if d is Dictionary:
		for k: String in (d as Dictionary).keys():
			out[k] = int((d as Dictionary)[k]) * batch
	return out


## Everything the craft would use and make, with what the bag holds now. ok only when the skill level is met and every
## input is in the bag in full.
static func preview(recipe_id: String, batch: int = 1, station: String = "") -> Dictionary:
	var rec := recipe(recipe_id)
	if rec.is_empty():
		return _no("unknown_recipe")
	if batch < 1 or batch > BATCH_LIMIT:
		return _no("bad_batch")
	if station != "" and str(rec.get("station", "")) != station:
		return _no("wrong_station", {"station": str(rec.get("station", ""))})
	var camp := _root_node("Campaign")
	var eco := _root_node("Economy")
	var skill := str(rec.get("skill", ""))
	var lv := int(camp.call("general_skill_level", skill)) if camp and bool(camp.call("is_active")) else 1
	var uid := str(camp.call("character_uid")) if camp and bool(camp.call("is_active")) else ""
	var inputs := _scaled(rec.get("inputs", {}), batch)
	var have := {}
	var missing := {}
	for id: String in inputs.keys():
		var n := int(eco.call("count_item", id, uid)) if eco else 0
		have[id] = n
		if n < int(inputs[id]):
			missing[id] = int(inputs[id]) - n
	var need := int(rec.get("skill_level", 1))
	var reason := ""
	if lv < need:
		reason = "skill_level"
	elif not missing.is_empty():
		reason = "missing_inputs"
	return {"ok": reason == "", "reason": reason, "recipe": recipe_id, "station": str(rec.get("station", "")), "batch": batch,
		"inputs": inputs, "outputs": _scaled(rec.get("outputs", {}), batch), "have": have, "missing": missing, "skill": skill,
		"skill_name": str(rec.get("skill_name", skill)), "level_needed": need, "level": lv, "xp": int(rec.get("xp", 0)) * batch,
		"seconds": int(rec.get("seconds", 0))}


## Crafts once per request id. See the file header for the order and the guarantees.
static func craft(recipe_id: String, request_id: String, batch: int = 1, station: String = "") -> Dictionary:
	var camp := _root_node("Campaign")
	var eco := _root_node("Economy")
	var inv := _root_node("Inventory")
	if camp == null or eco == null or inv == null or not bool(camp.call("is_active")):
		return _no("no_campaign")
	if request_id == "":
		return _no("request_id_missing")
	var receipt := "CRAFT:" + request_id
	if bool(camp.call("has_receipt", receipt)):
		var st: Dictionary = camp.get("state")
		var got: Dictionary = ((st.get("receipts", {}) as Dictionary).get(receipt, {}) as Dictionary).duplicate(true)
		got["ok"] = true
		got["duplicate"] = true
		got["receipt"] = receipt
		return got
	var pv := preview(recipe_id, batch, station)
	if not bool(pv.get("ok", false)):
		return pv
	var uid := str(camp.call("character_uid"))
	var inputs: Dictionary = pv["inputs"]
	var taken: Array[Dictionary] = []
	for id: String in inputs.keys():
		if not bool(eco.call("take_items", id, int(inputs[id]), uid)):
			_refund(inv, taken, uid)
			return _no("inputs_changed")
		taken.append({"id": id, "count": int(inputs[id])})
	var outs: Array = []
	var outputs: Dictionary = pv["outputs"]
	for id: String in outputs.keys():
		outs.append({"id": id, "count": int(outputs[id])})
	var skill := str(pv["skill"])
	var cmd := {"type": "grant", "receipt": receipt, "items": outs}
	if int(pv["xp"]) > 0:
		cmd["general_xp"] = [{"skill": skill, "xp": int(pv["xp"])}]
	var r: Dictionary = camp.call("submit_now", "craft-" + request_id, cmd)
	if not bool(r.get("ok", false)):
		_refund(inv, taken, uid)
		return _no(str(r.get("reason", "refused")))
	var qr := _root_node("QuestRunner")
	if qr:
		qr.call("notify", "craft", {"recipe": recipe_id, "count": batch, "event_id": receipt})
	return {"ok": true, "receipt": receipt, "recipe": recipe_id, "batch": batch, "consumed": inputs, "items": r.get("items", []),
		"pending": r.get("pending", []), "skill": skill, "xp": int(pv["xp"]), "revision": int(r.get("revision", 0))}


static func _refund(inv: Node, taken: Array[Dictionary], uid: String) -> void:
	for t: Dictionary in taken:
		inv.call("add", str(t["id"]), int(t["count"]), {}, uid)


# --- world placement -------------------------------------------------------------------------------------------------

static func make(station_kind: String, label: String = "") -> Node3D:
	var s: Script = load("res://scripts/campaign/crafting_station.gd")
	var n: Node3D = s.new()
	n.set("kind", station_kind)
	n.set("title", label if label != "" else station_kind.capitalize())
	n.name = "Station_" + station_kind.replace(" ", "_")
	return n


## The Old Crown Ford public workshop: one station of each kind in a row near the public bench (local = world coords).
static func mount_public(parent: Node3D, bench: Vector3) -> void:
	var at := bench + PUBLIC_FIRST_OFFSET
	for k: String in PUBLIC_KINDS:
		var n := make(k, "Public " + k)
		n.name = "Public_" + k.replace(" ", "_")
		parent.add_child(n)
		n.position = at
		at += PUBLIC_STEP


## The homestead's family hearth and family bench.
static func mount_family(parent: Node3D, gate: Vector3) -> void:
	var h := make("hearth", "Family hearth")
	h.name = "Family_hearth"
	parent.add_child(h)
	h.position = gate + FAMILY_HEARTH_OFFSET
	var b := make("bench", "Family bench")
	b.name = "Family_bench"
	parent.add_child(b)
	b.position = gate + FAMILY_BENCH_OFFSET


func _ready() -> void:
	add_to_group(&"usable")
	var m := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(1.6, 0.9, 0.9)
	m.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.45, 0.38, 0.3) if kind != "forge" and kind != "kiln" and kind != "hearth" else Color(0.55, 0.3, 0.2)
	m.material_override = mat
	m.position = Vector3(0, 0.45, 0)
	m.visibility_range_end = 150.0
	add_child(m)
	var l := Label3D.new()
	l.text = "STAND-IN: %s (%d recipes)" % [title, recipes_at(kind).size()]
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size = 28
	l.pixel_size = 0.004
	l.position = Vector3(0, 1.7, 0)
	l.visibility_range_end = 45.0
	add_child(l)
	_ground.call_deferred()


## Settles the station on the ground below it (the canon height is a survey estimate).
func _ground() -> void:
	if not is_inside_tree():
		return
	var w3 := get_world_3d()
	if w3 == null:
		return
	var space: PhysicsDirectSpaceState3D = w3.direct_space_state
	if space == null:
		return
	var q := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 20.0, global_position + Vector3.DOWN * 20.0)
	var hit := space.intersect_ray(q)
	if not hit.is_empty():
		global_position = hit["position"] as Vector3


func interact_position() -> Vector3:
	return global_position


func use_hint() -> String:
	return "Use: %s" % title


func use() -> void:
	if _layer and _layer.visible:
		_layer.visible = false
		return
	_open()


func _process(_delta: float) -> void:
	if _layer == null or not _layer.visible:
		return
	var pl := get_tree().get_first_node_in_group(&"player") as Node3D
	if pl and pl.global_position.distance_to(global_position) > CLOSE_DISTANCE_M:
		_layer.visible = false


func _open() -> void:
	if _layer == null:
		_layer = CanvasLayer.new()
		_layer.layer = 20
		add_child(_layer)
		var p := PanelContainer.new()
		p.position = Vector2(40, 120)
		p.custom_minimum_size = Vector2(560, 420)
		_layer.add_child(p)
		var col := VBoxContainer.new()
		p.add_child(col)
		var head := HBoxContainer.new()
		var t := Label.new()
		t.text = title
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		head.add_child(t)
		var close := Button.new()
		close.text = "Close"
		close.pressed.connect(func() -> void: _layer.visible = false)
		head.add_child(close)
		col.add_child(head)
		_status = Label.new()
		_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_status.custom_minimum_size.x = 520
		col.add_child(_status)
		var sc := ScrollContainer.new()
		sc.custom_minimum_size = Vector2(540, 340)
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		col.add_child(sc)
		_list = VBoxContainer.new()
		_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sc.add_child(_list)
	_layer.visible = true
	_fill()


func _name_of(id: String) -> String:
	var inv := get_node_or_null(^"/root/Inventory")
	var d: Dictionary = inv.call("item", id) if inv else {}
	return str(d.get("name", id))


## Lists the recipes: craftable first by level, unmet ones greyed with the requirement shown.
func _fill() -> void:
	for c: Node in _list.get_children():
		c.queue_free()
	var camp := get_node_or_null(^"/root/Campaign")
	if camp == null or not bool(camp.call("is_active")):
		_status.text = "Stations work during an adventure."
		return
	var shown := 0
	for id: String in recipes_at(kind):
		var pv := preview(id, 1, kind)
		if int(pv.get("level_needed", 1)) > int(pv.get("level", 1)) + PREVIEW_AHEAD:
			continue
		shown += 1
		var row := HBoxContainer.new()
		var ins: PackedStringArray = []
		for k: String in (pv["inputs"] as Dictionary).keys():
			ins.append("%s %d/%d" % [_name_of(k), int((pv["have"] as Dictionary)[k]), int((pv["inputs"] as Dictionary)[k])])
		var outs: PackedStringArray = []
		for k: String in (pv["outputs"] as Dictionary).keys():
			outs.append("%d %s" % [int((pv["outputs"] as Dictionary)[k]), _name_of(k)])
		var l := Label.new()
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.custom_minimum_size.x = 400
		var req := "" if str(pv["reason"]) != "skill_level" else "  [requires %s %d]" % [str(pv["skill_name"]), int(pv["level_needed"])]
		l.text = "%s  <-  %s  (%s %d, %d XP, %d s)%s" % [", ".join(outs), ", ".join(ins), str(pv["skill_name"]), int(pv["level_needed"]), int(pv["xp"]), int(pv["seconds"]), req]
		l.modulate = Color(1, 1, 1, 1) if bool(pv["ok"]) else Color(1, 1, 1, 0.55)
		row.add_child(l)
		var b := Button.new()
		b.text = "Craft"
		b.disabled = not bool(pv["ok"])
		var rid := id
		b.pressed.connect(func() -> void:
			var r := craft(rid, "%s-%s-%d" % [kind.replace(" ", "_"), rid, Time.get_ticks_usec()], 1, kind)
			_status.text = ("Made %s · +%d %s XP" % [", ".join(outs), int(r.get("xp", 0)), str(pv["skill_name"])]) if bool(r.get("ok", false)) else "Not crafted: %s" % str(r.get("reason", ""))
			_fill())
		row.add_child(b)
		_list.add_child(row)
	if shown == 0:
		_status.text = "No recipes here for your level yet."
