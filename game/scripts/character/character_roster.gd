extends Node
## The character roster (charscreen, Oct 12, 2026). Autoload "CharacterRoster": the only script that knows where
## the roster is stored (user://characters/roster.json, written through scripts/save/safe_file.gd: temp file,
## check, .bak, rename; a damaged main file loads from its .bak).
## Up to MAX_CHARACTERS saved characters. Each has its own generated uid (never the body id, so two characters can
## share a body), a name (1-20 characters, trimmed, no control characters, unique ignoring case), a body (a record
## in data/characters/), a home world (a region id), an aura colour ([] = the body's own), OUTFITS outfits (a name
## and slot -> item id; the active outfit is what the character wears), playtime, regions visited, created and
## last-played times, plus hooks for later: title (earned later) and stats (hidden while empty).
## Switching swaps the body through the Player's avatar_controller (like K) and keeps the player's place. K and the
## body chooser change the active character's body. I (action "character_screen") or E at the garage's card
## station opens the Character screen (scenes/ui/character_screen.tscn) on the HUD's menu stack.

signal roster_changed
signal active_changed(uid: String)
signal roster_written(path: String)   ## the roster file reached the disk (the save mirror copies it)

const SafeFile := preload("res://scripts/save/safe_file.gd")
const Gear := preload("res://scripts/character/gear.gd")
const BodyAlias := preload("res://scripts/character/body_alias.gd")   ## merge v3.4: old body ids -> the bodies that replaced them
const ROSTER_VERSION := 1
const MAX_CHARACTERS := 6
const NAME_MAX := 20
const OUTFITS := 3
const OUTFIT_NAME_MAX := 16
const HOME_DEFAULT := "hub"
const SCREEN := "res://scenes/ui/character_screen.tscn"
const SAVE_EVERY_S := 30.0
const STAGE_FACING := 0.35            ## radians: the stage's default three-quarter view

## The roster file (tests point it at a scratch file).
var path: String = "user://characters/roster.json"
var characters: Array = []           ## of Dictionary, in creation order
## skills helper (Oct 12, fit): shared by the whole roster: pieces sent to the stash, and appearance ids learned
var stash: Array = []                ## of {"id", "count", "state", "from"}
var looks_learned: Array = []        ## of appearance ids
var active_uid: String = ""
## Where the roster came from at the last load: "main", "bak", "new".
var loaded_from: String = ""
## The last load's uid migration (savemirror, Oct 12): old uid -> new "chr-xxxxxxxx" uid, {} when nothing was old.
var last_migration: Dictionary = {}
## Where the saves live for that migration ("" = SaveManager.save_dir; tests point it at a scratch folder).
var saves_dir_override: String = ""

var _player: Node
var _ctl: Node
var _applying: bool = false
var _dirty_t: float = -1.0
var _region: String = ""
var _where_t: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_roster()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and _dirty_t >= 0.0:
		save_roster()


# --- the file ---------------------------------------------------------------------------------------------------

func load_roster() -> void:
	characters.clear()
	stash = []
	looks_learned = []
	active_uid = ""
	var got := SafeFile.read_text(path, func(t: String) -> bool: return _valid(SafeFile.parse_json(t)))
	loaded_from = str(got["from"]) if str(got["from"]) != "" else "new"
	if loaded_from == "new":
		return
	var d: Dictionary = SafeFile.parse_json(str(got["text"]))
	for c: Variant in d.get("characters", []):
		if c is Dictionary and characters.size() < MAX_CHARACTERS:
			characters.append(_normalise(c))
	active_uid = str(d.get("active", ""))
	if d.get("stash") is Array:
		for e: Variant in d["stash"]:
			if e is Dictionary and str((e as Dictionary).get("id", "")) != "":
				stash.append(e)
	if d.get("looks_learned") is Array:
		for a: Variant in d["looks_learned"]:
			if not looks_learned.has(str(a)):
				looks_learned.append(str(a))
	if get_character(active_uid).is_empty():
		active_uid = str(characters[0]["uid"]) if not characters.is_empty() else ""
	_migrate_uids()


func _valid(d: Variant) -> bool:
	return d is Dictionary and (d as Dictionary).get("characters") is Array and int((d as Dictionary).get("version", 0)) >= 1


