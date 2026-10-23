extends Node
## Saves (menus_v1, Oct 11, 2026). Autoload "SaveManager". The Save/Load screens only show and call this.
## Files: user://saves/<slot>.json (+ <slot>.png, a 320x180 picture of the moment) for slot_1..slot_5 (manual),
## auto_1..auto_3 (rotating autosaves, never a manual slot) and quick (F5 quicksave, F9 quickload).
## A save is one JSON dictionary in sections, keyed by stable ids (never node paths), settings-free:
##   meta        version, kind, slot, time, playtime, region and place names, character (what a slot card shows)
##   player      world_id, region_id, position, facing, character (the body), health, view;
##               v2 (charscreen, Oct 12): roster_uid, character_name, character_playtime_s (CharacterRoster)
##   discoveries unlocked waypoints, regions visited          waypoints   the player's own marks
##   building    persistent player tree platforms with stable anchor ids (v5)
##   inventory / quests: reserved for their respective systems
## Writes go temp file -> check -> old file to .bak -> rename (scripts/save/safe_file.gd); a damaged main file loads
## from its .bak automatically. Old versions are upgraded one step at a time in _migrate().
## Autosave: every AUTOSAVE_EVERY_S of play, on arriving in a region, and on touching a saved location (at most once
## per AUTOSAVE_MIN_GAP_S), and when the window closes. Off in headless runs (tests and tools) unless switched on.
## Loading in another region goes through the travel portal (AnimaTravel.go) and lands on the saved spot.

signal saved(slot: String, ok: bool)
signal slot_written(slot: String, path: String)   ## a save reached the disk (json and picture): the save mirror copies it
signal loaded(slot: String, ok: bool, info: String)
signal slots_changed
signal slot_deleting(slot: String, path: String)   ## v4.0: about to delete a slot (the save mirror drops its own copy)

const SafeFile := preload("res://scripts/save/safe_file.gd")
const BodyAlias := preload("res://scripts/character/body_alias.gd")   ## merge v3.4: old body ids -> the bodies that replaced them
const SAVE_VERSION := 6   ## v5 adds saved tree/branch platforms; older saves start with none.
## build-1-40 A2 (Oct 20): v6 fills "quests" with {"campaign": Campaign.save_state()} inside an adventure profile and
## stamps campaign_revision / campaign_uid on the player, inventory, economy and adventure sections (a save whose
## stamps differ is refused). Older saves migrate with an empty campaign (legacy play, no adventure).
## The adventure's critical checkpoint (Campaign.critical_save) writes this slot directly, never through the
## throttled autosave; it is listed only while a profile is entered (its saves live in the profile's own folder).
const CHECKPOINT_SLOT := "checkpoint"
## skills (Oct 12): v3 adds the "adventure" section (every character's adventure skills, AdventureSkills.save_state)
## economy (Oct 13): v4 adds the "economy" section (every character's shards, receipts, pity and first clears, Economy.save_state)
const GAME := "Immersive Anima"
const MANUAL_SLOTS := 5
const AUTO_SLOTS := 3
const AUTOSAVE_EVERY_S := 300.0
const AUTOSAVE_MIN_GAP_S := 60.0
const THUMB_SIZE := Vector2i(320, 180)
## How far a load may land from the saved spot before it is put there again (metres).
const LAND_TOLERANCE := 4.0

## The folder in use (tests point it at a scratch folder).
var save_dir: String = "user://saves/"
var autosave_enabled: bool = DisplayServer.get_name() != "headless"
## Seconds played (only while the game runs, not paused), carried in every save.
var playtime: float = 0.0
## Regions entered this game (ids).
var regions_visited: Dictionary = {"hub": true}
## The last load: slot id and whether it came from the .bak.
var last_load: Dictionary = {}

