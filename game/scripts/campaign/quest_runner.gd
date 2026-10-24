extends Node
## QuestRunner (build-1-40 B1, 2026-10-20, PROVISIONAL). Autoload "QuestRunner", registered right after Campaign.
## Runs the typed stage scripts (res://data/campaign/stage_scripts_main.json and stage_scripts_side.json, schema in
## data/campaign/STAGE-SCHEMA.md) for every objective type: talk, goto, kill, collect, gather, craft, deliver, interact,
## escort, survive, dungeon, rest and choose. It keeps no state of its own: quest progress lives in the Campaign
## state section "quests" (and pending equipment choices in "equipment_choices"), and every change goes through
## Campaign.submit, so a checkpoint load rolls it back with the rest of the story.
##
## Other systems report what happened with one call:
##   QuestRunner.notify("kill", {"creature": "CR001", "actor_id": "ambush-3"})
##   QuestRunner.notify("talk", {"npc": "NPC251", "role": "ROLE_PARENT_A"})
##   QuestRunner.notify("choose", {"option": "letter", "target": "OPEN_KEEPSAKE_SHELF"})
## data keys read as ids: target, npc, role, site, marker, creature, humanoid, item, object, recipe, actor, room,
## dungeon, encounter; plus count (collect/gather/craft/deliver), actor_id (kill: one count per individual), option
## (choose) and event_id (optional: a repeated event id never counts twice). goto is also polled from the player's
## position against terrain_fit survey positions.
##
## A record whose objective is met completes in ONE Campaign batch (one revision, one critical save): its flags, its
## grant under receipt character:run:<record id> (class XP, copper, items, the opening loadout, general-skill XP, the
## completion_level_floor_N top-up, the side formula and three local common materials), a pending equipment choice,
## the quest's next step and (main story) the next active_beat. A repeat grants nothing.
## Main quests (MQxx) are active as soon as their first record's requirements hold; side quests (Sxx, QRIDE01) are
## offered (talking to the giver, or offer()), accepted, tracked and may be abandoned (earlier evidence is kept).
## build-1-40 C2 (PROVISIONAL): a main quest whose offer flag "<id in lower case>_offered" is set (the opening director
## sets mq03_offered at OPEN17) is "offered" until the player accepts it from its giver (the dialogue runner's offer,
## or accept()); it is never abandoned. Without that flag a main quest is active as soon as its gate holds (as before).
## The tracked quests feed the HUD quest tracker (UiState.set_quests) while an adventure is entered.

signal quest_offered(quest_id: String)
signal quest_accepted(quest_id: String)
signal quest_abandoned(quest_id: String)
signal record_progress(record_id: String, cur: int, need: int)
signal record_completed(record_id: String, result: Dictionary)
signal quest_completed(quest_id: String)
signal tracker_changed(list: Array)

const QuestText := preload("res://scripts/campaign/quest_text.gd")
const MAIN_PATH := "res://data/campaign/stage_scripts_main.json"
const SIDE_PATH := "res://data/campaign/stage_scripts_side.json"
const CANON_MAIN := "res://data/canon/main_quests.json"
const CANON_SIDE := "res://data/canon/side_quests.json"
const CANON_RIDING := "res://data/canon/riding_quests.json"
const CANON_MATERIALS := "res://data/canon/material_acquisition.json"
const CANON_POOLS := "res://data/canon/opening_reward_pools.json"
const CANON_SITES := "res://data/canon/terrain_fit.json"
## build-1-40 C0: MK_* / OBJ_* marker positions when no spawned object is live (made by gen_placements.py, B3).
const PLACEMENTS := "res://data/campaign/placements.json"
const ITEMS_CAMPAIGN := "res://data/campaign/catalog/items_campaign.json"
const SECTION := "quests"
const EQUIP_SECTION := "equipment_choices"
const EVENT_TYPES: Array[String] = ["talk", "goto", "kill", "collect", "gather", "craft", "deliver", "interact", "escort",
	"survive", "dungeon", "rest", "choose"]
const ID_KEYS: Array[String] = ["target", "npc", "role", "site", "marker", "creature", "humanoid", "item", "object", "recipe",
	"actor", "room", "dungeon", "encounter"]
const FLOOR_PREFIX := "completion_level_floor_"
## build-1-40 C2: the flag that puts a main quest in the offer state ("mq03" + this).
const MAIN_OFFER_SUFFIX := "_offered"
const SIDE_XP_SHARE := 0.18
const SIDE_MATERIAL_COUNT := 3
## PROVISIONAL: which gathered family counts as "the local common material" first (canon gives no item id).
const COMMON_FAMILIES: Array[String] = ["M_FORAGING_", "M_WOODCUTTING_", "M_MINING_", "M_FISHING_"]
const POLL_S := 0.5

