extends Node
## The Bag (charscreen, Oct 12, 2026). Autoload "Inventory": the only owner of what each character carries (the
## Character screen's Bag tab only asks it). Items are stored by id with per-copy details (count, and a `state` that
## is empty for now: quality and condition later); never a file path. Stack sizes come from the item record.
## Capacity: data/inventory/rules.json (mode "none" = no limit for now; "slots" or "weight" later, no rebuild).
## Each character starts with the 27 gear pieces, the weapons with 3D files, and the Game Photos as keepsakes.
## Saved in each save's `inventory` section (SaveManager) and between saves in user://characters/inventory.json.
## Drops: anything that sends died(target) (the roaming monsters, the sparring targets) rolls its table in
## data/inventory/drops.json and leaves glowing pickups (scripts/inventory/pickup.gd); never inside the home safe
## zone, except at the sparring targets.

signal inventory_changed(uid: String)
signal picked_up(id: String)
signal file_written(path: String)   ## v4.0: inventory.json reached the disk (the save mirror copies it)

const SafeFile := preload("res://scripts/save/safe_file.gd")
const Gear := preload("res://scripts/character/gear.gd")
const FitRules := preload("res://scripts/character/fit_rules.gd")
const ITEMS := "res://data/inventory/items.json"
const DROPS := "res://data/inventory/drops.json"
const RULES := "res://data/inventory/rules.json"
const ITEMS_ECONOMY := "res://data/economy/items.json"   ## economy helper (Oct 13): junk, materials, keepsakes, pigments
## build-1-40 A2: the campaign's item catalog (canon ids, written by tools/canon_to_game.py); optional
const ITEMS_CAMPAIGN := "res://data/campaign/catalog/items_campaign.json"
const PICKUP := "res://scripts/inventory/pickup.gd"
const CATEGORIES: Array[String] = ["all", "gear", "weapons", "materials", "keepsakes"]

var path: String = "user://characters/inventory.json"
var bags: Dictionary = {}            ## roster uid -> Array of {"id", "count", "state"}
var rules: Dictionary = {}
var drops: Dictionary = {}
var rng := RandomNumberGenerator.new()
var drops_made: int = 0

var _loot: Dictionary = {}
var _dirty_t: float = -1.0
## build-1-40 A2: saved entries whose id no catalog knows, per uid. Never shown in the Bag, never dropped: they are
## written back into every save and the inventory file, so a missing catalog cannot delete what a player owns.
var unresolved: Dictionary = {}
var _warned_ids: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	rng.randomize()
	rules = _json(RULES)
	drops = _json(DROPS)
	for it: Dictionary in _json(ITEMS).get("items", []):
		_loot[str(it.get("id", ""))] = it
	for it: Dictionary in _json(ITEMS_ECONOMY).get("items", []):   # economy helper (Oct 13): extra item records, same format
		if not _loot.has(str(it.get("id", ""))):
			_loot[str(it.get("id", ""))] = it
	# build-1-40 A2: canon campaign items, registered before the file loads (a missing file is fine: no campaign items)
	for it: Variant in _json(ITEMS_CAMPAIGN).get("items", []):
		if it is Dictionary and str((it as Dictionary).get("id", "")) != "" and not _loot.has(str((it as Dictionary)["id"])):
			_loot[str((it as Dictionary)["id"])] = it
	load_file()
	get_tree().node_added.connect(_on_node_added)
	var gp := get_node_or_null(^"/root/GamePhotos")
	if gp:
		gp.connect("photo_saved", _on_photo_saved)


static func _json(p: String) -> Dictionary:
	if not FileAccess.file_exists(p):
		return {}
	var v: Variant = SafeFile.parse_json(FileAccess.get_file_as_string(p))
	return v if v is Dictionary else {}


# --- items ------------------------------------------------------------------------------------------------------------

## The item record: a gear piece (data/gear/items.json) or loot (data/inventory/items.json).
func item(id: String) -> Dictionary:
	if _loot.has(id):
		return _loot[id]
	return Gear.item(id)


func category(id: String) -> String:
	var it := item(id)
	if it.has("category"):
		return str(it["category"])
	return "weapons" if ["main_hand", "off_hand"].has(str(it.get("slot", ""))) else "gear"