var _since_auto: float = 0.0
var _last_auto_ms: int = -1000000
var _menu_shot: Image
var _going: Dictionary = {}                     ## a cross-region load or travel in progress: {"xf", "after"}
var _skip_region_autosave: bool = false
var _indicator_layer: CanvasLayer
var _indicator: Label
var _indicator_t: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # the "Saving…" label fades while paused too; play time skips pauses
	_make_indicator()
	get_tree().scene_changed.connect(_on_scene_changed)
	var wp := _waypoints()
	if wp:
		wp.connect("touched", _on_waypoint_touched)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and autosave_enabled and _player() != null and autosave_allowed():
		autosave("closing")


# --- slots ------------------------------------------------------------------------------------------------------

func manual_ids() -> Array[String]:
	var out: Array[String] = []
	for i in MANUAL_SLOTS:
		out.append("slot_%d" % (i + 1))
	return out


func auto_ids() -> Array[String]:
	var out: Array[String] = []
	for i in AUTO_SLOTS:
		out.append("auto_%d" % (i + 1))
	return out


func all_ids() -> Array[String]:
	var out: Array[String] = []
	if _campaign_active():
		out.append(CHECKPOINT_SLOT)
	out.append("quick")
	out.append_array(auto_ids())
	out.append_array(manual_ids())
	return out


func slot_title(id: String) -> String:
	if id == CHECKPOINT_SLOT:
		return "Checkpoint"
	if id == "quick":
		return "Quicksave"
	if id.begins_with("auto_"):
		return "Autosave %s" % id.trim_prefix("auto_")
	return "Slot %s" % id.trim_prefix("slot_")


func slot_path(id: String) -> String:
	return save_dir.path_join(id + ".json")


func thumb_path(id: String) -> String:
	return save_dir.path_join(id + ".png")


## The slot's meta section ({} if empty). "damaged": true when neither the file nor its .bak can be read;
## "from_bak": true when only the .bak could.
func slot_info(id: String) -> Dictionary:
	if not FileAccess.file_exists(slot_path(id)) and not FileAccess.file_exists(slot_path(id) + ".bak"):
		return {}
	var r := read_save(id)
	if r.is_empty():
		return {"damaged": true, "slot": id}
	var meta: Dictionary = ((r["data"] as Dictionary).get("meta", {}) as Dictionary).duplicate()
	meta["from_bak"] = r["from"] == "bak"
	meta["slot"] = id
	return meta


## The most recent save of any kind ("" when there is none).
func latest_slot() -> String:
	var best := ""
	var bt := -1.0
	for id: String in all_ids():
		var m := slot_info(id)
		if m.is_empty() or m.has("damaged"):
			continue
		if float(m.get("saved_unix", 0.0)) > bt:
			bt = float(m.get("saved_unix", 0.0))
			best = id
	return best


func delete_slot(id: String) -> void:
	slot_deleting.emit(id, slot_path(id))
	SafeFile.remove_all(slot_path(id))
	if FileAccess.file_exists(thumb_path(id)):
		DirAccess.remove_absolute(thumb_path(id))
	slots_changed.emit()


# --- saving -----------------------------------------------------------------------------------------------------

func save_slot(id: String, kind: String = "manual") -> bool:
	_show_indicator("Saving…")
	var data := gather(id, kind)
	var text := JSON.stringify(data, "\t")
	var e := SafeFile.write_atomic(slot_path(id), text)
	var ok := e == OK
	if ok:
		var img := _capture() if kind != "critical" else null   # A2: a checkpoint never stalls on a GPU readback
		if img:
			img.save_png(thumb_path(id))
		elif FileAccess.file_exists(thumb_path(id)):
			DirAccess.remove_absolute(thumb_path(id))
		slot_written.emit(id, slot_path(id))
	else:
		push_warning("SaveManager: could not write %s (error %d)" % [slot_path(id), e])
	_show_indicator("Saved" if ok else "Save failed", 1.2)
	saved.emit(id, ok)
	slots_changed.emit()
	return ok


func quicksave() -> bool:
	var ok := save_slot("quick", "quick")
	_flash("Quicksaved" if ok else "Quicksave failed", 1.5)
	return ok


func quickload() -> bool:
	if slot_info("quick").is_empty():
		_flash("No quicksave yet (%s saves one)" % _key("quicksave"), 2.5)
		return false
	return load_slot("quick")