## record id -> stage-script record
var records: Dictionary = {}
## quest id -> {"id", "kind" (main|side), "title", "records" [ids in order], "giver", "region", "min_level", "urgency"}
var quests: Dictionary = {}
## main quests in file order, then the others
var quest_order: Array[String] = []
## every MQ record in story order (active_beat follows it)
var main_beats: Array[String] = []
var load_errors: Array[String] = []
var last_error: String = ""
## items a grant named but Inventory does not know (left out so the story never blocks; listed here)
var skipped_items: Array[String] = []

var _sites: Dictionary = {}
var _sites_loaded: bool = false
var _markers: Dictionary = {}          ## MK_* / OBJ_* id -> Vector3 (placements.json, read once)
var _sites_loaded_markers: bool = false
var _materials: Array = []
var _pools: Dictionary = {}
var _starter_kits: Dictionary = {}
var _band_items: Array[String] = []
var _poll_t: float = 0.0
var _seq: int = 0
var _pushed: bool = false


func _ready() -> void:
	load_data()
	var camp := _camp()
	if camp:
		camp.call("register_state_section", SECTION, {})
		camp.call("register_state_section", EQUIP_SECTION, {})
		camp.connect("profile_entered", func(_n: String) -> void: _push_feed.call_deferred(true))
		camp.connect("profile_left", func(_n: String) -> void: _push_feed.call_deferred(true))
		camp.connect("state_changed", func(_r: int) -> void: _push_feed(false))


func _process(delta: float) -> void:
	_poll_t += delta
	if _poll_t < POLL_S:
		return
	_poll_t = 0.0
	if _active():
		_poll_goto()
	_push_feed(false)


# --- data ---------------------------------------------------------------------------------------------------------

## (Re)reads both stage-script files and the canon quest names. Safe to call again.
func load_data() -> void:
	records.clear()
	quests.clear()
	quest_order.clear()
	main_beats.clear()
	load_errors.clear()
	var canon := {}
	for row: Variant in _rows(CANON_MAIN) + _rows(CANON_SIDE) + _rows(CANON_RIDING):
		var d: Dictionary = row
		canon[str(d.get("id", ""))] = d
	var later: Array[String] = []
	for path: String in [MAIN_PATH, SIDE_PATH]:
		for row: Variant in _rows(path, "records"):
			var r: Dictionary = row
			var rid := str(r.get("id", ""))
			var q := str(r.get("quest", ""))
			if rid == "" or q == "" or records.has(rid) or not (r.get("objective") is Dictionary):
				load_errors.append("%s: bad or repeated record %s" % [path.get_file(), rid])
				continue
			records[rid] = r
			if not quests.has(q):
				var c: Dictionary = canon.get(q, {})
				var main := q.begins_with("MQ")
				quests[q] = {"id": q, "kind": "main" if main else "side", "title": str(c.get("name", q)), "records": [],
					"giver": str(r.get("giver", "")), "region": str(c.get("region", "")), "min_level": int(c.get("minimum_overall_level", 0)),
					"urgency": str(r.get("urgency", ""))}
				if main:
					quest_order.append(q)
				else:
					later.append(q)
			(quests[q]["records"] as Array).append(rid)
			if q.begins_with("MQ"):
				main_beats.append(rid)
	quest_order.append_array(later)
	for q: String in quests.keys():
		(quests[q]["records"] as Array).sort_custom(func(a: String, b: String) -> bool:
			return int((records[a] as Dictionary).get("order", 0)) < int((records[b] as Dictionary).get("order", 0)))


func _rows(path: String, key: String = "") -> Array:
	if not FileAccess.file_exists(path):
		load_errors.append("missing " + path)
		return []
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if d is Array:
		return d
	if d is Dictionary:
		var dd: Dictionary = d
		for k: String in ([key] if key != "" else ["records", "items", "rows"]):
			if dd.get(k) is Array:
				return dd[k]
	load_errors.append("unreadable " + path)
	return []


# --- status -------------------------------------------------------------------------------------------------------

func _camp() -> Node:
	return get_node_or_null(^"/root/Campaign")


func _active() -> bool:
	var c := _camp()
	return c != null and bool(c.call("is_active"))


func _flag(id: String) -> bool:
	var c := _camp()
	return c != null and bool(c.call("flag", id))


func _level() -> int:
	var c := _camp()
	return int(c.call("level_of_class")) if c else 1


## The stored progress of a quest with every field present (a main quest with no entry yet is at step 0).
func entry(quest_id: String) -> Dictionary:
	var c := _camp()
	var sec: Dictionary = c.call("section", SECTION) if c else {}
	var e: Dictionary = (sec.get(quest_id) as Dictionary).duplicate(true) if sec.get(quest_id) is Dictionary else {}
	var main := str((quests.get(quest_id, {}) as Dictionary).get("kind", "")) == "main"
	return {"status": str(e.get("status", "")), "step": int(e.get("step", 0)), "count": int(e.get("count", 0)),
		"done": (e.get("done") as Array).duplicate() if e.get("done") is Array else [], "tracked": bool(e.get("tracked", main))}