func stack_size(id: String) -> int:
	return maxi(int(item(id).get("stack", 1)), 1)


func picture(entry: Dictionary) -> Texture2D:
	var id := str(entry.get("id", ""))
	if id == "keepsake_photo":
		var gp := get_node_or_null(^"/root/GamePhotos")
		var f := str((entry.get("state", {}) as Dictionary).get("photo", ""))
		if gp and f != "":
			var img := Image.load_from_file(str(gp.call("library_dir")).path_join("photos").path_join(f))
			if img and not img.is_empty():
				img.resize(160, maxi(1, int(160.0 * img.get_height() / maxf(img.get_width(), 1.0))))
				return ImageTexture.create_from_image(img)
		return null
	var p := str(item(id).get("picture", ""))
	return load(p) as Texture2D if p != "" and ResourceLoader.exists(p) else null


# --- bags -------------------------------------------------------------------------------------------------------------

func _active_uid() -> String:
	var r := get_node_or_null(^"/root/CharacterRoster")
	return str(r.get("active_uid")) if r else ""


## The bag of `uid` (the active character when ""). A character seen for the first time gets the starting kit.
func bag(uid: String = "") -> Array:
	var u := uid if uid != "" else _active_uid()
	if u == "":
		return []
	if not bags.has(u):
		bags[u] = []
		if not _campaign_character(u):
			_starting_kit(u)   # build-1-40 A2: never for an adventure character (its kit comes by receipt)
	return bags[u]


## True while an adventure profile is entered, or for a roster entry flagged "campaign".
func _campaign_character(uid: String) -> bool:
	var camp := get_node_or_null(^"/root/Campaign")
	if camp and bool(camp.call("is_active")):
		return true
	var r := get_node_or_null(^"/root/CharacterRoster")
	return r != null and (r.call("get_character", uid) as Dictionary).has("campaign")


func _starting_kit(uid: String) -> void:
	for id: String in Gear.items():
		if bool(Gear.item(id).get("loot_only", false)):
			continue   # skills (Oct 12): boss loot (armour_b, boss weapons and trinkets) only comes from chests
		_add_raw(uid, id, 1, {})
	var gp := get_node_or_null(^"/root/GamePhotos")
	if gp:
		var d := str(gp.call("library_dir")).path_join("photos")
		if DirAccess.dir_exists_absolute(d):
			for f: String in DirAccess.get_files_at(d):
				if f.ends_with(".png"):
					_add_raw(uid, "keepsake_photo", 1, {"photo": f})


## The capacity rule (rules.json): true when `count` more of `id` fit.
func fits(uid: String, id: String, count: int) -> bool:
	match str(rules.get("mode", "none")):
		"slots":
			return bag(uid).size() + ceili(float(count) / stack_size(id)) <= int(rules.get("max_slots", 60))
		"weight":
			var w := 0.0
			for e: Dictionary in bag(uid):
				w += float(item(str(e["id"])).get("weight", 0.0)) * int(e["count"])
			return w + float(item(id).get("weight", 0.0)) * count <= float(rules.get("max_weight", 100.0))
	return true


## Adds `count` of `id` (stacking into cards of the same id with an empty state). Returns how many went in.
func add(id: String, count: int = 1, state: Dictionary = {}, uid: String = "") -> int:
	var u := uid if uid != "" else _active_uid()
	if u == "" or item(id).is_empty() or count <= 0 or not fits(u, id, count):
		return 0
	bag(u)
	var n := _add_raw(u, id, count, state)
	_changed(u)
	return n


func _add_raw(uid: String, id: String, count: int, state: Dictionary) -> int:
	var b: Array = bags[uid]
	var left := count
	var cap := stack_size(id)
	if state.is_empty():
		for e: Dictionary in b:
			if str(e["id"]) == id and (e["state"] as Dictionary).is_empty() and int(e["count"]) < cap:
				var put := mini(cap - int(e["count"]), left)
				e["count"] = int(e["count"]) + put
				left -= put
				if left == 0:
					return count
	while left > 0:
		var put := mini(cap, left)
		b.append({"id": id, "count": put, "state": state.duplicate(true)})
		left -= put
	return count