func save_roster() -> bool:
	_dirty_t = -1.0
	var text := JSON.stringify({"version": ROSTER_VERSION, "active": active_uid, "characters": characters,
		"stash": stash, "looks_learned": looks_learned}, "\t")
	var e := SafeFile.write_atomic(path, text)
	if e != OK:
		push_warning("CharacterRoster: could not write %s (error %d)" % [path, e])
		return false
	roster_written.emit(path)
	return true


## Saves soon (playtime ticks and small changes are batched).
func _touch() -> void:
	if _dirty_t < 0.0:
		_dirty_t = SAVE_EVERY_S


## Every field the screen and the game read, with safe defaults (an older or hand-edited file still works).
func _normalise(c: Dictionary) -> Dictionary:
	var r := c.duplicate(true)
	if str(r.get("uid", "")) == "":
		r["uid"] = new_uid(_uids())
	r["name"] = clean_name(str(r.get("name", "")))
	if r["name"] == "":
		r["name"] = "Character"
	r["body"] = BodyAlias.resolve(str(r.get("body", "")))   # merge v3.4: an entry wearing an old body wears its replacement
	r["home"] = str(r.get("home", HOME_DEFAULT))
	if not (r.get("aura") is Array) or ((r["aura"] as Array).size() != 0 and (r["aura"] as Array).size() < 3):
		r["aura"] = []
	var outfits: Array = r.get("outfits", []) if r.get("outfits") is Array else []
	while outfits.size() < OUTFITS:
		outfits.append({"name": "Outfit %d" % (outfits.size() + 1), "gear": {}})
	outfits.resize(OUTFITS)
	for i: int in OUTFITS:
		var o: Dictionary = outfits[i] if outfits[i] is Dictionary else {}
		o["id"] = "out-%d" % (i + 1)
		o["name"] = clean_name(str(o.get("name", "")), OUTFIT_NAME_MAX)
		if o["name"] == "":
			o["name"] = "Outfit %d" % (i + 1)
		if not (o.get("gear") is Dictionary):
			o["gear"] = {}
		outfits[i] = o
	r["outfits"] = outfits
	r["outfit"] = clampi(int(r.get("outfit", 0)), 0, OUTFITS - 1)
	r["playtime_s"] = maxf(float(r.get("playtime_s", 0.0)), 0.0)
	if not (r.get("regions") is Array):
		r["regions"] = []
	r["created_unix"] = float(r.get("created_unix", Time.get_unix_time_from_system()))
	r["last_played_unix"] = float(r.get("last_played_unix", r["created_unix"]))
	r["title"] = str(r.get("title", ""))
	if not (r.get("stats") is Dictionary):
		r["stats"] = {}
	# the Character screen's stage, per character: idle pose, the facing it was dragged to, the backdrop
	var st: Dictionary = r.get("stage", {}) if r.get("stage") is Dictionary else {}
	st["pose"] = str(st.get("pose", "Idle"))
	st["facing"] = float(st.get("facing", STAGE_FACING))
	st["backdrop"] = str(st.get("backdrop", "world"))
	r["stage"] = st
	r["portrait"] = str(r.get("portrait", ""))     ## the card maker's picture (user://characters/cards/<uid>.png)
	r["companion"] = str(r.get("companion", ""))   ## "" = none; an id from data/characters/companions.json
	if not (r.get("where") is Dictionary):
		r["where"] = {"region": r["home"], "place": ""}
	# skills (Oct 12): the adventure skills record (XP, combat style, ability bar sets); AdventureSkills fills it
	var ads := get_node_or_null(^"/root/AdventureSkills")
	if r.get("adventure") is Dictionary and ads:
		r["adventure"] = ads.call("normalise", r["adventure"])
	elif not (r.get("adventure") is Dictionary):
		r.erase("adventure")
	return r


## A short labelled id: "chr-" and 8 lowercase hex characters, random, not in `taken` (the roster's uids).
static func new_uid(taken: Array = []) -> String:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var u := "chr-%08x" % rng.randi()
	while taken.has(u):
		u = "chr-%08x" % rng.randi()
	return u


static func is_short_uid(u: String) -> bool:
	if u.length() != 12 or not u.begins_with("chr-"):
		return false
	for i in range(4, 12):
		if not "0123456789abcdef".contains(u[i]):
			return false
	return true


func _uids() -> Array:
	var out: Array = []
	for c: Dictionary in characters:
		out.append(str(c["uid"]))
	return out