## True when every requirement of a record holds (flags and class_level>=N tokens).
func requires_ok(record_id: String) -> bool:
	var r: Dictionary = records.get(record_id, {})
	for t: Variant in r.get("requires", []):
		var tok := str(t)
		if tok.begins_with("class_level>="):
			if _level() < int(tok.substr(13)):
				return false
		elif not _flag(tok):
			return false
	return true


## The quest's own gate: its first record's requirements and the canon minimum overall level.
func gate_ok(quest_id: String) -> bool:
	var meta: Dictionary = quests.get(quest_id, {})
	var list: Array = meta.get("records", [])
	if list.is_empty():
		return false
	if _level() < int(meta.get("min_level", 0)):
		return false
	return requires_ok(str(list[0]))


## True when a main quest waits for the player's acceptance (its offer flag is set; build-1-40 C2).
func main_offer_pending(quest_id: String) -> bool:
	return _flag(quest_id.to_lower() + MAIN_OFFER_SUFFIX)


## locked | available | offered | active | abandoned | complete (main quests are never abandoned; they are offered
## only while their offer flag is set and they are not accepted yet, build-1-40 C2).
func quest_status(quest_id: String) -> String:
	if not quests.has(quest_id):
		return ""
	var e := entry(quest_id)
	var s := str(e["status"])
	if s == "complete":
		return "complete"
	if str(quests[quest_id]["kind"]) == "main":
		if not gate_ok(quest_id):
			return "locked"
		return "offered" if s != "active" and main_offer_pending(quest_id) else "active"
	if s == "active" or s == "offered":
		return s
	if not gate_ok(quest_id):
		return "locked"
	return "abandoned" if s == "abandoned" else "available"


## The record the quest is on ("" when the quest is not active or finished).
func current_record(quest_id: String) -> String:
	if quest_status(quest_id) != "active":
		return ""
	var list: Array = quests[quest_id]["records"]
	var step := int(entry(quest_id)["step"])
	return str(list[step]) if step >= 0 and step < list.size() else ""


## Every record that can take progress now (its quest is active and its requirements hold).
func active_records() -> Array[String]:
	var out: Array[String] = []
	if not _active():
		return out
	for q: String in quest_order:
		var rid := current_record(q)
		if rid != "" and requires_ok(rid):
			out.append(rid)
	return out


## The main-story record the campaign is on (Campaign.state.active_beat).
func active_beat() -> String:
	var c := _camp()
	return str((c.get("state") as Dictionary).get("active_beat", "")) if c and _active() else ""


## True while an active main record is a continuous rescue or battle (optional invitations wait).
func offers_suppressed() -> bool:
	for rid: String in active_records():
		var r: Dictionary = records[rid]
		if str(quests[str(r["quest"])]["kind"]) == "main" and str(r.get("urgency", "")).begins_with("continuous"):
			return true
	return false


## Quests a giver can offer now: side quests that are available (or abandoned), and main quests waiting in the offer
## state (build-1-40 C2: the dialogue runner shows their offer; accepting makes them active).
func available_quests() -> Array[String]:
	var out: Array[String] = []
	for q: String in quest_order:
		var s := quest_status(q)
		# an offered side quest stays on offer until accepted: a talk event with its giver (another quest's step) marks
		# it offered, and leaving it out here meant the giver never offered it again (soft lock, fixed 2026-10-23)
		if s == "available" or s == "abandoned" or s == "offered":
			out.append(q)
	return out


# --- offer, accept, track, abandon ---------------------------------------------------------------------------------

func offer(quest_id: String) -> bool:
	var s := quest_status(quest_id)
	if (s != "available" and s != "abandoned") or offers_suppressed():
		return false
	var e := entry(quest_id)
	e["status"] = "offered"
	if _set_entry(quest_id, e, "offer"):
		quest_offered.emit(quest_id)
		return true
	return false


func accept(quest_id: String) -> bool:
	var s := quest_status(quest_id)
	if s != "available" and s != "offered" and s != "abandoned":
		return false
	var e := entry(quest_id)
	e["status"] = "active"
	e["tracked"] = true
	if _set_entry(quest_id, e, "accept"):
		quest_accepted.emit(quest_id)
		return true
	return false


## Side quests only. The step reached is kept (earlier evidence is never lost); the open count resets.
func abandon(quest_id: String) -> bool:
	var s := quest_status(quest_id)
	if str((quests.get(quest_id, {}) as Dictionary).get("kind", "")) != "side" or (s != "active" and s != "offered"):
		return false
	var e := entry(quest_id)
	e["status"] = "abandoned"
	e["tracked"] = false
	e["count"] = 0
	e["done"] = []
	if _set_entry(quest_id, e, "abandon"):
		quest_abandoned.emit(quest_id)
		return true
	return false


