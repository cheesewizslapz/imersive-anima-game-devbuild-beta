extends Node
## Campaign (build-1-40 A2, 2026-10-20, PROVISIONAL). Autoload "Campaign": the one authority for the adventure
## (levels 1-40). It holds all story state (OPEN_SCHEMA: flags, choices, receipts, encounter, cargo, cooldowns ...)
## and is the only path that changes it: submit(request_id, expected_revision, command) checks the request and the
## revision, applies the command once, bumps the integer revision, stores the result under the request id (a repeat
## returns the stored result and grants nothing) and writes a critical save.
##
## A campaign is a PROFILE FOLDER, never an entry in the main roster: user://profiles/<name>/
##   profile.json            name, character, run id, the starting campaign state, last played
##   characters/roster.json  the profile's own roster (one character, flagged "campaign")
##   characters/inventory.json, characters/cards/<uid>.png
##   saves/                  the profile's own slots (checkpoint, quick, auto_1..3, slot_1..5), save schema v6
## enter_profile(name) points CharacterRoster, Inventory (bags cleared) and SaveManager.save_dir at that folder (the
## save mirror reads paths_profile to pick its own subfolder) and resets Waypoints, play time and TreeConstruction;
## leave_profile() puts every path and in-memory state back exactly as it was. The main roster, inventory and saves
## are never written by a campaign.
## While a profile is entered, is_active() is true and the legacy sandbox features are gated (map teleport, region
## travel, god mode, K body swap, tree builder, the starter kit, legacy drops/XP for campaign-owned actors).
## Save integration: SaveManager.gather writes quests = {"campaign": save_state()} and stamps campaign_revision on the
## player/inventory/economy/adventure sections; load_slot refuses a mixed revision and calls load_state.
##
## B1 (2026-10-20, PROVISIONAL): submit stages every change on a copy, writes the critical save, then publishes
## (signals). Extension points so other tasks never edit this file: register_command(type, handler) adds a command
## type, register_state_section(name, default) adds a saved state section (the QuestRunner autoload keeps quest
## progress in "quests"). The 17 general skills (SK01-SK17, curve from catalog/general_skills.json) live in
## state.general_skills: add_general_skill_xp / general_skill. Class XP through add_class_xp / level_of_class.
## While an adventure is entered AnimaTravel.go asks travel_allowed (approve_travel lets the campaign itself travel).

signal profile_entered(profile_name: String)
signal profile_left(profile_name: String)
signal state_changed(revision: int)
signal checkpoint_saved(reason: String, ok: bool)
## B1: emitted after a command was applied and written (the publish step); `result` is what submit returned.
signal command_applied(result: Dictionary)
signal general_xp_changed(skill_id: String, amount: int, total: int)
signal general_level_up(skill_id: String, level: int)

const SafeFile := preload("res://scripts/save/safe_file.gd")
const SCHEMA_VERSION := 1
const PROFILE_VERSION := 1
const CONTENT_REVISION := "campaign-1-40-v1"
const PROFILES_DIR := "user://profiles/"
const PROFILE_FILE := "profile.json"
const START_REGION := "hub"
const START_SPAWN := "opening_home"
const START_BEAT := "OPEN01"
const START_SITE := "SITE_OPEN_HOME"
const START_TIME := "home_morning"
const DEFAULT_CLASS := "CL01"
## The save slot the critical checkpoint writes (SaveManager lists it while a profile is entered).
const CHECKPOINT_SLOT := "checkpoint"
const COMMAND_RESULTS_MAX := 500
## OPEN_SCHEMA sections that `set` commands may write (key -> value; null removes the key).
const SETTABLE: Array[String] = ["encounter", "cargo", "wagon", "recovery", "cooldown_ready_utc_ms", "dialogue_cursors"]
const DICT_FIELDS: Array[String] = ["flags", "choices", "dialogue_cursors", "encounter", "cargo", "wagon", "receipts",
	"pending_rewards", "cooldown_ready_utc_ms", "recovery", "command_results", "general_skills"]
## B1: command types submit knows itself (register_command cannot replace them).
const BUILTIN_COMMANDS: Array[String] = ["flag", "choice", "beat", "time", "site", "set", "grant", "general_xp", "batch"]
## B1: state keys a registered section may not use.
const RESERVED_KEYS: Array[String] = ["schema_version", "run_id", "character_uid", "source_character_uid", "world_instance_id",
	"revision", "content_revision", "active_beat", "flags", "choices", "dialogue_cursors", "encounter", "cargo", "wagon",
	"receipts", "pending_rewards", "time_segment", "cooldown_ready_utc_ms", "recovery", "checkpoint_site", "class_id",
	"origin", "command_results", "general_skills"]
const GENERAL_SKILLS := "res://data/campaign/catalog/general_skills.json"
## B1 (PROVISIONAL): how long an approve_travel stays valid.
const TRAVEL_APPROVAL_S := 30.0

## The profile folder in use ("" = no campaign: legacy play).
var profile: String = ""
## The profile whose folder the roster, inventory and saves paths point at right now ("" = the main files). Set before
## the first profile write and cleared before the main files reload; the save mirror reads it to pick its subfolder.
var paths_profile: String = ""
## quests.campaign (OPEN_SCHEMA plus class_id, origin, source_character_uid and command_results).
var state: Dictionary = {}
## Where profiles live (tests point it at a scratch folder).
var profiles_dir: String = PROFILES_DIR
var last_error: String = ""
## True after a critical save failed: the change is kept in memory and the next critical save retries it.
var save_pending: bool = false
var checkpoints_written: int = 0