## Writes the next rotating autosave (the empty one, else the oldest). Never touches a manual slot.
func autosave(reason: String = "") -> String:
	var id := next_auto_slot()
	if save_slot(id, "auto"):
		_last_auto_ms = Time.get_ticks_msec()
		_since_auto = 0.0
		if reason != "" and reason != "closing":
			print("SaveManager: autosave to %s (%s)" % [id, reason])
		return id
	return ""


func next_auto_slot() -> String:
	var best := ""
	var bt := INF
	for id: String in auto_ids():
		var m := slot_info(id)
		if m.is_empty() or m.has("damaged"):
			return id
		if float(m.get("saved_unix", 0.0)) < bt:
			bt = float(m.get("saved_unix", 0.0))
			best = id
	return best


## False in scenes that are not part of the saved world (voidroom, Oct 12): a test scene run on its own (no region of
## the planet, so a "player" stand-in near the hub's clearing used to autosave), and any scene with meta "no_autosave"
## (the void hall). Only the player's own save (F5, the menu) writes a save there.
func autosave_allowed() -> bool:
	var scene := get_tree().current_scene
	if scene == null or scene.has_meta(&"no_autosave"):
		return false
	return AnimaTravel.current_region(get_tree()) != ""


## Autosave unless one was made in the last AUTOSAVE_MIN_GAP_S seconds.
func autosave_soon(reason: String) -> void:
	if not autosave_enabled or _player() == null or not _going.is_empty() or not autosave_allowed():
		return
	var ld := get_node_or_null(^"/root/Loader")
	if ld and bool(ld.get("showing")):   # merge v3.4: never while the loading screen shows (mid-launch or mid-trip)
		return
	if Time.get_ticks_msec() - _last_auto_ms < int(AUTOSAVE_MIN_GAP_S * 1000.0):
		return
	autosave(reason)


## Everything a save holds, from the game as it is now.
func gather(id: String = "", kind: String = "manual") -> Dictionary:
	var p := _player()
	var region := _region()
	var pos := Vector3.ZERO
	var yaw := 0.0
	var char_id := ""
	var char_name := ""
	var hp := 100.0
	var max_hp := 100.0
	var tp := true
	if p:
		pos = p.global_position
		yaw = rad_to_deg(p.global_rotation.y)
		var god := p.get_node_or_null(^"god_mode")
		if god and bool(god.get("flying")):
			pos = _waypoint_ground(pos)
		var ctl := p.get_node_or_null(^"avatar_controller")
		if ctl:
			char_id = str(ctl.get("current_id"))
			var rec: Dictionary = ctl.get("current") if ctl.get("current") is Dictionary else {}
			char_name = str(rec.get("name", char_id.capitalize()))
		var cmb := p.get_node_or_null(^"combat")
		if cmb:
			hp = float(cmb.get("hp"))
			max_hp = float(cmb.get("max_hp"))
		var tpv: Variant = p.get("third_person")
		tp = tpv if tpv is bool else true
	# charscreen (Oct 12): the roster character played now (its name on the slot cards)
	var ros := _roster()
	var ruid := ""
	var cplay := 0.0
	if ros and not (ros.call("active") as Dictionary).is_empty():
		var rc: Dictionary = ros.call("active")
		ruid = str(rc["uid"])
		char_name = str(rc["name"])
		cplay = float(rc["playtime_s"])
	var wp := _waypoints()
	var place := str(wp.call("nearest_place_name", region, pos)) if wp else ""
	var rname := str(AnimaTravelPoints.get_region(region).get("name", region.capitalize()))
	var now := Time.get_datetime_string_from_system(false, true)
	regions_visited[region] = true
	var visited := PackedStringArray()
	for r: String in regions_visited:
		visited.append(r)
	visited.sort()
	var disc: Dictionary = wp.call("discoveries_state") if wp else {"waypoints": []}
	disc["regions_visited"] = Array(visited)
	var out := {
		"meta": {"version": SAVE_VERSION, "game": GAME, "game_version": _game_version(), "kind": kind, "slot": id,
			"saved_at": now, "saved_unix": Time.get_unix_time_from_system(), "playtime_s": snappedf(playtime, 0.1),
			"region_id": region, "region_name": rname, "location": place if place != "" else rname,
			"character": char_id, "character_name": char_name, "roster_uid": ruid, "thumbnail": id + ".png"},
		"player": {"world_id": "anima", "region_id": region, "position": [snappedf(pos.x, 0.001), snappedf(pos.y, 0.001), snappedf(pos.z, 0.001)],
			"facing_deg": snappedf(yaw, 0.01), "character": char_id, "health": snappedf(hp, 0.1), "max_health": max_hp,
			"third_person": tp, "roster_uid": ruid, "character_name": char_name, "character_playtime_s": snappedf(cplay, 0.1)},
		"discoveries": disc,
		"waypoints": wp.call("marks_state") if wp else {"custom": []},
		"inventory": _inventory().call("save_state") if _inventory() else {}, "building": TreeConstruction.save_state(), "quests": {},
		"adventure": _adventure().call("save_state") if _adventure() else {},
		"economy": _economy().call("save_state") if _economy() else {},
	}
	# build-1-40 A2: the adventure's state, at one revision with the sections it pays into
	var camp := _campaign()
	var cs: Dictionary = camp.call("save_state") if camp else {}
	if not cs.is_empty():
		out["quests"] = {"campaign": cs}
		for sec: String in CAMPAIGN_STAMPED:
			if out.get(sec) is Dictionary:
				(out[sec] as Dictionary)["campaign_revision"] = int(cs.get("revision", 0))
				(out[sec] as Dictionary)["campaign_uid"] = str(cs.get("character_uid", ""))
	return out