func track(quest_id: String, on: bool = true) -> bool:
	if quest_status(quest_id) != "active":
		return false
	var e := entry(quest_id)
	if str(quests[quest_id]["kind"]) == "main" and str(e["status"]) == "":
		e["status"] = "active"
	e["tracked"] = on
	return _set_entry(quest_id, e, "track")


func is_tracked(quest_id: String) -> bool:
	return bool(entry(quest_id)["tracked"])


func _set_entry(quest_id: String, e: Dictionary, why: String) -> bool:
	var c := _camp()
	if c == null or not _active():
		return false
	_seq += 1
	var r: Dictionary = c.call("submit", "quest:%s:%s:%d:%d" % [quest_id, why, int(c.call("revision")), _seq], -1,
		{"type": "set", "section": SECTION, "key": quest_id, "value": e, "save": false})
	if not bool(r.get("ok", false)):
		last_error = str(r.get("reason", "refused"))
		return false
	_push_feed(false)
	return true


# --- events --------------------------------------------------------------------------------------------------------

## Reports one thing that happened in the world. Returns the record ids it moved on (empty when nothing matched).
func notify(event_type: String, data: Dictionary = {}) -> Array[String]:
	var moved: Array[String] = []
	if not _active():
		return moved
	if not EVENT_TYPES.has(event_type):
		last_error = "unknown event type " + event_type
		return moved
	var ids := _ids(data)
	if event_type == "talk":
		for q: String in available_quests():
			if ids.has(str(quests[q]["giver"])) and quest_status(q) != "offered":
				offer(q)
	for rid: String in active_records():
		var r: Dictionary = records[rid]
		var ob: Dictionary = r["objective"]
		if str(ob.get("type", "")) != event_type:
			continue
		var m := _match(r, ids, data)
		if not bool(m["ok"]):
			continue
		if _progress(rid, m, data):
			moved.append(rid)
	return moved