var _restore: Dictionary = {}   ## what enter_profile changed; leave_profile puts it back
var _commands: Dictionary = {}  ## B1: registered command type (String) -> Callable(staged_state, command) -> Dictionary
var _sections: Dictionary = {}  ## B1: registered state section -> its default Dictionary
var _general_ids: Array[String] = []
var _general_curve: PackedInt64Array = PackedInt64Array()   ## [L] = cumulative XP for general level L (index 0 unused)
var _general_cap: int = 100
var _travel_ok: Dictionary = {}  ## B1: one approved trip {region, spawn, until_ms}


func _ready() -> void:
	_load_general_skills()


# --- status -------------------------------------------------------------------------------------------------------

func is_active() -> bool:
	return profile != ""


func revision() -> int:
	return int(state.get("revision", -1))


func character_uid() -> String:
	return str(state.get("character_uid", ""))


func run_id() -> String:
	return str(state.get("run_id", ""))


func profile_dir(profile_name: String = "") -> String:
	var n := profile_name if profile_name != "" else profile
	return profiles_dir.path_join(n) + "/"


## Canon receipt key: character_id:campaign_run:<stage> (opening_build_rewards.receipt_key).
func receipt_key(stage: String) -> String:
	return "%s:%s:%s" % [character_uid(), run_id(), stage]


func has_receipt(key: String) -> bool:
	return (state.get("receipts", {}) as Dictionary).has(key)


func flag(id: String) -> bool:
	return bool((state.get("flags", {}) as Dictionary).get(id, false))


## True for an actor the campaign owns (its loot and XP come from campaign receipts, never from legacy Drops or XP).
static func owns(n: Node) -> bool:
	return n != null and is_instance_valid(n) and (n.has_meta(&"campaign_owned") or n.is_in_group(&"campaign_actor"))


## PROVISIONAL (OPEN-QUESTIONS): fast travel only between discovered campaign sites (flag "discovered:<waypoint id>").
func can_fast_travel(waypoint_id: String) -> bool:
	return is_active() and flag("discovered:" + waypoint_id)


# --- profiles -----------------------------------------------------------------------------------------------------

## Every profile with a readable profile.json, most recently played first.
func profiles() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not DirAccess.dir_exists_absolute(profiles_dir):
		return out
	for d: String in DirAccess.get_directories_at(profiles_dir):
		var info := profile_info(d)
		if not info.is_empty():
			out.append(info)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a.get("last_played_unix", 0.0)) > float(b.get("last_played_unix", 0.0)))
	return out


func profile_info(profile_name: String) -> Dictionary:
	if not valid_name(profile_name):
		return {}
	var p := profile_dir(profile_name).path_join(PROFILE_FILE)
	var got := SafeFile.read_text(p, func(t: String) -> bool: return SafeFile.parse_json(t) is Dictionary)
	if str(got["from"]) == "":
		return {}
	var d: Dictionary = SafeFile.parse_json(str(got["text"]))
	d["name"] = profile_name
	return d


static func valid_name(n: String) -> bool:
	if n == "" or n.length() > 64:
		return false
	for i: int in n.length():
		var ch := n.unicode_at(i)
		var ok := (ch >= 97 and ch <= 122) or (ch >= 48 and ch <= 57) or ch == 45 or ch == 95
		if not ok:
			return false
	return true


## A new profile name from a character name: "kira-vale-20261020-013455" (unique in profiles_dir).
func new_profile_name(char_name: String) -> String:
	var slug := ""
	for i: int in char_name.to_lower().length():
		var ch := char_name.to_lower().unicode_at(i)
		if (ch >= 97 and ch <= 122) or (ch >= 48 and ch <= 57):
			slug += String.chr(ch)
		elif slug != "" and not slug.ends_with("-"):
			slug += "-"
	slug = slug.trim_suffix("-").left(24)
	if slug == "":
		slug = "adventure"
	var stamp := Time.get_datetime_string_from_system(false, false).replace("-", "").replace(":", "").replace("T", "-")
	var base := "%s-%s" % [slug, stamp]
	var n := base
	var k := 2
	while DirAccess.dir_exists_absolute(profile_dir(n)):
		n = "%s-%d" % [base, k]
		k += 1
	return n


## Clones a main-roster character's appearance (name, body, aura, portrait) into a new profile: level 1, 0 XP,
## 0 copper, no gear and no legacy kit. The main roster is only read. Leaves the new profile entered.
## {"ok", "profile", "uid", "error"}.
func create_profile_from(source_uid: String, opts: Dictionary = {}) -> Dictionary:
	var ros := _roster()
	if ros == null:
		return {"ok": false, "profile": "", "uid": "", "error": "No roster."}
	if is_active():
		leave_profile()
	var src: Dictionary = ros.call("get_character", source_uid)
	if src.is_empty():
		return {"ok": false, "profile": "", "uid": "", "error": "No such character."}
	var identity := {"name": str(src.get("name", "")), "body": str(src.get("body", "")), "aura": src.get("aura", []),
		"portrait": str(src.get("portrait", "")), "source_uid": source_uid}
	return create_profile(identity, opts)