## Takes `count` from card `index` (the whole card when count <= 0). Returns the taken entry ({} if none).
func take(index: int, count: int = 0, uid: String = "") -> Dictionary:
	var u := uid if uid != "" else _active_uid()
	var b := bag(u)
	if index < 0 or index >= b.size():
		return {}
	var e: Dictionary = b[index]
	var n := int(e["count"]) if count <= 0 else mini(count, int(e["count"]))
	var out := {"id": e["id"], "count": n, "state": (e["state"] as Dictionary).duplicate(true)}
	e["count"] = int(e["count"]) - n
	if int(e["count"]) <= 0:
		b.remove_at(index)
	_changed(u)
	return out


## Splits `count` off card `index` into a new card right after it. Returns the new index (-1 if not possible).
func split(index: int, count: int, uid: String = "") -> int:
	var u := uid if uid != "" else _active_uid()
	var b := bag(u)
	if index < 0 or index >= b.size() or count <= 0 or count >= int((b[index] as Dictionary)["count"]):
		return -1
	var e: Dictionary = b[index]
	e["count"] = int(e["count"]) - count
	b.insert(index + 1, {"id": e["id"], "count": count, "state": (e["state"] as Dictionary).duplicate(true)})
	_changed(u)
	return index + 1


## Sorts the bag by category, then id.
func sort_bag(uid: String = "") -> void:
	var u := uid if uid != "" else _active_uid()
	bag(u).sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ca := CATEGORIES.find(category(str(a["id"])))
		var cb := CATEGORIES.find(category(str(b["id"])))
		return ca < cb or (ca == cb and str(a["id"]) < str(b["id"])))
	_changed(u)


## Moves bag card `from` onto position `to` (2026-10-24, Tyler: "can't move items in bag"): the same item with room
## stacks onto it; otherwise the two cards swap places. True when something changed.
func move(from: int, to: int, uid: String = "") -> bool:
	var u := uid if uid != "" else _active_uid()
	var b := bag(u)
	if from == to or from < 0 or to < 0 or from >= b.size() or to >= b.size():
		return false
	var a: Dictionary = b[from]
	var c: Dictionary = b[to]
	var same := str(a.get("id", "")) == str(c.get("id", "")) and (a.get("state", {}) as Dictionary).is_empty() and (c.get("state", {}) as Dictionary).is_empty()
	var room := stack_size(str(c.get("id", ""))) - int(c.get("count", 1))
	if same and room > 0:
		var n := mini(room, int(a.get("count", 1)))
		c["count"] = int(c.get("count", 1)) + n
		a["count"] = int(a.get("count", 1)) - n
		if int(a["count"]) <= 0:
			b.remove_at(from)
	else:
		b[from] = c
		b[to] = a
	_changed(u)
	return true


## The indexes of the cards in a category ("all" = every card).
func indexes_in(cat: String, uid: String = "") -> Array[int]:
	var out: Array[int] = []
	var b := bag(uid)
	for i: int in b.size():
		if cat == "all" or category(str((b[i] as Dictionary)["id"])) == cat:
			out.append(i)
	return out


## Bag -> gear slot: equips card `index` in `slot_id` (the piece leaves the bag; what was there comes back to it).
func equip_from_bag(index: int, slot_id: String, uid: String = "") -> bool:
	var u := uid if uid != "" else _active_uid()
	var b := bag(u)
	var roster := get_node_or_null(^"/root/CharacterRoster")
	if roster == null or index < 0 or index >= b.size():
		return false
	var id := str((b[index] as Dictionary)["id"])
	if not Gear.fits(id, slot_id):
		return false
	if wear_reason(id, u) != "":
		return false   # skills helper (Oct 12, fit): a piece this character can't wear stays in the Bag
	var old := str((roster.call("gear_of", u) as Dictionary).get(slot_id, ""))
	if not bool(roster.call("equip", u, slot_id, id)):
		return false
	take(index, 1, u)
	if old != "":
		add(old, 1, {}, u)
	return true


## skills helper (Oct 12, fit): why character `uid` can't wear `id` ("" = it can; loot is never worn).
func wear_reason(id: String, uid: String = "") -> String:
	var roster := get_node_or_null(^"/root/CharacterRoster")
	if roster == null or Gear.item(id).is_empty():
		return ""
	var u := uid if uid != "" else _active_uid()
	var c: Dictionary = roster.call("get_character", u)
	return FitRules.reason(id, FitRules.body_fit(str(c.get("body", ""))), u, FitRules.name_map(roster))