func _ids(data: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for k: String in ID_KEYS:
		var v: Variant = data.get(k)
		if v is String or v is StringName:
			if str(v) != "":
				out.append(str(v))
		elif v is Array:
			for x: Variant in v:
				out.append(str(x))
	return out


## Does an event satisfy this record's objective? {"ok", "key" (distinct id or ""), "amount", "distinct"}.
func _match(r: Dictionary, ids: Array[String], data: Dictionary) -> Dictionary:
	var ob: Dictionary = r["objective"]
	var typ := str(ob.get("type", ""))
	var targets: Array = ob.get("targets", [])
	var site := str(ob.get("site_id", ""))
	var hit := ""
	# prefer a target this record has not counted yet: one event naming several targets (a hand-over of the cargo
	# and its proof) then advances a distinct-count objective instead of repeating the first target
	var done: Array = (entry(str(r.get("quest", ""))) as Dictionary).get("done", [])
	for t: Variant in targets:
		if ids.has(str(t)) and (hit == "" or (done.has(hit) and not done.has(str(t)))):
			hit = str(t)
	var amount := maxi(int(data.get("count", 1)), 1)
	var no := {"ok": false}
	match typ:
		"goto":
			if hit == "" and not ids.has(site):
				return no
			return {"ok": true, "key": "", "amount": 1, "distinct": false}
		"escort":
			if hit == "" or (site != "" and str(data.get("site", "")) != site):
				return no
			return {"ok": true, "key": "", "amount": 1, "distinct": false}
		"survive":
			var enc := str(r.get("encounter_ref", "")) if r.get("encounter_ref") != null else ""
			if hit == "" and not (enc != "" and ids.has(enc)) and not ids.has(site):
				return no
			return {"ok": true, "key": "", "amount": 1, "distinct": false}
		"choose":
			var opts: Array = ob.get("options", [])
			if not opts.has(str(data.get("option", ""))):
				return no
			if hit == "" and not targets.is_empty() and not ids.is_empty():
				return no
			return {"ok": true, "key": "", "amount": 1, "distinct": false}
		"kill":
			if hit == "" and not targets.is_empty():
				return no
			var who := str(data.get("actor_id", ""))
			return {"ok": true, "key": who, "amount": 1, "distinct": who != ""}
		"talk", "interact", "dungeon", "rest":
			if hit == "" and not targets.is_empty():
				return no
			if hit == "" and typ == "dungeon" and not ids.has(site):
				return no
			return {"ok": true, "key": hit, "amount": 1, "distinct": hit != ""}
		"deliver":
			if hit == "" and not targets.is_empty():
				return no
			var to: Variant = r.get("turn_in")
			var handed: Array[String] = [str(data.get("npc", "")), str(data.get("role", ""))]
			var many: Array = r.get("deliver_to", [])
			if not many.is_empty():   # one hand-over to each of several recipients (S24_2: each worker at their workspace)
				var who := str(data.get("npc", ""))
				if not many.has(who):
					return no
				return {"ok": true, "key": who, "amount": 1, "distinct": true}
			if to != null and str(to) != "" and not handed.has(str(to)):
				return no
			return {"ok": true, "key": hit, "amount": amount, "distinct": targets.size() > 1}
		"collect":
			if hit == "" and not targets.is_empty():
				return no
			return {"ok": true, "key": hit, "amount": amount, "distinct": targets.size() > 1}
		"gather", "craft":
			if hit == "" and not targets.is_empty():
				return no
			return {"ok": true, "key": "", "amount": amount, "distinct": false}
	return no


func _progress(rid: String, m: Dictionary, data: Dictionary) -> bool:
	var r: Dictionary = records[rid]
	var q := str(r["quest"])
	var need := maxi(int((r["objective"] as Dictionary).get("count", 1)), 1)
	var e := entry(q)
	var done: Array = e["done"]
	if bool(m["distinct"]):
		if done.has(str(m["key"])):
			return false
		done.append(str(m["key"]))
		e["count"] = int(e["count"]) + 1
	else:
		e["count"] = int(e["count"]) + int(m["amount"])
	if str(e["status"]) == "":
		e["status"] = "active"
	if int(e["count"]) >= need:
		return complete_record(rid, data, e)
	var c := _camp()
	_seq += 1
	var req := ("event:%s:%s" % [str(data["event_id"]), rid]) if data.has("event_id") else "qp:%s:%d:%d" % [rid, int(c.call("revision")), _seq]
	var res: Dictionary = c.call("submit", req, -1, {"type": "set", "section": SECTION, "key": q, "value": e, "save": false})
	if not bool(res.get("ok", false)) or bool(res.get("duplicate", false)):
		last_error = str(res.get("reason", "duplicate event"))
		return false
	record_progress.emit(rid, int(e["count"]), need)
	_push_feed(false)
	return true


## Completes a record now (its objective is met): flags, grant, next step and beat in one batch with a critical save.
## Normally reached through notify; a fast-forward (tests, the E1 acceptance runner) may call it directly. The record
## must be the quest's current one. Returns true when it completed (false for a repeat or a refusal).
func complete_record(rid: String, data: Dictionary = {}, progress: Dictionary = {}) -> bool:
	var c := _camp()
	if c == null or not _active() or not records.has(rid):
		return false
	var r: Dictionary = records[rid]
	var q := str(r["quest"])
	if current_record(q) != rid or not requires_ok(rid):
		last_error = "%s is not the current record of %s" % [rid, q]
		return false
	var meta: Dictionary = quests[q]
	var list: Array = meta["records"]
	var e := progress.duplicate(true) if not progress.is_empty() else entry(q)
	var step := list.find(rid) + 1
	var finished := step >= list.size()
	e["step"] = step
	e["count"] = 0
	e["done"] = []
	e["status"] = "complete" if finished else "active"
	if finished:
		e["tracked"] = false
	var cmds: Array = [{"type": "set", "section": SECTION, "key": q, "value": e}]
	var ob: Dictionary = r["objective"]
	var option := str(data.get("option", "")) if str(ob.get("type", "")) == "choose" else ""
	if option != "":
		cmds.append({"type": "choice", "key": rid, "value": option})
	var g: Dictionary = r.get("grants", {})
	var floor_level := 0
	var flags: Array[String] = []
	for f: Variant in g.get("flags", []):
		if str(f).begins_with(FLOOR_PREFIX):
			floor_level = int(str(f).substr(FLOOR_PREFIX.length()))
		else:
			flags.append(str(f))
	if finished and not flags.has(q + "_complete"):
		flags.append(q + "_complete")
	for f: String in flags:
		cmds.append({"type": "flag", "flag": f})
	var receipt := str(c.call("receipt_key", rid))
	cmds.append(_grant_command(rid, receipt, option, floor_level))
	var eq: Variant = g.get("equipment_choice")
	if eq is Dictionary:
		cmds.append({"type": "set", "section": EQUIP_SECTION, "key": receipt, "value": _equipment_choice(rid, eq as Dictionary)})
	if str(meta["kind"]) == "main":
		cmds.append({"type": "beat", "beat": next_beat(rid) if next_beat(rid) != "" else "CAMPAIGN_DONE"})
	var res: Dictionary = c.call("submit", "quest:%s:complete" % rid, -1, {"type": "batch", "commands": cmds, "save": true})
	if not bool(res.get("ok", false)) or bool(res.get("duplicate", false)):
		last_error = str(res.get("reason", "duplicate"))
		return false
	record_completed.emit(rid, res)
	if finished:
		quest_completed.emit(q)
	_push_feed(false)
	return true


## The main record after `rid` in story order ("" after the last).
func next_beat(rid: String) -> String:
	var i := main_beats.find(rid)
	return main_beats[i + 1] if i >= 0 and i + 1 < main_beats.size() else ""


# --- rewards -------------------------------------------------------------------------------------------------------

## Canon side formula: round((180 + 35L + 4L^2) * 0.18) class XP at completion level L.
static func side_class_xp(level: int) -> int:
	return roundi(float(180 + 35 * level + 4 * level * level) * SIDE_XP_SHARE)


## Canon side formula: (15 + 2L) silver = (15 + 2L) * 100 copper.
static func side_copper(level: int) -> int:
	return (15 + 2 * level) * 100


func _amount(v: Variant, level: int) -> int:
	if v is String:
		var s := str(v)
		if s == "formula:side_class_xp":
			return side_class_xp(level)
		if s == "formula:side_copper":
			return side_copper(level)
		return 0
	if v is int or v is float:
		return maxi(int(v), 0)
	return 0


func _grant_command(rid: String, receipt: String, option: String, floor_level: int) -> Dictionary:
	var r: Dictionary = records[rid]
	var g: Dictionary = r.get("grants", {})
	var level := _level()
	var items: Array = []
	for it: Variant in g.get("items", []):
		var d: Dictionary = it
		if not _when_ok(str(d.get("when", "")), option):
			continue
		var st := {"choice": option} if option != "" else {}
		items.append({"id": str(d.get("id", "")), "count": maxi(int(d.get("qty", d.get("count", 1))), 1), "state": st})
	var lo := str(g.get("loadout", ""))
	if lo != "":
		items.append_array(loadout_items(lo))
	var formula := g.get("class_xp") is String and str(g.get("class_xp")).begins_with("formula:side")
	if formula:
		var mat := local_common_material(str(r["quest"]), level)
		if mat != "":
			items.append({"id": mat, "count": SIDE_MATERIAL_COUNT, "state": {}})
	var gx: Array = []
	for s: Variant in g.get("skill_xp", []):
		var sd: Dictionary = s
		gx.append({"skill": str(sd.get("skill", "")), "xp": int(sd.get("xp", 0))})
	return {"type": "grant", "receipt": receipt, "class_xp": _amount(g.get("class_xp", 0), level),
		"copper": _amount(g.get("copper", 0), level), "items": _known(items), "general_xp": gx, "floor_level": floor_level}


## "choice!=none" / "choice==letter" against the option chosen on this record ("" = always).
func _when_ok(cond: String, option: String) -> bool:
	if cond == "":
		return true
	if cond.begins_with("choice!="):
		return option != "" and option != cond.substr(8)
	if cond.begins_with("choice=="):
		return option == cond.substr(8)
	return false


## Only items Inventory knows (an unknown id would refuse the whole batch and block the story).
func _known(items: Array) -> Array:
	var inv := get_node_or_null(^"/root/Inventory")
	var out: Array = []
	for it: Variant in items:
		var d: Dictionary = it
		if inv and (inv.call("item", str(d["id"])) as Dictionary).is_empty():
			if not skipped_items.has(str(d["id"])):
				skipped_items.append(str(d["id"]))
			continue
		out.append(d)
	return out


## The class starter kit for a loadout template ("OPEN_LOADOUT_{class}"): items_campaign.opening.starter_kits.
func loadout_items(template: String) -> Array:
	_load_items_catalog()
	var c := _camp()
	var cls := str((c.get("state") as Dictionary).get("class_id", "CL01")) if c else "CL01"
	var key := template.replace("{class}", cls).trim_prefix("OPEN_LOADOUT_")
	var kit: Dictionary = _starter_kits.get(key, {})
	var out: Array = []
	for part: String in ["gear", "common"]:
		for it: Variant in kit.get(part, []):
			var d: Dictionary = it
			out.append({"id": str(d.get("id", "")), "count": maxi(int(d.get("count", 1)), 1),
				"state": (d.get("state") as Dictionary).duplicate(true) if d.get("state") is Dictionary else {}})
	return out


## PROVISIONAL: "three units of the current local common material" (canon gives no item id): the lowest-tier gathered
## material sourced in the quest's canon region (material_acquisition), foraging, woodcutting, mining, fishing first;
## without a regional source, foraging of the level band (equip bands 1-10, 11-20, ... capped at 5).
func local_common_material(quest_id: String, level: int) -> String:
	if _materials.is_empty():
		_materials = _rows(CANON_MATERIALS)
	var region := str((quests.get(quest_id, {}) as Dictionary).get("region", ""))
	var best := ""
	var best_rank := 1 << 30
	for row: Variant in _materials:
		var d: Dictionary = row
		if str(d.get("region", "")) != region:
			continue
		var id := str(d.get("item", ""))
		var fam := COMMON_FAMILIES.size()
		for i: int in COMMON_FAMILIES.size():
			if id.begins_with(COMMON_FAMILIES[i]):
				fam = i
				break
		var rank := int(d.get("tier", 9)) * 100 + fam
		if rank < best_rank or (rank == best_rank and id < best):
			best_rank = rank
			best = id
	var inv := get_node_or_null(^"/root/Inventory")
	if best == "" or (inv and (inv.call("item", best) as Dictionary).is_empty()):
		best = "M_FORAGING_%02d" % clampi(int(floor(float(maxi(level, 1) - 1) / 10.0)) + 1, 1, 5)
	return best


func _equipment_choice(rid: String, eq: Dictionary) -> Dictionary:
	_load_items_catalog()
	var c := _camp()
	var cls := str((c.get("state") as Dictionary).get("class_id", "CL01")) if c else "CL01"
	var pool := str(eq.get("pool", "")).replace("{class}", cls)
	var ids: Array[String] = []
	if pool.begins_with("EQUIP_BAND:"):
		var pre := pool.substr(11) + "_"
		for id: String in _band_items:
			if id.begins_with(pre):
				ids.append(id)
	else:
		if _pools.is_empty():
			for row: Variant in _rows(CANON_POOLS):
				_pools[str((row as Dictionary).get("id", ""))] = row
		for id: Variant in (_pools.get(pool, {}) as Dictionary).get("item_ids", []):
			ids.append(str(id))
	return {"record": rid, "pool": pool, "rarity": str(eq.get("rarity", "")), "equip_level": int(eq.get("equip_level", 1)),
		"items": ids, "claimed": ""}


func _load_items_catalog() -> void:
	if not _starter_kits.is_empty() or not FileAccess.file_exists(ITEMS_CAMPAIGN):
		return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(ITEMS_CAMPAIGN))
	if not (d is Dictionary):
		return
	var dd: Dictionary = d
	_starter_kits = ((dd.get("opening", {}) as Dictionary).get("starter_kits", {}) as Dictionary).duplicate(true)
	for it: Variant in dd.get("items", []):
		var cat := str((it as Dictionary).get("category", ""))
		if cat == "gear" or cat == "weapons":
			_band_items.append(str((it as Dictionary).get("id", "")))