## Makes a new profile for `identity` {"name", "body", "aura"?, "portrait"?, "source_uid"?}. opts: "profile" (folder
## name), "origin", "class_id". Leaves the new profile entered. {"ok", "profile", "uid", "error"}.
func create_profile(identity: Dictionary, opts: Dictionary = {}) -> Dictionary:
	if is_active():
		leave_profile()
	var nm := str(opts.get("profile", ""))
	if nm == "":
		nm = new_profile_name(str(identity.get("name", "")))
	if not valid_name(nm) or DirAccess.dir_exists_absolute(profile_dir(nm)):
		return {"ok": false, "profile": nm, "uid": "", "error": "That adventure name can't be used."}
	var dir := profile_dir(nm)
	DirAccess.make_dir_recursive_absolute(dir.path_join("characters/cards"))
	DirAccess.make_dir_recursive_absolute(dir.path_join("saves"))
	if not _enter(nm, {}):
		return {"ok": false, "profile": nm, "uid": "", "error": last_error}
	var ros := _roster()
	var r: Dictionary = ros.call("create", str(identity.get("name", "")), str(identity.get("body", "")))
	if not bool(r.get("ok", false)):
		leave_profile()
		_remove_empty(dir)
		return {"ok": false, "profile": nm, "uid": "", "error": str(r.get("error", "Could not make the character."))}
	var uid := str(r["uid"])
	var c: Dictionary = ros.call("get_character", uid)
	var aura: Variant = identity.get("aura", [])
	if aura is Array and (aura as Array).size() >= 3:
		c["aura"] = (aura as Array).duplicate()
	var pic := str(identity.get("portrait", ""))
	if pic != "" and FileAccess.file_exists(pic):
		var to := dir.path_join("characters/cards").path_join(uid + ".png")
		if DirAccess.copy_absolute(pic, to) == OK:
			c["portrait"] = to
	else:
		c["portrait"] = ""
	var rid := Crypto.new().generate_random_bytes(16).hex_encode()
	var class_id := str(opts.get("class_id", DEFAULT_CLASS))
	var origin := str(opts.get("origin", ""))
	c["campaign"] = {"profile": nm, "run_id": rid, "source_uid": str(identity.get("source_uid", "")), "origin": origin, "class_id": class_id}
	ros.set("active_uid", uid)
	ros.call("save_roster")
	var ads := get_node_or_null(^"/root/AdventureSkills")
	if ads and ads.has_method("set_class"):
		ads.call("set_class", class_id, uid)
	state = new_state(uid, rid, origin, class_id, str(identity.get("source_uid", "")))
	var now := Time.get_unix_time_from_system()
	var meta := {"version": PROFILE_VERSION, "name": nm, "character_uid": uid, "character_name": str(c.get("name", "")),
		"body": str(c.get("body", "")), "source_uid": str(identity.get("source_uid", "")), "run_id": rid, "class_id": class_id,
		"origin": origin, "created_unix": now, "last_played_unix": now, "last_saved_unix": 0.0, "class_level": 1,
		"active_beat": START_BEAT, "start": state.duplicate(true)}
	if SafeFile.write_atomic(dir.path_join(PROFILE_FILE), JSON.stringify(meta, "\t")) != OK:
		last_error = "Could not write the adventure's profile file."
		leave_profile()
		return {"ok": false, "profile": nm, "uid": "", "error": last_error}
	state_changed.emit(revision())
	return {"ok": true, "profile": nm, "uid": uid, "error": ""}


## The starting quests.campaign for a new run.
func new_state(uid: String, rid: String, origin: String, class_id: String, source_uid: String = "") -> Dictionary:
	return {"schema_version": SCHEMA_VERSION, "run_id": rid, "character_uid": uid, "source_character_uid": source_uid,
		"world_instance_id": "solo-" + rid, "revision": 0, "content_revision": CONTENT_REVISION, "active_beat": START_BEAT,
		"flags": {}, "choices": {}, "dialogue_cursors": {}, "encounter": {}, "cargo": {}, "wagon": {}, "receipts": {},
		"pending_rewards": {}, "time_segment": START_TIME, "cooldown_ready_utc_ms": {}, "recovery": {},
		"checkpoint_site": START_SITE, "class_id": class_id, "origin": origin, "command_results": {}, "general_skills": {}}.merged(_section_defaults())


## Enters an existing profile (its starting state; Loader then loads its newest save, if any). False if unknown.
func enter_profile(profile_name: String) -> bool:
	if profile_name == profile and profile != "":
		return true
	var info := profile_info(profile_name)
	if info.is_empty():
		last_error = "No adventure called %s." % profile_name
		return false
	if is_active():
		leave_profile()
	return _enter(profile_name, info)


