extends Node
## Campaign state (first-playable S1, 2026-10-29). Cut down from v4.3 scripts/campaign/campaign.gd: no autoloads, no
## roster/SaveManager, no TreeConstruction. A child node of the pilot scene; the single authority for story state.
##
## quests.campaign (canon 55:25, schema_version=1): run_id, character_uid, world_instance_id, revision,
## content_revision, active_beat, flags, choices, dialogue_cursors, encounter, cargo, wagon, receipts,
## pending_rewards, time_segment, cooldown_ready_utc_ms, recovery, checkpoint_site (plus class_id, origin and
## command_results, which v4.3 also kept).
## It owns two children: ClassProgress (class XP/level, canon tables) and Wallet (integer copper, pending rewards).
## The save document pairs quests.campaign with player.class and economy.wallet at ONE revision; a file whose sections
## disagree is refused and the verified backup (.bak) is used instead (55:25).
##
## submit(request_id, expected_revision, command) is the only way state changes (55:13): a repeat request id returns
## its stored result and grants nothing; a stale revision is refused; the change is staged on a copy, the grants are
## applied, the revision is bumped and a CRITICAL checkpoint is written at once (SafeFile write_atomic). Critical
## checkpoints never go through the 60 s autosave gap (55:9). A failed write keeps the change in memory, sets
## save_pending and is retried at the next save; nothing is granted twice.
## Receipts: key = character_id:campaign_run:<stage> (opening_build_rewards.receipt_key, 44:107); a receipt is paid
## once, ever. A fresh profile starts at level 1, 0 class XP and 0 copper (55:21).
##
## Commands: flag {flag, value=true} | choice {key, value} | beat {beat} | time {segment} | site {site}
##   | set {section in SETTABLE, key, value|null} | grant {receipt, class_xp?, copper?, items? [{id, count, state?}]}
##   | claim {receipt, item} (S2: turns a pending C equipment choice of that stage receipt into the chosen item of
##     its canon pool, opening_reward_pools.json; once; the item waits pending when the bag is full)
##   | batch {commands: [...]} (one revision, one write). "save": false skips the critical write.

signal state_changed(revision: int)
signal checkpoint_saved(reason: String, ok: bool)
signal command_applied(result: Dictionary)

const SafeFile := preload("res://scripts/core/safe_file.gd")
const ClassProgress := preload("res://scripts/core/class_progress.gd")
const Wallet := preload("res://scripts/core/wallet.gd")
const InventoryAdapter := preload("res://scripts/core/inventory_adapter.gd")
const SCHEMA_VERSION := 1
const SAVE_SCHEMA := 1
const CONTENT_REVISION := "first-playable-v5-s1"
const REWARDS := "res://data/campaign/opening_build_rewards.json"
const POOLS := "res://data/campaign/opening_reward_pools.json"
const ROOT_DIR := "user://campaign/"
const SAVE_FILE := "checkpoint.json"
const DEFAULT_PROFILE := "first_playable"   ## PROVISIONAL: one profile until a profile picker exists
const START_BEAT := "OPEN01"
const START_SITE := "SITE_OPEN_HOME"
const START_TIME := "home_morning"
const AUTOSAVE_MIN_GAP_MS := 60000
const COMMAND_RESULTS_MAX := 500
const SETTABLE: Array[String] = ["encounter", "cargo", "wagon", "recovery", "cooldown_ready_utc_ms", "dialogue_cursors"]
const DICT_FIELDS: Array[String] = ["flags", "choices", "dialogue_cursors", "encounter", "cargo", "wagon", "receipts",
	"pending_rewards", "cooldown_ready_utc_ms", "recovery", "command_results"]
const STRING_FIELDS: Array[String] = ["run_id", "character_uid", "world_instance_id", "content_revision", "active_beat",
	"time_segment", "checkpoint_site", "class_id", "origin"]

var state: Dictionary = {}
var profile: String = ""
var root_dir: String = ROOT_DIR
var class_progress: Node = null
var wallet: Node = null
var inventory = null            ## InventoryAdapter
var save_pending: bool = false
var checkpoints_written: int = 0
var last_error: String = ""
var last_load_from: String = ""   ## "main" | "bak" | "" (fresh)
var _last_autosave_ms: int = -AUTOSAVE_MIN_GAP_MS
var _rewards: Dictionary = {}     ## stage -> opening_build_rewards row
var _pools: Dictionary = {}       ## "stage:class_id" -> Array of item ids (opening_reward_pools)