## Unclaimed equipment choices: receipt -> {"record", "pool", "rarity", "equip_level", "items", "claimed"}.
func pending_equipment() -> Dictionary:
	var c := _camp()
	var out := {}
	if c == null:
		return out
	var sec: Dictionary = c.call("section", EQUIP_SECTION)
	for k: String in sec.keys():
		if str((sec[k] as Dictionary).get("claimed", "")) == "":
			out[k] = (sec[k] as Dictionary).duplicate(true)
	return out


## Takes one item from a pending equipment choice (once; a full bag keeps it pending in Campaign.pending_rewards).
func claim_equipment(receipt: String, item_id: String) -> Dictionary:
	var c := _camp()
	if c == null or not _active():
		return {"ok": false, "reason": "no_campaign"}
	var sec: Dictionary = c.call("section", EQUIP_SECTION)
	if not (sec.get(receipt) is Dictionary):
		return {"ok": false, "reason": "no_such_choice"}
	var ch: Dictionary = (sec[receipt] as Dictionary).duplicate(true)
	if str(ch.get("claimed", "")) != "" or not (ch.get("items", []) as Array).has(item_id):
		return {"ok": false, "reason": "not_claimable"}
	ch["claimed"] = item_id
	var st := {"rarity": str(ch.get("rarity", "")), "equip_level": int(ch.get("equip_level", 1))}
	return c.call("submit", "equipment:%s" % receipt, -1, {"type": "batch", "save": true, "commands": [
		{"type": "set", "section": EQUIP_SECTION, "key": receipt, "value": ch},
		{"type": "grant", "receipt": receipt + ":equipment", "items": [{"id": item_id, "count": 1, "state": st}]}]})