func _enter(profile_name: String, info: Dictionary) -> bool:
	var ros := _roster()
	var inv := _inventory()
	var sm := _saves()
	if ros == null or inv == null or sm == null:
		last_error = "The roster, inventory or saves are missing."
		return false
	_flush_writes()
	var wp := _waypoints()
	var eco := get_node_or_null(^"/root/Economy")
	var ads := get_node_or_null(^"/root/AdventureSkills")
	_restore = {"roster_path": str(ros.get("path")), "roster_saves_dir": str(ros.get("saves_dir_override")),
		"inventory_path": str(inv.get("path")), "save_dir": str(sm.get("save_dir")),
		"playtime": float(sm.get("playtime")), "regions_visited": (sm.get("regions_visited") as Dictionary).duplicate(true),
		"last_load": (sm.get("last_load") as Dictionary).duplicate(true),
		"building": TreeConstruction.save_state(),
		"eco_loose": (eco.get("_loose") as Dictionary).duplicate(true) if eco else {},
		"ads_loose": (ads.get("_loose") as Dictionary).duplicate(true) if ads else {}}
	if wp:
		_restore["discoveries"] = wp.call("discoveries_state")
		_restore["marks"] = wp.call("marks_state")
	var dir := profile_dir(profile_name)
	profile = profile_name
	paths_profile = profile_name   # first: every profile file written from here on mirrors into the profile's own subfolder
	ros.set("path", dir.path_join("characters/roster.json"))
	ros.set("saves_dir_override", dir.path_join("saves") + "/")
	ros.call("load_roster")
	(inv.get("bags") as Dictionary).clear()
	(inv.get("unresolved") as Dictionary).clear()   # unknown main-inventory items never follow into the profile
	inv.set("path", dir.path_join("characters/inventory.json"))
	inv.call("load_file")
	if eco:
		eco.set("_loose", {})
	if ads:
		ads.set("_loose", {})
	sm.set("save_dir", dir.path_join("saves") + "/")
	sm.set("playtime", 0.0)
	sm.set("regions_visited", {START_REGION: true})
	sm.set("last_load", {})
	if wp:
		wp.call("reset_state")
	TreeConstruction.load_state({})
	var start: Variant = info.get("start", {})
	state = _normalise(start as Dictionary) if start is Dictionary and not (start as Dictionary).is_empty() else {}
	save_pending = false
	if not info.is_empty():
		info["last_played_unix"] = Time.get_unix_time_from_system()
		_write_info(info)
	profile_entered.emit(profile_name)
	return true


## Back to legacy play: every path and in-memory state exactly as before enter_profile.
func leave_profile() -> void:
	if profile == "":
		return
	var left := profile
	_flush_writes()
	var ros := _roster()
	var inv := _inventory()
	var sm := _saves()
	var wp := _waypoints()
	var eco := get_node_or_null(^"/root/Economy")
	var ads := get_node_or_null(^"/root/AdventureSkills")
	paths_profile = ""   # first: the main files reloaded below mirror where they always did
	if ros:
		ros.set("path", str(_restore.get("roster_path", "user://characters/roster.json")))
		ros.set("saves_dir_override", str(_restore.get("roster_saves_dir", "")))
		ros.call("load_roster")
	if inv:
		(inv.get("bags") as Dictionary).clear()
		(inv.get("unresolved") as Dictionary).clear()
		inv.set("path", str(_restore.get("inventory_path", "user://characters/inventory.json")))
		inv.call("load_file")
	if eco:
		eco.set("_loose", _restore.get("eco_loose", {}))
	if ads:
		ads.set("_loose", _restore.get("ads_loose", {}))
	if sm:
		sm.set("save_dir", str(_restore.get("save_dir", "user://saves/")))
		sm.set("playtime", float(_restore.get("playtime", 0.0)))
		sm.set("regions_visited", _restore.get("regions_visited", {START_REGION: true}))
		sm.set("last_load", _restore.get("last_load", {}))
	if wp:
		if _restore.has("discoveries"):
			wp.call("set_state", _restore["discoveries"], _restore.get("marks", {}))
		else:
			wp.call("reset_state")
	TreeConstruction.load_state(_restore.get("building", {}) as Dictionary)
	profile = ""
	state = {}
	_restore = {}
	save_pending = false
	profile_left.emit(left)


## Writes what the roster, inventory and economy hold in memory to the files they own now, before a path changes.
func _flush_writes() -> void:
	var inv := _inventory()
	if inv and float(inv.get("_dirty_t")) >= 0.0:
		inv.call("save_file")
	var eco := get_node_or_null(^"/root/Economy")
	if eco and float(eco.get("_dirty_t")) >= 0.0:
		eco.call("flush")
	var ros := _roster()
	if ros and float(ros.get("_dirty_t")) >= 0.0:
		ros.call("save_roster")


func _remove_empty(dir: String) -> void:
	for sub: String in ["characters/cards", "characters", "saves", ""]:
		var p := dir.path_join(sub) if sub != "" else dir
		if DirAccess.dir_exists_absolute(p) and DirAccess.get_files_at(p).is_empty() and DirAccess.get_directories_at(p).is_empty():
			DirAccess.remove_absolute(p)


func _write_info(info: Dictionary) -> void:
	if profile == "":
		return
	var d := info.duplicate(true)
	d.erase("name")
	d["name"] = profile
	SafeFile.write_atomic(profile_dir().path_join(PROFILE_FILE), JSON.stringify(d, "\t"))


# --- saving ------------------------------------------------------------------------------------------------------

## quests.campaign for SaveManager.gather ({} when no campaign is active).
func save_state() -> Dictionary:
	if not is_active() or state.is_empty():
		return {}
	return state.duplicate(true)