## The sections a v6 campaign save stamps with the campaign's revision and character (a mixed save is refused).
const CAMPAIGN_STAMPED: Array[String] = ["player", "inventory", "economy", "adventure"]


## "" when a save's campaign section and its stamped sections agree (or it has no campaign), else why not.
func campaign_mismatch(data: Dictionary) -> String:
	var q: Variant = data.get("quests", {})
	var cs: Variant = (q as Dictionary).get("campaign", {}) if q is Dictionary else {}
	if not (cs is Dictionary) or (cs as Dictionary).is_empty():
		return ""
	var rev := int((cs as Dictionary).get("revision", -1))
	var uid := str((cs as Dictionary).get("character_uid", ""))
	for sec: String in CAMPAIGN_STAMPED:
		var s: Variant = data.get(sec)
		if not (s is Dictionary) or not (s as Dictionary).has("campaign_revision"):
			return "the %s section has no campaign revision" % sec
		if int((s as Dictionary)["campaign_revision"]) != rev or str((s as Dictionary).get("campaign_uid", "")) != uid:
			return "the %s section is at another campaign revision" % sec
	return ""


# --- loading ----------------------------------------------------------------------------------------------------

## {"data": Dictionary, "from": "main" | "bak"} or {} when neither the file nor its .bak is a good save.
func read_save(id: String) -> Dictionary:
	var got := SafeFile.read_text(slot_path(id), func(t: String) -> bool: return _valid(SafeFile.parse_json(t)))
	if str(got["from"]) == "":
		return {}
	var data: Dictionary = SafeFile.parse_json(str(got["text"]))
	return {"data": _migrate(data), "from": got["from"]}


func _valid(d: Variant) -> bool:
	if not (d is Dictionary):
		return false
	var dd: Dictionary = d
	if not (dd.get("meta") is Dictionary) or not (dd.get("player") is Dictionary):
		return false
	var v: Variant = (dd["meta"] as Dictionary).get("version")
	if not (v is float or v is int) or int(v) < 0 or int(v) > SAVE_VERSION:
		return false
	var pos: Variant = (dd["player"] as Dictionary).get("position")
	return pos is Array and (pos as Array).size() == 3