func _init() -> void:
	name = "CampaignState"
	class_progress = ClassProgress.new()
	add_child(class_progress)
	wallet = Wallet.new()
	add_child(wallet)
	inventory = InventoryAdapter.new()
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(REWARDS)) == OK:
		for r: Variant in j.data:
			_rewards[str((r as Dictionary)["stage"])] = r
	var jp := JSON.new()
	if jp.parse(FileAccess.get_file_as_string(POOLS)) == OK:
		for r: Variant in jp.data:
			_pools["%s:%s" % [str(r.stage), str(r.class_id)]] = (r.item_ids as Array).duplicate()


## Pilot hook: attach the gathering inventory and open (or start) the default profile. Writes nothing until the
## first submit.
func setup(pilot: Node = null) -> void:
	if pilot != null and pilot.get("starter_resources") != null:
		inventory = InventoryAdapter.new(pilot.get("starter_resources"))
	open_profile(DEFAULT_PROFILE)


# --- status -------------------------------------------------------------------------------------------------------

func revision() -> int:
	return int(state.get("revision", -1))


func character_uid() -> String:
	return str(state.get("character_uid", ""))


func run_id() -> String:
	return str(state.get("run_id", ""))


func receipt_key(stage: String) -> String:
	return "%s:%s:%s" % [character_uid(), run_id(), stage]


func has_receipt(key: String) -> bool:
	return (state.get("receipts", {}) as Dictionary).has(key)


func flag(id: String) -> bool:
	return bool((state.get("flags", {}) as Dictionary).get(id, false))


func save_path() -> String:
	return root_dir.path_join(profile).path_join(SAVE_FILE)


# --- profiles -----------------------------------------------------------------------------------------------------

static func _uuid() -> String:
	var b := Crypto.new().generate_random_bytes(16)
	return b.hex_encode()


func new_state(uid: String, rid: String, origin: String, class_id: String) -> Dictionary:
	return {"schema_version": SCHEMA_VERSION, "run_id": rid, "character_uid": uid, "world_instance_id": "solo-" + rid,
		"revision": 0, "content_revision": CONTENT_REVISION, "active_beat": START_BEAT, "flags": {}, "choices": {},
		"dialogue_cursors": {}, "encounter": {}, "cargo": {}, "wagon": {}, "receipts": {}, "pending_rewards": {},
		"time_segment": START_TIME, "cooldown_ready_utc_ms": {}, "recovery": {}, "checkpoint_site": START_SITE,
		"class_id": class_id, "origin": origin, "command_results": {}}


## Opens a profile: its newest verified checkpoint (main, else .bak), or a fresh level-1 state when it has none.
## Returns {"ok", "from": "main"|"bak"|"fresh"}.
func open_profile(profile_name: String, origin: String = "", class_id: String = ClassProgress.DEFAULT_CLASS) -> Dictionary:
	profile = profile_name
	var got := SafeFile.read_text(save_path(), _usable)
	if str(got.from) != "":
		_apply_document(SafeFile.parse_json(str(got.text)))
		last_load_from = str(got.from)
		return {"ok": true, "from": last_load_from}
	start_fresh(origin, class_id)
	last_load_from = ""
	return {"ok": true, "from": "fresh"}


## A new run: level 1, 0 XP, 0 copper, beat OPEN01 (55:21). Nothing is written until the first submit.
func start_fresh(origin: String = "", class_id: String = ClassProgress.DEFAULT_CLASS) -> void:
	state = new_state("char-" + _uuid().substr(0, 12), _uuid(), origin, class_id)
	class_progress.from_dict({"class_id": class_id})
	wallet.from_dict({}, {})
	save_pending = false
	state_changed.emit(revision())


# --- save document ------------------------------------------------------------------------------------------------

func document() -> Dictionary:
	var s := state.duplicate(true)
	s["pending_rewards"] = wallet.pending.duplicate(true)
	var r := revision()
	return {"save_schema": SAVE_SCHEMA, "revision": r, "saved_unix": Time.get_unix_time_from_system(),
		"quests": {"campaign": s},
		"player": {"campaign_revision": r, "class": class_progress.to_dict()},
		"economy": {"campaign_revision": r, "wallet": wallet.to_dict()}}