## Restores quests.campaign from a save. {} keeps no campaign outside a profile (an old v5 save); inside a profile it
## returns to the profile's starting state. False (nothing changed) for another run's state or a bad schema.
func load_state(d: Dictionary) -> bool:
	if d.is_empty():
		if is_active():
			var start_info := profile_info(profile)
			var start: Variant = start_info.get("start", {})
			state = _normalise(start as Dictionary) if start is Dictionary and not (start as Dictionary).is_empty() else {}
			state_changed.emit(revision())
		return true
	if not is_active():
		last_error = "A campaign save can only load inside its adventure profile."
		push_warning("Campaign: " + last_error)
		return false
	if int(d.get("schema_version", -1)) != SCHEMA_VERSION or str(d.get("run_id", "")) == "" or str(d.get("character_uid", "")) == "":
		last_error = "The save's campaign section is not schema %d." % SCHEMA_VERSION
		return false
	var info := profile_info(profile)
	if str(info.get("run_id", "")) != "" and str(info.get("run_id", "")) != str(d["run_id"]):
		last_error = "That save belongs to another adventure."
		return false
	state = _normalise(d)
	save_pending = false
	state_changed.emit(revision())
	return true


## Every OPEN_SCHEMA field present with its type; numbers back from JSON as whole numbers.
func _normalise(d: Dictionary) -> Dictionary:
	var out := d.duplicate(true)
	out["schema_version"] = int(out.get("schema_version", SCHEMA_VERSION))
	out["revision"] = maxi(int(out.get("revision", 0)), 0)
	for k: String in ["run_id", "character_uid", "world_instance_id", "content_revision", "active_beat", "time_segment", "checkpoint_site", "class_id", "origin", "source_character_uid"]:
		out[k] = str(out.get(k, ""))
	for k: String in DICT_FIELDS:
		if not (out.get(k) is Dictionary):
			out[k] = {}
	var cd: Dictionary = out["cooldown_ready_utc_ms"]
	for k: String in cd.keys():
		cd[k] = int(cd[k])
	var gs: Dictionary = out["general_skills"]
	for k: String in gs.keys():
		gs[k] = int(gs[k])
	for s: String in _sections.keys():
		if not (out.get(s) is Dictionary):
			out[s] = (_sections[s] as Dictionary).duplicate(true)
	return out


## The adventure's critical checkpoint: a direct atomic write of the checkpoint slot (SaveManager.save_slot), never
## the throttled autosave, so no beat is lost to the 60 s autosave gap. False (and save_pending) when the write failed.
func critical_save(reason: String = "") -> bool:
	if not is_active() or state.is_empty():
		return false
	var sm := _saves()
	if sm == null:
		return false
	var ok := bool(sm.call("save_slot", CHECKPOINT_SLOT, "critical"))
	save_pending = not ok
	if ok:
		checkpoints_written += 1
		var info := profile_info(profile)
		if not info.is_empty():
			var now := Time.get_unix_time_from_system()
			info["last_saved_unix"] = now
			info["last_played_unix"] = now
			info["active_beat"] = str(state.get("active_beat", ""))
			var ads := get_node_or_null(^"/root/AdventureSkills")
			if ads and ads.has_method("class_level"):
				info["class_level"] = int(ads.call("class_level", character_uid()))
			_write_info(info)
	else:
		last_error = "Checkpoint not written (%s); it stays pending and is retried at the next checkpoint." % reason
		push_warning("Campaign: " + last_error)
	checkpoint_saved.emit(reason, ok)
	return ok


# --- the one command path ---------------------------------------------------------------------------------------