# --- one-time uid migration (savemirror, Oct 12) ----------------------------------------------------------------------
# v3.3 made 16-character random uids. Each old one becomes "chr-" + the first 8 hex characters of its SHA-1 (so a run
# that stopped half way repeats the same answer), and every file that names it is rewritten first: the save slots
# (player.roster_uid and the inventory section's bag keys), characters/inventory.json and the card picture
# characters/cards/<uid>.png. The roster is written last; each rewritten file keeps its .bak.

func _migrate_uids() -> void:
	last_migration = {}
	var taken: Array = []
	for c: Dictionary in characters:
		if is_short_uid(str(c["uid"])):
			taken.append(str(c["uid"]))
	var map := {}
	for c: Dictionary in characters:
		var old := str(c["uid"])
		if is_short_uid(old):
			continue
		var nu := "chr-" + old.sha1_text().left(8)
		while taken.has(nu):
			nu = new_uid(taken)
		taken.append(nu)
		map[old] = nu
	if map.is_empty():
		return
	var touched := 0
	var dir := saves_dir_override
	if dir == "":
		var sm := get_node_or_null(^"/root/SaveManager")
		dir = str(sm.get("save_dir")) if sm else ""
	if dir != "" and DirAccess.dir_exists_absolute(dir):
		for f: String in DirAccess.get_files_at(dir):
			if f.ends_with(".json"):
				touched += _replace_in_file(dir.path_join(f), map)
	touched += _replace_in_file(path.get_base_dir().path_join("inventory.json"), map)
	var cards := path.get_base_dir().path_join("cards")
	for old: String in map:
		var from := cards.path_join(old + ".png")
		if FileAccess.file_exists(from) and DirAccess.rename_absolute(from, cards.path_join(str(map[old]) + ".png")) == OK:
			touched += 1
	for c: Dictionary in characters:
		var old := str(c["uid"])
		if map.has(old):
			c["uid"] = map[old]
			c["portrait"] = str(c["portrait"]).replace(old, str(map[old]))
	if map.has(active_uid):
		active_uid = str(map[active_uid])
	save_roster()
	last_migration = map
	print("CharacterRoster: migrated %d old character ids to short ones (%s); %d files rewritten" % [map.size(), ", ".join(map.values()), touched])


## Replaces every quoted old uid in a text file by its new one (safe write, the old file stays as .bak). 1 if rewritten.
func _replace_in_file(file: String, map: Dictionary) -> int:
	if not FileAccess.file_exists(file):
		return 0
	var text := FileAccess.get_file_as_string(file)
	var out := text
	for old: String in map:
		out = out.replace("\"%s\"" % old, "\"%s\"" % str(map[old]))
	if out == text:
		return 0
	var e := SafeFile.write_atomic(file, out)
	if e != OK:
		push_warning("CharacterRoster: could not rewrite %s for the id migration (error %d)" % [file, e])
		return 0
	return 1


# --- names --------------------------------------------------------------------------------------------------------

## Trimmed, control characters removed, at most `limit` characters.
static func clean_name(n: String, limit: int = NAME_MAX) -> String:
	var out := ""
	for i: int in n.length():
		var ch := n.unicode_at(i)
		if ch >= 32 and ch != 127 and not (ch >= 0x80 and ch < 0xA0):
			out += n[i]
	return out.strip_edges().left(limit).strip_edges()


## "" when `n` is a good name for a character (except_uid: the one being renamed), else why not.
func name_problem(n: String, except_uid: String = "") -> String:
	var t := n.strip_edges()
	if t == "":
		return "Type a name."
	if t.length() > NAME_MAX:
		return "Names are at most %d characters." % NAME_MAX
	if clean_name(t) != t:
		return "Names can't hold control characters."
	for c: Dictionary in characters:
		if str(c["uid"]) != except_uid and str(c["name"]).to_lower() == t.to_lower():
			return "Another character already has that name."
	return ""


# --- the roster -------------------------------------------------------------------------------------------------

func get_character(uid: String) -> Dictionary:
	for c: Dictionary in characters:
		if str(c["uid"]) == uid:
			return c
	return {}


func active() -> Dictionary:
	return get_character(active_uid)


func count() -> int:
	return characters.size()


func is_full() -> bool:
	return characters.size() >= MAX_CHARACTERS