## Upgrades an old save one version at a time (v0 = a save from before the sections had all their parts).
func _migrate(d: Dictionary) -> Dictionary:
	var meta: Dictionary = d["meta"]
	var v := int(float(meta.get("version", 0)))
	if v < 1:
		for k: String in ["discoveries", "waypoints", "inventory", "building", "quests"]:
			if not (d.get(k) is Dictionary):
				d[k] = {}
		meta["version"] = 1
		v = 1
	if v < 2:
		# charscreen (Oct 12): a v1 save maps to the roster entry wearing its body ("" = one is made when it loads)
		var pl: Dictionary = d["player"]
		var ros := _roster()
		var ruid := str(ros.call("uid_for_body", str(pl.get("character", "")))) if ros else ""
		pl["roster_uid"] = ruid
		meta["roster_uid"] = ruid
		meta["version"] = 2
		v = 2
	if v < 3:
		# skills (Oct 12): no adventure skills in older saves; an empty section keeps the characters' current ones
		if not (d.get("adventure") is Dictionary):
			d["adventure"] = {}
		meta["version"] = 3
		v = 3
	if v < 4:
		# economy (Oct 13): no shards in older saves; an empty section keeps each character's current balance (0 for a new one)
		if not (d.get("economy") is Dictionary):
			d["economy"] = {}
		meta["version"] = 4
		v = 4
	# merge v3.4 (Oct 12): a save of any version that names an old body wears the body that replaced it
	if v < 5:
		d["building"] = {}
		meta["version"] = 5
		v = 5
	if v < 6:
		# build-1-40 A2 (Oct 20): an older save has no campaign; it loads as legacy play (Campaign stays inactive)
		if not (d.get("quests") is Dictionary):
			d["quests"] = {}
		meta["version"] = 6
	var plm: Dictionary = d["player"]
	plm["character"] = BodyAlias.resolve(str(plm.get("character", "")))
	if meta.has("character"):
		meta["character"] = BodyAlias.resolve(str(meta["character"]))
	# JSON brings every number back as a float: the whole numbers we rely on are cast here
	meta["version"] = int(float(meta["version"]))
	return d


func load_slot(id: String) -> bool:
	var r := read_save(id)
	if r.is_empty():
		_flash("That save can't be read (and neither can its backup)", 3.0)
		loaded.emit(id, false, "unreadable")
		return false
	if not _going.is_empty() or AnimaTravel.is_busy():
		_flash("Busy travelling: try again in a moment", 2.0)
		loaded.emit(id, false, "busy")
		return false
	var data: Dictionary = r["data"]
	var mixed := campaign_mismatch(data)   # build-1-40 A2: one revision across the campaign and what it paid into
	if mixed != "":
		print("SaveManager: %s refused: %s" % [id, mixed])
		_flash("That adventure save is not consistent (%s); load another save" % mixed, 3.5)
		loaded.emit(id, false, "mixed revision")
		return false
	last_load = {"slot": id, "from": r["from"]}
	_resume_game()
	var meta: Dictionary = data["meta"]
	playtime = float(meta.get("playtime_s", 0.0))
	_since_auto = 0.0
	_last_auto_ms = Time.get_ticks_msec()   # no autosave right after a load
	var disc: Dictionary = data.get("discoveries", {})
	regions_visited.clear()
	for rv: Variant in disc.get("regions_visited", ["hub"]):
		regions_visited[str(rv)] = true
	var wp := _waypoints()
	if wp:
		wp.call("set_state", disc, data.get("waypoints", {}))
	# charscreen (Oct 12): the Bag (Inventory); an older save with an empty section keeps the bags as they are
	var inv := _inventory()
	TreeConstruction.load_state(data.get("building", {}))
	if inv and data.get("inventory") is Dictionary and not (data["inventory"] as Dictionary).is_empty():
		inv.call("load_state", data["inventory"])
	# skills (Oct 12): the adventure skills of every character in the save (an empty section keeps them as they are)
	var adv := _adventure()
	if adv and data.get("adventure") is Dictionary and not (data["adventure"] as Dictionary).is_empty():
		adv.call("load_state", data["adventure"])
	# economy (Oct 13): every character's shards, receipts, pity and first clears (an empty section keeps them as they are)
	var eco := _economy()
	if eco and data.get("economy") is Dictionary and not (data["economy"] as Dictionary).is_empty():
		eco.call("load_state", data["economy"])
	# build-1-40 A2: the adventure's state ({} = none: an old save, or legacy play)
	var camp := _campaign()
	if camp:
		var q: Variant = data.get("quests", {})
		var cs: Variant = (q as Dictionary).get("campaign", {}) if q is Dictionary else {}
		camp.call("load_state", cs if cs is Dictionary else {})
	var pl: Dictionary = data["player"]
	var pa: Array = pl["position"]
	var xf := Transform3D(Basis(Vector3.UP, deg_to_rad(float(pl.get("facing_deg", 0.0)))), Vector3(float(pa[0]), float(pa[1]), float(pa[2])))
	var region := str(pl.get("region_id", "hub"))
	var note := " (from its backup: the main file was damaged)" if r["from"] == "bak" else ""
	var after := func() -> void:
		_apply_player(pl)
		_flash("Loaded %s: %s%s" % [slot_title(id), str(meta.get("location", "")), note], 3.0)
		loaded.emit(id, true, str(r["from"]))
	if not go_to(region, xf, after):
		loaded.emit(id, false, "no travel")
		return false
	return true