## The only way campaign state changes. request_id: unique per intended action (a repeat returns the first result,
## grants nothing and does not bump the revision). expected_revision: the revision the caller saw (-1 = do not check).
## command {"type": ...}:
##   flag   {"flag", "value"=true}          choice {"key", "value"}          beat {"beat"}
##   time   {"segment"}                     site   {"site"}
##   set    {"section" (SETTABLE or a registered section), "key", "value"|null}
##   grant  {"receipt", "class_xp"?, "copper"?, "items"? [{"id", "count", "state"?}], "general_xp"? [{"skill", "xp"}],
##          "floor_level"? N}  once per receipt key; an item that does not fit waits in pending_rewards[receipt];
##          floor_level tops class XP up to level N after the grant's own XP (never down; receipt "<receipt>:floor")
##   general_xp {"skill" (SK01-SK17), "xp", "receipt"}  once per receipt key
##   batch  {"commands": [...]}  all applied together (one revision, one write); inside a batch a grant or general_xp
##          whose receipt was already paid is skipped and the rest still applies
##   any type added with register_command (its handler edits the staged state)
## "save": false skips the critical save (non-critical progress); default true.
## Order (B1): STAGE the change on a copy of the state (a refusal anywhere leaves everything as it was), apply the
## outside grants (class XP, copper, items), make the copy current, WRITE the critical save, then PUBLISH
## (state_changed, the general-skill signals, command_applied). A failed write keeps the change in memory with
## save_pending set; the next critical save retries it.
## Returns {"ok", "revision", "request_id", ...} or {"ok": false, "reason"}.
func submit(request_id: String, expected_revision: int, command: Dictionary) -> Dictionary:
	if not is_active() or state.is_empty():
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
	var typ := str(command.get("type", ""))
	if (typ == "grant" or typ == "general_xp") and has_receipt(str(command["receipt"])):
		var got: Dictionary = (state["receipts"][str(command["receipt"])] as Dictionary).duplicate(true)
		got["duplicate"] = true
		got["request_id"] = request_id
		return got
	# --- stage ---
	var staged: Dictionary = state.duplicate(true)
	var events: Array = []
	var subs: Array = (command["commands"] as Array) if typ == "batch" else [command]
	var outs: Array = []
	for c: Variant in subs:   # pass 1: everything that only changes the staged state
		var cd: Dictionary = c
		if str(cd["type"]) == "grant":
			outs.append({})
			continue
		var o := _apply(staged, cd, events)
		if not bool(o.get("ok", true)):
			return {"ok": false, "reason": str(o.get("reason", "refused")), "command": str(cd["type"])}
		outs.append(o)
	var paid: Array[String] = []
	for i: int in subs.size():   # pass 2: the outside grants (validated above, so nothing can refuse them now)
		var cd: Dictionary = subs[i]
		if str(cd["type"]) != "grant":
			continue
		var key := str(cd["receipt"])
		if (staged["receipts"] as Dictionary).has(key):
			outs[i] = {"receipt": key, "duplicate": true}
			continue
		outs[i] = _grant(staged, cd, events)
		paid.append(key)
	var result := {"ok": true, "type": typ, "request_id": request_id, "digest": digest}
	if typ == "batch":
		result["results"] = outs
	else:
		result.merge(outs[0] as Dictionary, true)
	staged["revision"] = revision() + 1
	result["revision"] = int(staged["revision"])
	var staged_results: Dictionary = staged["command_results"]
	staged_results[request_id] = result
	while staged_results.size() > COMMAND_RESULTS_MAX:
		staged_results.erase(staged_results.keys()[0])
	for i: int in subs.size():
		var key := str((subs[i] as Dictionary).get("receipt", ""))
		if paid.has(key):
			var rec: Dictionary = (outs[i] as Dictionary).duplicate(true) if typ == "batch" else result.duplicate(true)
			rec.merge({"ok": true, "type": "grant", "request_id": request_id, "revision": int(staged["revision"])}, false)
			(staged["receipts"] as Dictionary)[key] = rec
	state = staged
	# --- write ---
	var out := result.duplicate(true)
	out["saved"] = critical_save("%s %s" % [typ, request_id]) if bool(command.get("save", true)) else false
	# --- publish ---
	state_changed.emit(revision())
	for e: Variant in events:
		var ev: Array = e
		if str(ev[0]) == "general_xp":
			general_xp_changed.emit(str(ev[1]), int(ev[2]), int(ev[3]))
		elif str(ev[0]) == "general_level":
			general_level_up.emit(str(ev[1]), int(ev[2]))
	command_applied.emit(out)
	return out


## Helper for callers that just act now: the current revision is the expected one.
func submit_now(request_id: String, command: Dictionary) -> Dictionary:
	return submit(request_id, revision(), command)


func _settable(section_name: String) -> bool:
	return SETTABLE.has(section_name) or _sections.has(section_name)


func _validate(c: Dictionary) -> String:
	var typ := str(c.get("type", ""))
	match typ:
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
			if not _settable(str(c.get("section", ""))):
				return "section_not_settable"
			return "" if str(c.get("key", "")) != "" else "key_missing"
		"general_xp":
			if str(c.get("receipt", "")) == "":
				return "receipt_missing"
			if not _general_ids.has(str(c.get("skill", ""))):
				return "unknown_skill"
			return "" if int(c.get("xp", 0)) > 0 else "bad_amount"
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
		"grant":
			if str(c.get("receipt", "")) == "":
				return "receipt_missing"
			if int(c.get("class_xp", 0)) < 0 or int(c.get("copper", 0)) < 0 or int(c.get("floor_level", 0)) < 0:
				return "negative_grant"
			var inv := _inventory()
			for it: Variant in c.get("items", []):
				if not (it is Dictionary) or int((it as Dictionary).get("count", 1)) < 1:
					return "bad_item"
				if inv and (inv.call("item", str((it as Dictionary).get("id", ""))) as Dictionary).is_empty():
					return "unknown_item"
			for g: Variant in c.get("general_xp", []):
				if not (g is Dictionary) or not _general_ids.has(str((g as Dictionary).get("skill", ""))) or int((g as Dictionary).get("xp", 0)) < 0:
					return "bad_general_xp"
			return ""
	if _commands.has(typ):
		return ""
	return "unsupported_command"


## Pass 1 of submit: one command applied to the staged state only. {"ok": false, "reason"} refuses the whole submit.
func _apply(staged: Dictionary, c: Dictionary, events: Array) -> Dictionary:
	var typ := str(c["type"])
	match typ:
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
			var sname := str(c["section"])
			if not (staged.get(sname) is Dictionary):
				staged[sname] = (_sections.get(sname, {}) as Dictionary).duplicate(true)
			var sec: Dictionary = staged[sname]
			var v: Variant = c.get("value")
			if v == null:
				sec.erase(str(c["key"]))
			elif v is Dictionary:
				sec[str(c["key"])] = (v as Dictionary).duplicate(true)
			elif v is Array:
				sec[str(c["key"])] = (v as Array).duplicate(true)
			else:
				sec[str(c["key"])] = v
		"general_xp":
			return _general_add(staged, str(c["skill"]), int(c["xp"]), str(c["receipt"]), events)
		_:
			var h: Callable = _commands[typ]
			if not h.is_valid():
				return {"ok": false, "reason": "handler_gone"}
			var r: Variant = h.call(staged, c)
			if r is Dictionary:
				return r
			return {"ok": true}
	return {"ok": true}