## {"ok": bool, "uid": String, "error": String}. The new character is not made active (switch_to does that).
func create(char_name: String, body: String, home: String = HOME_DEFAULT) -> Dictionary:
	if is_full():
		return {"ok": false, "uid": "", "error": "The roster is full (%d characters)." % MAX_CHARACTERS}
	var why := name_problem(char_name)
	if why != "":
		return {"ok": false, "uid": "", "error": why}
	if not _body_exists(body):
		return {"ok": false, "uid": "", "error": "Choose a body first."}
	var now := Time.get_unix_time_from_system()
	var c := _normalise({"uid": new_uid(_uids()), "name": char_name.strip_edges(), "body": body, "home": home,
		"created_unix": now, "last_played_unix": now})
	while not get_character(str(c["uid"])).is_empty():
		c["uid"] = new_uid(_uids())
	characters.append(c)
	if active_uid == "":
		active_uid = str(c["uid"])
	save_roster()
	roster_changed.emit()
	return {"ok": true, "uid": str(c["uid"]), "error": ""}


func rename(uid: String, char_name: String) -> String:
	var c := get_character(uid)
	if c.is_empty():
		return "No such character."
	var why := name_problem(char_name, uid)
	if why != "":
		return why
	c["name"] = char_name.strip_edges()
	save_roster()
	roster_changed.emit()
	return ""


func delete(uid: String) -> String:
	var c := get_character(uid)
	if c.is_empty():
		return "No such character."
	if uid == active_uid:
		return "The character you are playing can't be deleted: switch to another one first."
	characters.erase(c)
	save_roster()
	roster_changed.emit()
	return ""


## Plays as `uid`: the body swaps like K does and the player keeps their place; gear and aura follow.
func switch_to(uid: String) -> bool:
	var c := get_character(uid)
	if c.is_empty():
		return false
	var old := active()
	if not old.is_empty() and uid != active_uid:
		old["last_played_unix"] = Time.get_unix_time_from_system()
	if not old.is_empty():
		_note_where(old)
	active_uid = uid
	c["last_played_unix"] = Time.get_unix_time_from_system()
	save_roster()
	apply_active(true)
	active_changed.emit(uid)
	roster_changed.emit()
	return true


func set_body(uid: String, body: String) -> bool:
	var c := get_character(uid)
	if c.is_empty() or not _body_exists(body):
		return false
	c["body"] = BodyAlias.resolve(body)
	save_roster()
	if uid == active_uid:
		apply_active(true)
	roster_changed.emit()
	return true


# --- gear and outfits -----------------------------------------------------------------------------------------------

## slot id -> item id of the outfit the character wears now.
func gear_of(uid: String) -> Dictionary:
	var c := get_character(uid)
	if c.is_empty():
		return {}
	return ((c["outfits"] as Array)[int(c["outfit"])] as Dictionary)["gear"]


## Equips `item_id` in `slot_id` of the worn outfit ("" empties the slot). False when it does not fit there.
func equip(uid: String, slot_id: String, item_id: String) -> bool:
	var c := get_character(uid)
	if c.is_empty() or Gear.slot(slot_id).is_empty():
		return false
	if item_id != "" and not Gear.fits(item_id, slot_id):
		return false
	var g := gear_of(uid)
	if item_id == "":
		g.erase(slot_id)
	else:
		g[slot_id] = item_id
	save_roster()
	if uid == active_uid:
		apply_gear()
	roster_changed.emit()
	return true


func set_outfit(uid: String, index: int) -> bool:
	var c := get_character(uid)
	if c.is_empty() or index < 0 or index >= OUTFITS:
		return false
	c["outfit"] = index
	save_roster()
	if uid == active_uid:
		apply_gear()
	roster_changed.emit()
	return true


func rename_outfit(uid: String, index: int, outfit_name: String) -> String:
	var c := get_character(uid)
	if c.is_empty() or index < 0 or index >= OUTFITS:
		return "No such outfit."
	var t := clean_name(outfit_name, OUTFIT_NAME_MAX)
	if t == "":
		return "Type a name for the outfit."
	((c["outfits"] as Array)[index] as Dictionary)["name"] = t
	save_roster()
	roster_changed.emit()
	return ""


# --- aura colour ----------------------------------------------------------------------------------------------------

## The active character's saved aura colour; alpha 0 = none saved (the body's own aura).
func aura_colour(uid: String = "") -> Color:
	var c := get_character(active_uid if uid == "" else uid)
	var a: Array = c.get("aura", [])
	return Color(float(a[0]), float(a[1]), float(a[2]), 1.0) if a.size() >= 3 else Color(0, 0, 0, 0)