## Puts the player at a transform in a region: here directly (held until the ground exists), elsewhere through the
## travel portal, landing on that spot instead of the region's arrival pad. `after` runs once they stand there.
func go_to(region: String, xf: Transform3D, after: Callable = Callable()) -> bool:
	if not AnimaTravelPoints.has_region(region):
		region = _region()
	if region == _region():
		var p := _player()
		if p == null:
			return false
		_resume_game()
		_end_flight(p)
		var scene := get_tree().current_scene
		var arr := TravelArrival.place(p as CharacterBody3D, xf, scene if scene else self)
		if after.is_valid():
			arr.settled.connect(func(_ok: bool, _info: String) -> void: after.call(), CONNECT_ONE_SHOT)
		return true
	if AnimaTravel.is_busy():
		return false
	_resume_game()
	var pl := _player()
	if pl:
		_end_flight(pl)
	_going = {"xf": xf, "after": after, "region": region}
	_skip_region_autosave = true
	if not AnimaTravel.go(get_tree(), region):
		_going = {}
		_skip_region_autosave = false
		return false
	var portal := AnimaTravel.portal
	if portal:
		portal.stage_changed.connect(_on_portal_stage)
		portal.finished.connect(_on_portal_finished, CONNECT_ONE_SHOT)
	return true


func _on_portal_stage(stage: String) -> void:
	if stage == "change":
		_patch_arrival.call_deferred()


## The portal sets the arrival (the region's pad) right after the "change" stage and before the scene swaps at the
## end of the frame; this deferred call runs in between and puts the saved spot there instead.
func _patch_arrival() -> void:
	if _going.is_empty() or AnimaTravelPoints._pending.is_empty():
		return
	AnimaTravelPoints._pending["transform"] = _going["xf"]


func _on_portal_finished(_region_id: String, ok: bool) -> void:
	var g := _going
	_going = {}
	if not ok or g.is_empty():
		_skip_region_autosave = false
		return
	var p := _player()
	var xf: Transform3D = g["xf"]
	var after: Callable = g["after"]
	if p and p.global_position.distance_to(xf.origin) > LAND_TOLERANCE:
		# the arrival went to the pad after all: put them on the spot now
		var scene := get_tree().current_scene
		var arr := TravelArrival.place(p as CharacterBody3D, xf, scene if scene else self)
		if after.is_valid():
			arr.settled.connect(func(_ok: bool, _info: String) -> void: after.call(), CONNECT_ONE_SHOT)
		return
	if after.is_valid():
		after.call()