## Moves card `index` to the roster's shared stash (tagged with who it fits). Returns true when it moved.
func send_to_stash(index: int, uid: String = "") -> bool:
	var roster := get_node_or_null(^"/root/CharacterRoster")
	var u := uid if uid != "" else _active_uid()
	if roster == null or index < 0 or index >= bag(u).size():
		return false
	var e := take(index, 0, u)
	var who: Dictionary = FitRules.wearer(str(e["id"]), roster, u)
	(roster.get("stash") as Array).append({"id": e["id"], "count": e["count"], "state": e["state"], "from": u, "for": str(who.get("uid", ""))})
	roster.call("save_roster")
	return true


## Learns card `index`'s look: its appearance id joins the roster's shared looks_learned and the piece leaves the Bag.
func learn_look(index: int, uid: String = "") -> String:
	var roster := get_node_or_null(^"/root/CharacterRoster")
	var u := uid if uid != "" else _active_uid()
	if roster == null or index < 0 or index >= bag(u).size():
		return ""
	var id := str((bag(u)[index] as Dictionary)["id"])
	if Gear.item(id).is_empty():
		return ""
	var look := FitRules.appearance(id)
	take(index, 1, u)
	var learned: Array = roster.get("looks_learned")
	if not learned.has(look):
		learned.append(look)
	roster.call("save_roster")
	return look


## Gear slot -> bag: unequips `slot_id` into the bag.
func unequip_to_bag(slot_id: String, uid: String = "") -> bool:
	var u := uid if uid != "" else _active_uid()
	var roster := get_node_or_null(^"/root/CharacterRoster")
	if roster == null:
		return false
	var old := str((roster.call("gear_of", u) as Dictionary).get(slot_id, ""))
	if old == "" or not bool(roster.call("equip", u, slot_id, "")):
		return false
	add(old, 1, {}, u)
	return true


# --- saving -------------------------------------------------------------------------------------------------------------

## What a save's `inventory` section holds.
func save_state() -> Dictionary:
	var out := bags.duplicate(true)
	for u: String in unresolved:   # build-1-40 A2: kept as they were saved, so nothing is lost
		var b: Array = out.get(u, [])
		b.append_array((unresolved[u] as Array).duplicate(true))
		out[u] = b
	return {"version": 1, "bags": out}


func load_state(d: Dictionary) -> void:
	if not (d.get("bags") is Dictionary):
		return
	bags.clear()
	unresolved.clear()
	for u: String in d["bags"]:
		var b: Array = []
		for e: Variant in d["bags"][u]:
			if not (e is Dictionary):
				continue
			var id := str((e as Dictionary).get("id", ""))
			if id == "":
				continue   # an entry with no id was never an item (dropped, as before build-1-40)
			var entry := {"id": id, "count": maxi(int(e.get("count", 1)), 1),
				"state": (e.get("state", {}) as Dictionary) if e.get("state") is Dictionary else {}}
			if item(id).is_empty():
				# build-1-40 A2: an id no catalog knows (a catalog file missing or renamed) is set aside, never deleted
				if not unresolved.has(u):
					unresolved[u] = []
				(unresolved[u] as Array).append(entry)
				if not _warned_ids.has(id):
					_warned_ids[id] = true
					push_warning("Inventory: saved item '%s' is not in any catalog; kept aside (not shown, not lost)" % id)
				continue
			b.append(entry)
		bags[u] = b
	save_file()
	inventory_changed.emit(_active_uid())


func load_file() -> void:
	var got := SafeFile.read_text(path, func(t: String) -> bool: return SafeFile.parse_json(t) is Dictionary)
	if str(got["from"]) != "":
		var d: Dictionary = SafeFile.parse_json(str(got["text"]))
		bags.clear()
		load_state(d)


func save_file() -> void:
	_dirty_t = -1.0
	if SafeFile.write_atomic(path, JSON.stringify(save_state(), "\t")) == OK:
		file_written.emit(path)