## Saves an aura colour (alpha 0 = back to the body's own).
func set_aura(uid: String, col: Color) -> void:
	var c := get_character(uid)
	if c.is_empty():
		return
	c["aura"] = [snappedf(col.r, 0.001), snappedf(col.g, 0.001), snappedf(col.b, 0.001)] if col.a > 0.0 else []
	save_roster()
	roster_changed.emit()


## One stage setting of a character ("pose", "facing", "backdrop").
func set_stage(uid: String, key: String, value: Variant) -> void:
	var c := get_character(uid)
	if c.is_empty():
		return
	(c["stage"] as Dictionary)[key] = value
	save_roster()


func set_portrait(uid: String, png: String) -> void:
	var c := get_character(uid)
	if c.is_empty():
		return
	c["portrait"] = png
	save_roster()
	roster_changed.emit()


func set_companion(uid: String, id: String) -> void:
	var c := get_character(uid)
	if c.is_empty():
		return
	c["companion"] = id
	save_roster()
	roster_changed.emit()


func stage_of(uid: String) -> Dictionary:
	return get_character(uid).get("stage", {})


# --- the game side --------------------------------------------------------------------------------------------------

func player() -> Node:
	return _player if is_instance_valid(_player) else null


func controller() -> Node:
	return _ctl if is_instance_valid(_ctl) else null


func body_record(body: String) -> Dictionary:
	body = BodyAlias.resolve(body)
	var ctl := controller()
	if ctl:
		return (ctl.get("records") as Dictionary).get(body, {})
	var p := "res://data/characters/%s.json" % body
	if not FileAccess.file_exists(p):
		return {}
	var v: Variant = SafeFile.parse_json(FileAccess.get_file_as_string(p))
	return v if v is Dictionary else {}


func _body_exists(body: String) -> bool:
	var rec := body_record(body)
	return body != "" and not rec.is_empty() and not bool(rec.get("turntable_only", false))   # merge v3.4: look-only bodies can't be worn


## The active character on the player: its body (if not already worn), its gear.
func apply_active(announce: bool = false) -> void:
	var ctl := controller()
	var c := active()
	if ctl == null or c.is_empty():
		return
	_applying = true
	var body := str(c["body"])
	if (ctl.get("records") as Dictionary).has(body) and str(ctl.get("current_id")) != body:
		ctl.call("switch_to", body, false)
	_applying = false
	apply_gear()
	if announce:
		_flash("Playing as %s" % c["name"], 2.0)


func apply_gear() -> void:
	var ctl := controller()
	if ctl == null or active().is_empty():
		return
	var av: Node3D = ctl.get("avatar")
	Gear.apply(av, gear_of(active_uid))
	var combat: Node = player().get_node_or_null(^"combat") if player() else null
	if combat and combat.has_method("set_character") and av:
		combat.set("avatar", av)


## merge v3.4 (Oct 12): the active character's gear on a body that was just built (avatar_controller.switch_to).
func apply_gear_on(av: Node3D) -> void:
	if av == null or active().is_empty():
		return
	Gear.apply(av, gear_of(active_uid))


## The roster entry for a body (the first one wearing it), "" when none.
func uid_for_body(body: String) -> String:
	body = BodyAlias.resolve(body)
	for c: Dictionary in characters:
		if str(c["body"]) == body:
			return str(c["uid"])
	return ""


## A v1 save (no roster uid): its body's roster entry, or a new one when there is room. "" when neither.
func ensure_for_body(body: String) -> String:
	body = BodyAlias.resolve(body)
	var u := uid_for_body(body)
	if u != "" or is_full() or not _body_exists(body):
		return u
	var r := create(_free_name(body), body)
	return str(r["uid"])


## The body's own display name (or its id), made unique in the roster.
func _free_name(body: String) -> String:
	var base := clean_name(str(body_record(body).get("name", body)))
	if base == "":
		base = "Character"
	var n := base
	var i := 2
	while name_problem(n) != "":
		var suffix := " %d" % i
		n = base.left(NAME_MAX - suffix.length()).strip_edges() + suffix
		i += 1
	return n