# --- tracker and goto poll ----------------------------------------------------------------------------------------

## The HUD quest tracker feed: [{id, title, record, objectives: [{text, cur, max}]}], tracked active quests only.
func tracker() -> Array:
	var out: Array = []
	if not _active():
		return out
	for q: String in quest_order:
		var rid := current_record(q)
		if rid == "" and str(quests[q]["kind"]) == "main" and quest_status(q) == "offered":
			# build-1-40 C2: a main quest waiting for acceptance shows who offers it (no record, no pin)
			out.append({"id": q, "title": str(quests[q]["title"]), "record": "",
				"objectives": [{"text": "Offered: speak with %s" % _giver_name(q), "action": "Talk to %s to start this quest (press E beside them)" % _giver_name(q),
					"tip": "", "cur": 0, "max": 1}], "kind": "main", "giver": str(quests[q].get("giver", ""))})
			continue
		if rid == "" or not is_tracked(q):
			continue
		var r: Dictionary = records[rid]
		var need := maxi(int((r["objective"] as Dictionary).get("count", 1)), 1)
		var text := str(r.get("title", r.get("text", "")))
		if not requires_ok(rid):
			text += " (not yet)"
		# 2026-10-23 (Tyler: "more description, I have no idea what to do"): the plain instruction and the stage's
		# longer description go with the short title; the HUD adds where it is (direction and distance)
		var act := QuestText.action(r, entry(q)["done"], get_tree() if is_inside_tree() else null)
		var tip := str(r.get("text", ""))
		if tip.to_lower() == text.to_lower() or tip.to_lower() == act.to_lower():
			tip = ""
		out.append({"id": q, "title": str(quests[q]["title"]), "record": rid, "kind": str(quests[q].get("kind", "")),
			"objectives": [{"text": text, "action": act, "tip": tip, "cur": mini(int(entry(q)["count"]), need), "max": need}]})
	return out