func _apply_player(pl: Dictionary) -> void:
	var p := _player()
	if p == null:
		return
	var ctl := p.get_node_or_null(^"avatar_controller")
	var cid := str(pl.get("character", ""))
	# charscreen (Oct 12): back to the save's roster character if it still exists (a v1 save: the one wearing its
	# body, made now if needed); a deleted one loads the save's body as before
	var ros := _roster()
	var ruid := str(pl.get("roster_uid", ""))
	if ros and ruid == "":
		ruid = str(ros.call("ensure_for_body", cid))
	if ros and ruid != "" and not (ros.call("get_character", ruid) as Dictionary).is_empty():
		ros.call("switch_to", ruid)
	elif ctl and cid != "" and str(ctl.get("current_id")) != cid and (ctl.get("records") as Dictionary).has(cid):
		ctl.call("switch_to", cid, false)
	var cmb := p.get_node_or_null(^"combat")
	if cmb and not bool(cmb.get("knocked")):
		var mx := float(cmb.get("max_hp"))
		cmb.set("hp", clampf(float(pl.get("health", mx)), 1.0, mx))
		cmb.emit_signal("health_changed", float(cmb.get("hp")), mx)
		if cmb.has_method("_hud_health"):
			cmb.call("_hud_health")
	if p.has_method("set_third_person"):
		p.call("set_third_person", bool(pl.get("third_person", true)))


# --- autosave triggers ------------------------------------------------------------------------------------------

func _process(delta: float) -> void:
	_tick_indicator(delta)
	if get_tree().paused or _player() == null:
		return
	playtime += delta
	_since_auto += delta
	if autosave_enabled and _since_auto >= AUTOSAVE_EVERY_S and _going.is_empty() and autosave_allowed():
		autosave("timer")


## merge v3.4 (Oct 12): the next scene change does not autosave "entered <region>" (the Loader's launch sets it, so a
## fresh start never overwrites the oldest real autosave). Pass false to undo it when the scene change fails.
func skip_next_autosave(on: bool = true) -> void:
	_skip_region_autosave = on
	if on:
		# merge v3.4: a launch also makes no "touched a saved location" or timer autosave while it lands (the hub's
		# spawn sits on a waypoint and the save's own data is not applied yet): the usual gap starts now
		_last_auto_ms = Time.get_ticks_msec()
		_since_auto = 0.0


func _on_scene_changed() -> void:
	regions_visited[_region()] = true
	if _skip_region_autosave:
		_skip_region_autosave = false
		return
	if not autosave_enabled:
		return
	# wait until the traveller stands in the new region (the portal's arrival), then autosave
	for _i in 600:
		await get_tree().process_frame
		if not AnimaTravel.is_busy():
			break
	if _going.is_empty():
		autosave_soon("entered %s" % _region())


func _on_waypoint_touched(_id: String) -> void:
	autosave_soon("touched a saved location")


func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused or (event is InputEventKey and (event as InputEventKey).echo):
		return
	if event.is_action_pressed("quicksave"):
		quicksave()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("quickload"):
		quickload()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("mark_location"):
		var wp := _waypoints()
		if wp:
			var m: Dictionary = wp.call("mark_here")
			if not m.is_empty():
				autosave_soon("marked a spot")
		get_viewport().set_input_as_handled()


# --- pictures and the indicator ---------------------------------------------------------------------------------

## Called when the pause menu opens: the frame without the menu over it (the picture for saves made from the menu).
func grab_menu_shot() -> void:
	_menu_shot = _frame()


func clear_menu_shot() -> void:
	_menu_shot = null


func _capture() -> Image:
	var img: Image = _menu_shot if _menu_shot != null and get_tree().paused else _frame()
	if img == null or img.is_empty():
		return null
	var out := img.duplicate() as Image
	if out.is_compressed():
		return null
	out.convert(Image.FORMAT_RGB8)
	out.resize(THUMB_SIZE.x, THUMB_SIZE.y, Image.INTERPOLATE_BILINEAR)
	return out


func _frame() -> Image:
	if DisplayServer.get_name() == "headless":
		return null
	var tex := get_tree().root.get_texture()
	if tex == null:
		return null
	return tex.get_image()