func _process(delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_find_player()
	if _dirty_t >= 0.0:
		_dirty_t -= delta
		if _dirty_t < 0.0:
			save_roster()
	if player() == null or get_tree().paused or active().is_empty():
		return
	var c := active()
	c["playtime_s"] = float(c["playtime_s"]) + delta
	var region := _current_region()
	_where_t -= delta
	if _where_t <= 0.0:
		_where_t = 5.0
		_note_where(c)
	if region != _region:
		_region = region
		if region != "" and not (c["regions"] as Array).has(region):
			(c["regions"] as Array).append(region)
		c["last_played_unix"] = Time.get_unix_time_from_system()
	_touch()


## Where the active character is now (region + nearest saved location), kept for the roster cards.
func _note_where(c: Dictionary) -> void:
	var wp := get_node_or_null(^"/root/Waypoints")
	var p := player() as Node3D
	if wp == null or p == null:
		return
	var region := str(wp.call("current_region"))
	c["where"] = {"region": region, "place": str(wp.call("nearest_place_name", region, p.global_position))}


## Explored share in percent: half from the regions this character has visited out of all regions, half from the
## map's saved locations unlocked out of all of them (the player's own marks don't count). 0-100, whole numbers.
func explored_pct(uid: String) -> int:
	var c := get_character(uid)
	if c.is_empty():
		return 0
	var regions := AnimaTravelPoints.list_regions().size()
	var wp := get_node_or_null(^"/root/Waypoints")
	var total := 0
	var found := 0
	if wp:
		var places: Dictionary = wp.get("places")
		for r: String in places:
			for w: Dictionary in places[r]:
				total += 1
				found += 1 if bool(wp.call("is_unlocked", str(w["id"]))) else 0
	var a := float((c["regions"] as Array).size()) / maxf(regions, 1.0)
	var b := float(found) / maxf(total, 1.0)
	return clampi(roundi(50.0 * minf(a, 1.0) + 50.0 * b), 0, 100)


func _current_region() -> String:
	var wp := get_node_or_null(^"/root/Waypoints")
	return str(wp.call("current_region")) if wp else ""


## A new Player in a new scene: once its controller has a body, put the active character on it (the first run
## makes one entry from the current character, so nothing is lost), then follow K.
func _find_player() -> void:
	_player = null
	_ctl = null
	var p := get_tree().get_first_node_in_group(&"player")
	if p == null:
		return
	var ctl := p.get_node_or_null(^"avatar_controller")
	if ctl == null or str(ctl.get("current_id")) == "":
		return
	_player = p
	_ctl = ctl
	_region = ""
	if characters.is_empty():
		var body := str(ctl.get("current_id"))
		var r := create(_free_name(body), body)
		if bool(r["ok"]):
			active_uid = str(r["uid"])
			save_roster()
	apply_active()
	if not ctl.is_connected("character_changed", _on_body_changed):
		ctl.connect("character_changed", _on_body_changed)


## K (or anything else that swaps the body) changes the active character's body.
func _on_body_changed(id: String) -> void:
	if _applying:
		return
	var c := active()
	if c.is_empty():
		return
	if str(c["body"]) != id:
		c["body"] = id
		_touch()
		roster_changed.emit()
	apply_gear()


# --- the screen -----------------------------------------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("character_screen") and not (event is InputEventKey and (event as InputEventKey).echo):
		if open_screen() != null:
			get_viewport().set_input_as_handled()


func _hud() -> Node:
	var scene := get_tree().current_scene
	if scene == null:
		return null
	var hud := scene.get_node_or_null(^"Hud")
	return hud if hud else scene.find_child("Hud", true, false)


## Opens the Character screen on the HUD's menu stack (the world pauses like the pause menu). Null when the game
## is not in a state to open it (no player, a menu already up, controls locked by another panel).
func open_screen() -> Control:
	var hud := _hud()
	var p := player()
	if hud == null or p == null:
		return null
	var stack: Node = hud.get("menu_stack")
	if stack == null or bool(stack.call("is_open")) or not bool(p.get("controls_enabled")):
		return null
	if get_tree().root.get_node_or_null(^"character_picker") != null:
		return null
	if p.has_method("release_mouse_buttons"):
		p.call("release_mouse_buttons")
	SaveManager.call("grab_menu_shot")
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var screen := (load(SCREEN) as PackedScene).instantiate() as Control
	screen.set_meta(&"screen_name", "character")
	return stack.call("push", screen)


func is_screen_open() -> bool:
	var hud := _hud()
	var stack: Node = hud.get("menu_stack") if hud else null
	return stack != null and str(stack.call("top_name")) == "character"


func _flash(text: String, seconds: float) -> void:
	var hud := _hud()
	if hud and hud.has_method("flash"):
		hud.call("flash", text, seconds)