func _changed(uid: String) -> void:
	if _dirty_t < 0.0:
		_dirty_t = 2.0
	inventory_changed.emit(uid)


func _process(delta: float) -> void:
	if _dirty_t >= 0.0:
		_dirty_t -= delta
		if _dirty_t < 0.0:
			save_file()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and _dirty_t >= 0.0:
		save_file()


func _on_photo_saved(p: String) -> void:
	if _active_uid() != "":
		add("keepsake_photo", 1, {"photo": p.get_file()})


# --- drops ----------------------------------------------------------------------------------------------------------------

func _on_node_added(n: Node) -> void:
	if n.has_signal("died") and not n.is_connected("died", _on_died):
		n.connect("died", _on_died)


func drop_kind(target: Node) -> String:
	# skills (Oct 12): a table per monster kind ("monster_<kind>") and per sparring target ("sparring_<section>") when
	# drops.json has one; otherwise the old shared tables
	var kinds: Dictionary = drops.get("kinds", {})
	if target.is_in_group(&"ambient_monster"):
		var k := "monster_" + str(target.get("kind")) if target.get("kind") != null else ""
		return k if kinds.has(k) else "ambient_monster"
	var sc: Script = target.get_script()
	if sc and sc.resource_path.contains("/sparring/"):
		var s := "sparring_" + str(target.get("section_name")) if target.get("section_name") != null else ""
		return s if kinds.has(s) else "sparring"
	return "default"


func in_safe_zone(at: Vector3) -> bool:
	var z: Dictionary = drops.get("safe_zone", {})
	var wp := get_node_or_null(^"/root/Waypoints")
	var region := str(wp.call("current_region")) if wp else "hub"
	if region != str(z.get("region", "hub")):
		return false
	var c: Array = z.get("centre", [0, 0, 0])
	return Vector2(at.x - float(c[0]), at.z - float(c[2])).length() < float(z.get("radius_m", 0.0))


func _on_died(target: Node) -> void:
	# economy helper (Oct 13): the Drops autoload pays out anything that follows the combat contract (shards and items
	# straight into the Bag); only plain stand-ins with just a died signal still use the pickup tables below
	var dr := get_node_or_null(^"/root/Drops")
	if dr and bool(dr.call("owns", target)):
		return
	if target.has_meta(&"campaign_owned") or target.is_in_group(&"campaign_actor"):
		return   # build-1-40 A2: no legacy pickup table for a campaign-owned actor
	if target is Node3D:
		roll_drops(target as Node3D)


## Rolls `target`'s table and drops pickups around it. Returns the item ids dropped.
func roll_drops(target: Node3D) -> Array[String]:
	var out: Array[String] = []
	var kinds: Dictionary = drops.get("kinds", {})
	var kind := drop_kind(target)
	var t: Dictionary = kinds.get(kind, kinds.get("default", {}))
	var at := target.global_position
	if in_safe_zone(at) and not bool(t.get("safe_zone_ok", false)):
		return out
	for pair: Array in t.get("items", []):
		if rng.randf() < float(pair[1]):
			out.append(str(pair[0]))
	var scene := get_tree().current_scene
	for i: int in out.size():
		var p: Node3D = load(PICKUP).new()
		p.set("item_id", out[i])
		p.set("life_left", float(drops.get("pickup_life_s", 120.0)))
		p.set("radius", float(drops.get("pickup_radius_m", 1.4)))
		(scene if scene else get_tree().root).add_child(p)
		var a := TAU * float(i) / maxf(out.size(), 1.0)
		p.global_position = at + Vector3(cos(a), 0.0, sin(a)) * 0.9 + Vector3.UP * 0.4
		drops_made += 1
	return out


func pickup_collected(id: String) -> void:
	if add(id) > 0:
		picked_up.emit(id)
		var scene := get_tree().current_scene
		var hud := scene.get_node_or_null(^"Hud") if scene else null
		var nt := get_node_or_null(^"/root/Notify")   # skills (Oct 12): the loot toast (merges "x3")
		if nt:
			nt.call("post", "toast", "Into the Bag", {"key": "got_" + id, "icon": picture({"id": id}), "priority": 0})
		elif hud and hud.has_method("flash"):
			hud.call("flash", "Picked up: into the Bag", 1.5)