## The check SafeFile uses: valid JSON, our schemas, and every section at the same revision (no mixed revision).
func _usable(text: String) -> bool:
	var d: Variant = SafeFile.parse_json(text)
	if not (d is Dictionary):
		return false
	var doc: Dictionary = d
	if int(doc.get("save_schema", -1)) != SAVE_SCHEMA:
		return false
	var q: Variant = doc.get("quests", {})
	if not (q is Dictionary) or not ((q as Dictionary).get("campaign") is Dictionary):
		return false
	var c: Dictionary = (q as Dictionary)["campaign"]
	if int(c.get("schema_version", -1)) != SCHEMA_VERSION or str(c.get("run_id", "")) == "" or str(c.get("character_uid", "")) == "":
		return false
	var r := int(c.get("revision", -1))
	for sec: String in ["player", "economy"]:
		var s: Variant = doc.get(sec)
		if not (s is Dictionary) or int((s as Dictionary).get("campaign_revision", -2)) != r:
			return false
	return int(doc.get("revision", -3)) == r


func _apply_document(doc: Dictionary) -> void:
	state = _normalise((doc["quests"] as Dictionary)["campaign"])
	class_progress.from_dict((doc["player"] as Dictionary).get("class", {}))
	wallet.from_dict((doc["economy"] as Dictionary).get("wallet", {}), state["pending_rewards"])
	save_pending = false
	state_changed.emit(revision())


func _normalise(d: Dictionary) -> Dictionary:
	var out := d.duplicate(true)
	out["schema_version"] = int(out.get("schema_version", SCHEMA_VERSION))
	out["revision"] = maxi(int(out.get("revision", 0)), 0)
	for k: String in STRING_FIELDS:
		out[k] = str(out.get(k, ""))
	for k: String in DICT_FIELDS:
		if not (out.get(k) is Dictionary):
			out[k] = {}
	# Cooldowns are saved per class ({"CL01": {"CL01_A08": ms}}, player_melee.gd:490). Tyler's save of 2026-10-29
	# crashed here because this flattened them with int(); nested values are now kept, numbers made whole.
	var cd: Dictionary = out["cooldown_ready_utc_ms"]
	for k: Variant in cd.keys():
		if cd[k] is Dictionary:
			var inner: Dictionary = cd[k]
			for a: Variant in inner.keys():
				inner[a] = int(inner[a]) if (inner[a] is float or inner[a] is int) else 0
		elif cd[k] is float or cd[k] is int:
			cd[k] = int(cd[k])
		else:
			cd.erase(k)
	return out


## The critical checkpoint: an immediate atomic write (never throttled). False (and save_pending) when it failed.
func critical_save(reason: String = "") -> bool:
	if state.is_empty() or profile == "":
		return false
	var e := SafeFile.write_atomic(save_path(), JSON.stringify(document(), "\t"))
	var ok := e == OK
	save_pending = not ok
	if ok:
		checkpoints_written += 1
		_last_autosave_ms = Time.get_ticks_msec()
	else:
		last_error = "Checkpoint not written (%s, error %d); it stays pending and is retried." % [reason, e]
		push_warning("CampaignState: " + last_error)
	checkpoint_saved.emit(reason, ok)
	return ok


## Non-critical progress save: dropped inside the 60 s gap unless a critical save is pending (then it retries).
func autosave_soon() -> bool:
	if not save_pending and Time.get_ticks_msec() - _last_autosave_ms < AUTOSAVE_MIN_GAP_MS:
		return false
	return critical_save("autosave")


# --- the one command path ---------------------------------------------------------------------------------------