func _make_indicator() -> void:
	_indicator_layer = CanvasLayer.new()
	_indicator_layer.layer = 95
	_indicator_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_indicator_layer)
	_indicator = Label.new()
	_indicator.anchor_left = 1.0
	_indicator.anchor_right = 1.0
	_indicator.anchor_top = 1.0
	_indicator.anchor_bottom = 1.0
	_indicator.offset_left = -260
	_indicator.offset_right = -24
	_indicator.offset_top = -84
	_indicator.offset_bottom = -56
	_indicator.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_indicator.add_theme_font_size_override("font_size", 18)
	_indicator.add_theme_color_override("font_color", Color(1.0, 0.83, 0.42))
	_indicator.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.08))
	_indicator.add_theme_constant_override("outline_size", 6)
	_indicator.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_indicator.modulate.a = 0.0
	_indicator_layer.add_child(_indicator)


func _show_indicator(text: String, seconds: float = 0.8) -> void:
	_indicator.text = text
	_indicator.modulate.a = 1.0
	_indicator_t = seconds


func _tick_indicator(delta: float) -> void:
	if _indicator_t > 0.0:
		_indicator_t -= delta
		_indicator.modulate.a = clampf(_indicator_t / 0.4, 0.0, 1.0)


## Text of the "Saving…" corner label right now (tests).
func indicator_text() -> String:
	return _indicator.text if _indicator.modulate.a > 0.01 else ""


# --- helpers ----------------------------------------------------------------------------------------------------

func _player() -> Node3D:
	return get_tree().get_first_node_in_group(&"player") as Node3D


func _waypoints() -> Node:
	return get_node_or_null(^"/root/Waypoints")


func _roster() -> Node:
	return get_node_or_null(^"/root/CharacterRoster")


func _adventure() -> Node:
	return get_node_or_null(^"/root/AdventureSkills")


func _economy() -> Node:
	return get_node_or_null(^"/root/Economy")


func _inventory() -> Node:
	return get_node_or_null(^"/root/Inventory")


func _campaign() -> Node:
	return get_node_or_null(^"/root/Campaign")


func _campaign_active() -> bool:
	var c := _campaign()
	return c != null and bool(c.call("is_active"))


func _region() -> String:
	var wp := _waypoints()
	if wp:
		return str(wp.call("current_region"))
	var r := AnimaTravel.current_region(get_tree())
	return r if r != "" else "hub"


func _waypoint_ground(at: Vector3) -> Vector3:
	var wp := _waypoints()
	return wp.call("ground_below", at) if wp else at


## Lands god mode on the spot (the load or travel then moves the player); keeps flying only if nothing is below.
func _end_flight(p: Node3D) -> void:
	var god := p.get_node_or_null(^"god_mode")
	if god == null or not bool(god.get("flying")):
		return
	god.call("set_flying", false)
	if bool(god.get("flying")):
		# nothing below to land on: switch flying off by hand (collisions back on), the arrival finds the ground
		god.set("flying", false)
		var mask: Variant = god.get("_mask")
		p.set("collision_mask", int(mask) if mask != null else 1)
	god.set("_hold_t", -1.0)   # the arrival holds the player now, not god mode's own landing hold


## Closes the pause menu and unpauses (through the HUD so the scene's own menu code runs).
func _resume_game() -> void:
	var scene := get_tree().current_scene
	var hud := scene.get_node_or_null(^"Hud") if scene else null
	if hud and hud.has_method("is_menu_open") and bool(hud.call("is_menu_open")):
		if hud.has_method("request_resume"):
			hud.call("request_resume")
		else:
			hud.emit_signal("resume_pressed")
		if hud.has_method("is_menu_open") and bool(hud.call("is_menu_open")) and hud.has_method("close_menu"):
			hud.call("close_menu")
	get_tree().paused = false
	clear_menu_shot()


func _game_version() -> String:
	if FileAccess.file_exists("res://VERSION.txt"):
		return FileAccess.get_file_as_string("res://VERSION.txt").strip_edges().split("\n")[0]
	return ""


func _key(action: String) -> String:
	var kb := get_node_or_null(^"/root/Keybinds")
	return str(kb.call("key_text", action)) if kb else action


func _flash(text: String, seconds: float) -> void:
	var scene := get_tree().current_scene
	var hud := scene.get_node_or_null(^"Hud") if scene else null
	if hud and hud.has_method("flash"):
		hud.call("flash", text, seconds)