## The giver's display name (the dialogue runner's canon names when it exists, else the id).
func _giver_name(quest_id: String) -> String:
	var g := str((quests.get(quest_id, {}) as Dictionary).get("giver", ""))
	var dr := get_node_or_null(^"/root/DialogueRunner")
	if dr and dr.has_method("speaker_name") and g != "":
		var n := str(dr.call("speaker_name", g))
		if n != "":
			return n
	return g if g != "" else "the quest giver"


## Replaces UiState.quests (the demo or an old list) with the campaign feed while an adventure is entered; clears it
## once when the adventure is left.
func _push_feed(force: bool) -> void:
	var ui := get_node_or_null(^"/root/UiState")
	if ui == null:
		return
	if not _active():
		if _pushed:
			_pushed = false
			ui.call("set_quests", [])
		return
	var feed := tracker()
	if force or not _pushed or (ui.get("quests") as Array) != feed:
		ui.call("set_quests", feed)
		_pushed = true
		tracker_changed.emit(feed)


## World position of a canon site or marker (terrain_fit survey_xyz, the finished floor when given); null if unknown.
func site_position(id: String) -> Variant:
	if not _sites_loaded:
		_sites_loaded = true
		for row: Variant in _rows(CANON_SITES, "records"):
			var d: Dictionary = row
			var p: Variant = d.get("survey_xyz")
			if p is Array and (p as Array).size() == 3 and (p as Array)[1] != null:
				var y := float((p as Array)[1])
				if d.get("proposed_finished_floor_y") != null:
					y = float(d["proposed_finished_floor_y"])
				_sites[str(d.get("id", ""))] = Vector3(float((p as Array)[0]), y, float((p as Array)[2]))
	if _sites.has(id):
		return _sites[id]
	if id.begins_with("MK_") or id.begins_with("OBJ_"):
		return _marker_position(id)
	return null


## build-1-40 C0: an MK_* / OBJ_* marker: the live spawned object (its settled spot), else its placements.json row.
func _marker_position(id: String) -> Variant:
	var scene: Node = get_tree().current_scene if is_inside_tree() else null
	var sp: Node = scene.get_node_or_null(^"CampaignNpcs") if scene else null
	if sp and sp.has_method("object_node"):
		var n := sp.call("object_node", id) as Node3D
		if n != null and n.is_inside_tree():
			return n.global_position
	if not _sites_loaded_markers:
		_sites_loaded_markers = true
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(PLACEMENTS)) if FileAccess.file_exists(PLACEMENTS) else null
		if v is Dictionary:
			for row: Variant in (v as Dictionary).get("objects", []):
				var p: Variant = (row as Dictionary).get("pos") if row is Dictionary else null
				if p is Array and (p as Array).size() == 3:
					_markers[str((row as Dictionary).get("id", ""))] = Vector3(float((p as Array)[0]), float((p as Array)[1]), float((p as Array)[2]))
	return _markers.get(id)


func _poll_goto() -> void:
	var p := get_tree().get_first_node_in_group(&"player") as Node3D
	if p == null:
		return
	for rid: String in active_records():
		var ob: Dictionary = (records[rid] as Dictionary)["objective"]
		if str(ob.get("type", "")) != "goto":
			continue
		var site := str(ob.get("site_id", ""))
		var targets: Array = ob.get("targets", [])
		var mark := str(targets[0]) if not targets.is_empty() else site
		var pos: Variant = site_position(mark)
		if pos == null:
			pos = site_position(site)
		if pos == null:
			continue
		var at: Vector3 = pos
		var radius := float(ob.get("radius_m", 8.0))
		var flat := Vector2(p.global_position.x - at.x, p.global_position.z - at.z).length()
		if flat <= radius and absf(p.global_position.y - at.y) <= maxf(radius, 6.0):
			notify("goto", {"site": site, "marker": mark})