func submit(request_id: String, expected_revision: int, command: Dictionary) -> Dictionary:
	if state.is_empty():
		return {"ok": false, "reason": "no_campaign"}
	if request_id == "":
		return {"ok": false, "reason": "request_id_missing"}
	var digest := JSON.stringify(command, "", true).sha256_text()
	var results: Dictionary = state["command_results"]
	if results.has(request_id):
		var prev: Dictionary = (results[request_id] as Dictionary).duplicate(true)
		if str(prev.get("digest", "")) != digest:
			return {"ok": false, "reason": "request_id_conflict", "request_id": request_id}
		prev["duplicate"] = true
		return prev
	if expected_revision >= 0 and expected_revision != revision():
		return {"ok": false, "reason": "stale_revision", "revision": revision()}
	var why := _validate(command)
	if why != "":
		return {"ok": false, "reason": why}
	var typ := str(command["type"])
	var subs: Array = (command["commands"] as Array) if typ == "batch" else [command]
	if typ == "grant" and has_receipt(str(command["receipt"])):
		return {"ok": false, "reason": "receipt_paid", "duplicate": true, "receipt": str(command["receipt"])}
	# --- stage ---
	var staged: Dictionary = state.duplicate(true)
	var outs: Array = []
	for c: Variant in subs:
		var cd: Dictionary = c
		outs.append({} if ["grant", "claim"].has(str(cd["type"])) else _apply(staged, cd))
	for i: int in subs.size():
		var cd: Dictionary = subs[i]
		if str(cd["type"]) == "claim":
			outs[i] = _claim(cd)
			(staged["choices"] as Dictionary)["reward:" + str(outs[i].stage)] = {"item": str(cd["item"]), "rarity": str(outs[i].rarity), "tier": int(outs[i].tier)}
			continue
		if str(cd["type"]) != "grant":
			continue
		var key := str(cd["receipt"])
		if (staged["receipts"] as Dictionary).has(key):
			outs[i] = {"receipt": key, "duplicate": true}
			continue
		outs[i] = _grant(cd)
		(staged["receipts"] as Dictionary)[key] = (outs[i] as Dictionary).duplicate(true)
	var result := {"ok": true, "type": typ, "request_id": request_id, "digest": digest}
	if typ == "batch":
		result["results"] = outs
	else:
		result.merge(outs[0] as Dictionary, true)
	staged["revision"] = revision() + 1
	staged["pending_rewards"] = wallet.pending.duplicate(true)
	result["revision"] = int(staged["revision"])
	var sr: Dictionary = staged["command_results"]
	sr[request_id] = result
	while sr.size() > COMMAND_RESULTS_MAX:
		sr.erase(sr.keys()[0])
	state = staged
	# --- write, then publish ---
	var out := result.duplicate(true)
	out["saved"] = critical_save("%s %s" % [typ, request_id]) if bool(command.get("save", true)) else false
	state_changed.emit(revision())
	command_applied.emit(out)
	return out


func submit_now(request_id: String, command: Dictionary) -> Dictionary:
	return submit(request_id, revision(), command)


func _validate(c: Dictionary) -> String:
	match str(c.get("type", "")):
		"flag":
			return "" if str(c.get("flag", "")) != "" else "flag_missing"
		"choice":
			return "" if str(c.get("key", "")) != "" else "key_missing"
		"beat":
			return "" if str(c.get("beat", "")) != "" else "beat_missing"
		"time":
			return "" if str(c.get("segment", "")) != "" else "segment_missing"
		"site":
			return "" if str(c.get("site", "")) != "" else "site_missing"
		"set":
			if not SETTABLE.has(str(c.get("section", ""))):
				return "section_not_settable"
			return "" if str(c.get("key", "")) != "" else "key_missing"
		"grant":
			if str(c.get("receipt", "")) == "":
				return "receipt_missing"
			if int(c.get("class_xp", 0)) < 0 or int(c.get("copper", 0)) < 0:
				return "negative_grant"
			for it: Variant in c.get("items", []):
				if not (it is Dictionary) or str((it as Dictionary).get("id", "")) == "" or int((it as Dictionary).get("count", 1)) < 1:
					return "bad_item"
			return ""
		"claim":
			return _claim_problem(str(c.get("receipt", "")), str(c.get("item", "")))
		"batch":
			var cs: Variant = c.get("commands")
			if not (cs is Array) or (cs as Array).is_empty():
				return "commands_missing"
			for s: Variant in cs:
				if not (s is Dictionary) or str((s as Dictionary).get("type", "")) == "batch":
					return "bad_batch"
				var w := _validate(s as Dictionary)
				if w != "":
					return w
			return ""
	return "unsupported_command"


func _apply(staged: Dictionary, c: Dictionary) -> Dictionary:
	match str(c["type"]):
		"flag":
			(staged["flags"] as Dictionary)[str(c["flag"])] = c.get("value", true)
		"choice":
			(staged["choices"] as Dictionary)[str(c["key"])] = c.get("value")
		"beat":
			staged["active_beat"] = str(c["beat"])
		"time":
			staged["time_segment"] = str(c["segment"])
		"site":
			staged["checkpoint_site"] = str(c["site"])
		"set":
			var sec: Dictionary = staged[str(c["section"])]
			var v: Variant = c.get("value")
			if v == null:
				sec.erase(str(c["key"]))
			else:
				sec[str(c["key"])] = (v as Dictionary).duplicate(true) if v is Dictionary else ((v as Array).duplicate(true) if v is Array else v)
	return {"ok": true}