## General-skill XP into the staged state, once per receipt.
func _general_add(staged: Dictionary, skill_id: String, amount: int, receipt: String, events: Array) -> Dictionary:
	var rc: Dictionary = staged["receipts"]
	if rc.has(receipt):
		return {"ok": true, "receipt": receipt, "duplicate": true, "general_xp": 0}
	var gs: Dictionary = staged["general_skills"]
	var before := int(gs.get(skill_id, 0))
	var after := before + amount
	gs[skill_id] = after
	var o := {"ok": true, "receipt": receipt, "skill": skill_id, "general_xp": amount, "xp": after}
	rc[receipt] = o.duplicate(true)
	events.append(["general_xp", skill_id, amount, after])
	for lv: int in range(general_level_for_xp(before) + 1, general_level_for_xp(after) + 1):
		events.append(["general_level", skill_id, lv])
	return o


## Pass 2 of submit: the outside grants (class XP, copper, items) plus the grant's general XP and class floor.
func _grant(staged: Dictionary, c: Dictionary, events: Array) -> Dictionary:
	var key := str(c["receipt"])
	var uid := character_uid()
	var out := {"receipt": key, "class_xp": 0, "copper": 0, "items": [], "pending": []}
	var xp := int(c.get("class_xp", 0))
	var ads := get_node_or_null(^"/root/AdventureSkills")
	if xp > 0 and ads:
		out["class_xp"] = int(ads.call("add_class_xp", xp, key, uid))
	var floor_lv := int(c.get("floor_level", 0))
	if floor_lv > 0 and ads:
		var need := class_xp_for_level(floor_lv) - int(ads.call("class_xp", uid))
		out["class_xp_floor"] = int(ads.call("add_class_xp", need, key + ":floor", uid)) if need > 0 else 0
	for g: Variant in c.get("general_xp", []):
		var gd: Dictionary = g
		if int(gd.get("xp", 0)) > 0:
			_general_add(staged, str(gd["skill"]), int(gd["xp"]), "%s:%s" % [key, str(gd["skill"])], events)
	var cu := int(c.get("copper", 0))
	var eco := get_node_or_null(^"/root/Economy")
	if cu > 0 and eco:
		out["copper"] = int((eco.call("add_copper", key, cu, uid) as Dictionary).get("delta", 0))
	var inv := _inventory()
	for it: Variant in c.get("items", []):
		var e: Dictionary = it
		var want := maxi(int(e.get("count", 1)), 1)
		var st: Dictionary = e.get("state", {}) if e.get("state") is Dictionary else {}
		var n := int(inv.call("add", str(e["id"]), want, st, uid)) if inv else 0
		if n > 0:
			(out["items"] as Array).append({"id": str(e["id"]), "count": n})
		if n < want:
			var left := {"id": str(e["id"]), "count": want - n, "state": st}
			(out["pending"] as Array).append(left)
			var pend: Dictionary = staged["pending_rewards"]
			if not pend.has(key):
				pend[key] = []
			(pend[key] as Array).append(left)
	return out


# --- extension points (B1) ----------------------------------------------------------------------------------------

## Adds a command type to submit. handler(staged_state: Dictionary, command: Dictionary) -> Dictionary edits the staged
## copy of the state (never Campaign.state) and returns {"ok": true, ...} or {"ok": false, "reason"} to refuse the
## whole submit. False for a built-in type, an empty name or an invalid handler. Registering again replaces it.
func register_command(type_name: StringName, handler: Callable) -> bool:
	var t := str(type_name)
	if t == "" or BUILTIN_COMMANDS.has(t) or not handler.is_valid():
		return false
	_commands[t] = handler
	return true


## Adds a saved state section (a Dictionary under state[section_name]) with its default. "set" commands may write it,
## save_state/load_state carry it, and a state without it (an older save) gets the default. False for a reserved key.
func register_state_section(section_name: String, default_dict: Dictionary = {}) -> bool:
	if section_name == "" or RESERVED_KEYS.has(section_name):
		return false
	_sections[section_name] = default_dict.duplicate(true)
	if is_active() and not state.is_empty() and not (state.get(section_name) is Dictionary):
		state[section_name] = default_dict.duplicate(true)
	return true


## Read-only view of one state section ({} when missing). Change it only through submit.
func section(section_name: String) -> Dictionary:
	var s: Variant = state.get(section_name)
	return s if s is Dictionary else {}


func _section_defaults() -> Dictionary:
	var out := {}
	for s: String in _sections.keys():
		out[s] = (_sections[s] as Dictionary).duplicate(true)
	return out


# --- class and general skills (B1) -------------------------------------------------------------------------------