## The outside grants. Validated beforehand, so nothing here can refuse.
func _grant(c: Dictionary) -> Dictionary:
	var key := str(c["receipt"])
	var level_before := int(class_progress.level())
	var out := {"receipt": key, "class_xp": int(class_progress.add_xp(int(c.get("class_xp", 0)), key)),
		"copper": int(wallet.add_copper(key, int(c.get("copper", 0)))), "items": [], "pending": []}
	if not (c.get("items", []) as Array).is_empty():
		var g: Dictionary = wallet.give_items(key, c["items"], inventory.adder() if inventory != null else Callable())
		if inventory != null:
			inventory.flush()   # S4: bag to disk with the receipt
		out["items"] = g.given
		out["pending"] = g.pending
	out["level_before"] = level_before
	out["level"] = int(class_progress.level())
	return out


## The canon stage receipt (opening_build_rewards.csv): its class XP and copper, and its C-quality equipment choice
## kept as a pending choice entitlement (the choice screen is S2). One receipt per stage, ever.
func stage_grant_command(stage: String) -> Dictionary:
	var r: Dictionary = _rewards.get(stage, {})
	if r.is_empty():
		return {}
	var c := {"type": "grant", "receipt": receipt_key(stage), "class_xp": int(r.get("class_xp", 0)), "copper": int(r.get("currency_copper", 0))}
	if r.get("equipment_choice_rarity") != null and str(r.get("equipment_choice_rarity")) != "":
		c["items"] = [{"id": "CHOICE_%s_T%d" % [str(r.equipment_choice_rarity), int(r.get("equipment_choice_tier", 1))], "count": 1,
			"state": {"choice": true, "rarity": str(r.equipment_choice_rarity), "tier": int(r.get("equipment_choice_tier", 1)), "stage": stage}}]
	return c


func pay_stage(stage: String, request_id: String = "") -> Dictionary:
	var c := stage_grant_command(stage)
	if c.is_empty():
		return {"ok": false, "reason": "unknown_stage"}
	return submit_now(request_id if request_id != "" else "stage:" + stage, c)


## The pending equipment-choice entry under a receipt ({} when none).
func pending_choice(receipt: String) -> Dictionary:
	for e: Variant in wallet.pending.get(receipt, []):
		var st: Variant = (e as Dictionary).get("state", {})
		if st is Dictionary and bool((st as Dictionary).get("choice", false)):
			return e
	return {}


## The canon pool of a stage for this character's class (opening_reward_pools.csv).
func choice_pool(stage: String) -> Array:
	return _pools.get("%s:%s" % [stage, str(state.get("class_id", ClassProgress.DEFAULT_CLASS))], [])


func _claim_problem(receipt: String, item: String) -> String:
	if receipt == "" or item == "":
		return "claim_missing"
	var e := pending_choice(receipt)
	if e.is_empty():
		return "choice_not_pending"
	if not choice_pool(str((e.state as Dictionary).get("stage", ""))).has(item):
		return "item_not_in_pool"
	return ""


## Validated beforehand. Removes the choice entitlement and gives the chosen item (pending when the bag is full).
func _claim(c: Dictionary) -> Dictionary:
	var key := str(c["receipt"])
	var e := pending_choice(key)
	var st: Dictionary = e.state
	var list: Array = wallet.pending[key]
	list.erase(e)
	if list.is_empty():
		wallet.pending.erase(key)
	var item := {"id": str(c["item"]), "count": 1, "state": {"rarity": str(st.get("rarity", "C")), "tier": int(st.get("tier", 1)), "equip_level": 1, "from": key}}
	var g: Dictionary = wallet.give_items(key + ":claimed", [item], inventory.adder() if inventory != null else Callable())
	if inventory != null:
		inventory.flush()   # S4: bag to disk with the receipt
	wallet.pending_changed.emit()
	return {"receipt": key, "stage": str(st.get("stage", "")), "item": str(c["item"]), "rarity": str(st.get("rarity", "C")),
		"tier": int(st.get("tier", 1)), "given": g.given, "pending": g.pending}


func reward_rows() -> Dictionary:
	return _rewards