## Class XP once per receipt (no multiplier). Returns the XP added (0 when refused or already paid).
func add_class_xp(amount: int, receipt: String, save: bool = false) -> int:
	if amount <= 0 or receipt == "":
		return 0
	var r := submit_now("class_xp:" + receipt, {"type": "grant", "receipt": receipt, "class_xp": amount, "save": save})
	return int(r.get("class_xp", 0)) if bool(r.get("ok", false)) and not bool(r.get("duplicate", false)) else 0


## The campaign character's class level (the overall level; 1 when nothing is known).
func level_of_class() -> int:
	var ads := get_node_or_null(^"/root/AdventureSkills")
	if ads == null or not is_active():
		return 1
	return maxi(int(ads.call("class_level", character_uid())), 1)


func class_xp_total() -> int:
	var ads := get_node_or_null(^"/root/AdventureSkills")
	return int(ads.call("class_xp", character_uid())) if ads and is_active() else 0


## Cumulative class XP needed for `level` (canon class curve; 0 when unknown).
func class_xp_for_level(level: int) -> int:
	var ads := get_node_or_null(^"/root/AdventureSkills")
	if ads == null:
		return 0
	var curve: PackedInt64Array = ads.get("class_curve")
	if level < 1 or level >= curve.size():
		return 0
	return int(curve[level])


func _load_general_skills() -> void:
	_general_ids.clear()
	_general_curve = PackedInt64Array()
	if not FileAccess.file_exists(GENERAL_SKILLS):
		return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(GENERAL_SKILLS))
	if not (d is Dictionary):
		return
	var dd: Dictionary = d
	for s: Variant in dd.get("skills", []):
		if s is Dictionary:
			_general_ids.append(str((s as Dictionary).get("id", "")))
	var rows: Array = (dd.get("curve", {}) as Dictionary).get("levels", [])
	_general_curve.resize(rows.size() + 1)
	for r: Variant in rows:
		var lv := int((r as Dictionary).get("level", 0))
		if lv >= 1 and lv < _general_curve.size():
			_general_curve[lv] = int((r as Dictionary).get("cumulative_xp", 0))
	_general_cap = mini(int(dd.get("cap", 100)), maxi(_general_curve.size() - 1, 1))


## SK01..SK17.
func general_skill_ids() -> Array[String]:
	return _general_ids.duplicate()


func general_level_for_xp(amount: int) -> int:
	var lv := 1
	while lv < _general_cap and lv + 1 < _general_curve.size() and _general_curve[lv + 1] <= amount:
		lv += 1
	return lv


## {"id", "xp", "level", "to_next", "cap"} for one general skill of the campaign character.
func general_skill(skill_id: String) -> Dictionary:
	var x := int((state.get("general_skills", {}) as Dictionary).get(skill_id, 0)) if state.get("general_skills") is Dictionary else 0
	var lv := general_level_for_xp(x)
	var nxt := 0
	if lv < _general_cap and lv + 1 < _general_curve.size():
		nxt = int(_general_curve[lv + 1]) - x
	return {"id": skill_id, "xp": x, "level": lv, "to_next": nxt, "cap": _general_cap}


func general_skill_level(skill_id: String) -> int:
	return int(general_skill(skill_id)["level"])


## General-skill XP once per receipt (doing the work gives it; never a dialogue choice). Not a critical save by
## default. Returns the XP added (0 when refused or already paid).
func add_general_skill_xp(skill_id: String, amount: int, receipt: String, save: bool = false) -> int:
	if amount <= 0 or receipt == "":
		return 0
	var r := submit_now("general_xp:" + receipt, {"type": "general_xp", "skill": skill_id, "xp": amount, "receipt": receipt, "save": save})
	return int(r.get("general_xp", 0)) if bool(r.get("ok", false)) and not bool(r.get("duplicate", false)) else 0


# --- travel gate (B1) ---------------------------------------------------------------------------------------------

## Lets the campaign itself make one AnimaTravel.go trip to `region_id` (spawn "" = any) within TRAVEL_APPROVAL_S.
func approve_travel(region_id: String, spawn: String = "") -> void:
	_travel_ok = {"region": region_id, "spawn": spawn, "until_ms": Time.get_ticks_msec() + int(TRAVEL_APPROVAL_S * 1000.0)}


## AnimaTravel.go asks this while an adventure is entered. True outside an adventure, for an approved trip (used once),
## or for a trip back into the campaign world (START_REGION) from somewhere else; false for any other region travel.
func travel_allowed(region_id: String, spawn: String = "", from_region: String = "") -> bool:
	if not is_active():
		return true
	if not _travel_ok.is_empty() and Time.get_ticks_msec() <= int(_travel_ok.get("until_ms", 0)) \
			and str(_travel_ok.get("region", "")) == region_id and (str(_travel_ok.get("spawn", "")) == "" or str(_travel_ok.get("spawn", "")) == spawn):
		_travel_ok = {}
		return true
	if region_id == START_REGION and from_region != START_REGION:
		return true
	last_error = "Region travel is closed during the adventure."
	return false


# --- helpers ----------------------------------------------------------------------------------------------------

func _roster() -> Node:
	return get_node_or_null(^"/root/CharacterRoster")


func _inventory() -> Node:
	return get_node_or_null(^"/root/Inventory")


func _saves() -> Node:
	return get_node_or_null(^"/root/SaveManager")


func _waypoints() -> Node:
	return get_node_or_null(^"/root/Waypoints")
