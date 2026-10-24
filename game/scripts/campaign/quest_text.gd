extends RefCounted
## Quest wording for the HUD (build-1-40, 2026-10-23; Tyler: "I need more description with the quests, I have no idea
## what to do"). Turns a stage record into plain player words: what to do ("Talk to Ketta Vell", "Defeat 3 Cargo
## thieves", "Go to Gathering green, Old Crown Ford"), and where. Names come from the data the game already has:
## story NPC names (DialogueRunner), campaign placements (display_name), canon places (placements, settlement blocks,
## settlements, opening sites, dungeons), creatures and humanoid enemies. Read-only; cached once per process.

static var _names: Dictionary = {}
static var _loaded: bool = false


static func _json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(path))


static func _list(v: Variant) -> Array:
	if v is Array:
		return v
	if v is Dictionary:
		for k: String in ["records", "rows", "items", "objects"]:
			if (v as Dictionary).get(k) is Array:
				return (v as Dictionary)[k]
	return []


static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	var sets: Dictionary = {}
	for r: Variant in _list(_json("res://data/canon/settlements.json")):
		sets[str((r as Dictionary).get("id", ""))] = str((r as Dictionary).get("name", ""))
	for r: Variant in _list(_json("res://data/canon/settlement_blocks.json")):
		var d: Dictionary = r
		var town := str(sets.get(str(d.get("settlement", "")), ""))
		_names[str(d.get("id", ""))] = str(d.get("name", "")) + (", " + town if town != "" else "")
	for k: String in sets:
		_names[k] = sets[k]
	for r: Variant in _list(_json("res://data/canon/placements.json")):
		var d: Dictionary = r
		if str(d.get("name", "")) != "":
			_names[str(d.get("id", ""))] = str(d["name"])
	for r: Variant in _list(_json("res://data/canon/opening_build_sites.json")):
		var d: Dictionary = r
		if str(d.get("name", "")) != "":
			_names[str(d.get("id", ""))] = str(d["name"])
	for r: Variant in _list(_json("res://data/canon/dungeons.json")):
		var d: Dictionary = r
		_names[str(d.get("id", ""))] = str(d.get("name", ""))
		_names["DUNGEON_" + str(d.get("id", ""))] = str(d.get("name", ""))
	var pl: Variant = _json("res://data/campaign/placements.json")
	if pl is Dictionary:
		for key: String in ["objects", "npcs"]:
			for r: Variant in (pl as Dictionary).get(key, []):
				var d: Dictionary = r
				var nm := str(d.get("display_name", d.get("name", "")))
				if nm != "" and not _names.has(str(d.get("id", ""))):
					_names[str(d.get("id", ""))] = nm
	var cr: Variant = _json("res://data/campaign/catalog/creatures_campaign.json")
	if cr is Dictionary:
		for k: Variant in ((cr as Dictionary).get("kinds", {}) as Dictionary).values():
			var d: Dictionary = k
			if str(d.get("canon_id", "")) != "" and not _names.has(str(d["canon_id"])):
				_names[str(d["canon_id"])] = str(d.get("name", ""))
	var hu: Variant = _json("res://data/campaign/humanoid_enemies.json")
	if hu is Dictionary:
		var en: Dictionary = (hu as Dictionary).get("enemies", {})
		for k: String in en:
			_names[k] = str((en[k] as Dictionary).get("name", k))
			for al: Variant in (en[k] as Dictionary).get("aliases", []):
				_names[str(al)] = _names[k]


## A player-facing name for any id the stage records use ("" when unknown).
static func name_of(id: String, tree: SceneTree = null) -> String:
	_load()
	if tree != null and (id.begins_with("NPC") or id.begins_with("ROLE_")):
		var dr: Node = tree.root.get_node_or_null(^"DialogueRunner")
		if dr != null and dr.has_method("speaker_name"):
			var n := str(dr.call("speaker_name", id))
			if n != "" and n != id:
				return n
	var nm := str(_names.get(id, ""))
	if nm == "" and id.begins_with("D") and id.contains("_ROOM"):
		var did := id.get_slice("_", 0)
		nm = "%s, room %s" % [str(_names.get(did, did)), id.right(2).lstrip("0")]
	return nm.strip_edges()


static func _names_of(ids: Array, tree: SceneTree, skip: Array = []) -> String:
	var out: Array[String] = []
	for v: Variant in ids:
		if skip.has(str(v)):
			continue
		var n := name_of(str(v), tree)
		if n != "" and not out.has(n):
			out.append(n)
	if out.size() <= 1:
		return out[0] if out.size() == 1 else ""
	return ", ".join(out.slice(0, out.size() - 1)) + " and " + out[out.size() - 1]


## The plain instruction for a record: "Talk to Ketta Vell", "Defeat 3 Cargo thieves at the theft camp", ...
static func action(r: Dictionary, done: Array = [], tree: SceneTree = null) -> String:
	var ob: Dictionary = r.get("objective", {})
	var typ := str(ob.get("type", ""))
	var targets: Array = ob.get("targets", [])
	var n := maxi(int(ob.get("count", 1)), 1)
	var site := str(ob.get("site_id", ""))
	var place := name_of(site, tree)
	var who := _names_of(targets, tree, done)
	var at := (" at " + place) if place != "" and place != who else ""
	match typ:
		"talk":
			return "Talk to %s" % (who if who != "" else "them") + ("" if n <= 1 or targets.size() <= 1 else " (%d of them)" % n)
		"interact", "collect":
			return "%s %s%s (press E beside it)" % ["Pick up" if typ == "collect" else "Look at", who if who != "" else "the marked object", at]
		"choose":
			return "Make your choice at %s" % (who if who != "" else place)
		"rest":
			return "Rest at %s" % (who if who != "" else place)
		"goto":
			var dest := who if who != "" else place
			return "Go to %s" % (dest if dest != "" else "the marked place")
		"kill":
			var foe := _names_of(targets, tree)
			return "Defeat %s%s%s" % ["%d " % n if n > 1 else "", foe if foe != "" else "the enemies", at]
		"deliver":
			var to: Variant = r.get("turn_in")
			var recips: Array = r.get("deliver_to", [])
			var whom := _names_of(recips, tree, done) if not recips.is_empty() else (name_of(str(to), tree) if to != null else "")
			var what := _names_of(targets, tree)
			return "Bring %s to %s" % [what if what != "" else "it", whom if whom != "" else place]
		"escort":
			return "Walk with %s to %s (stay close; they wait for you)" % [who if who != "" else "them", place if place != "" else "the destination"]
		"dungeon":
			return "Enter %s and clear %s" % [name_of(site, tree) if name_of(site, tree) != "" else "the dungeon", _names_of(targets, tree, done)]
		"survive":
			return "Hold out at %s" % (who if who != "" else place)
		"gather":
			return "Gather %d %s" % [n, who if who != "" else "materials"]
		"craft":
			return "Craft %s" % (who if who != "" else "the item")
	return str(r.get("title", ""))


## 8-way compass words for a flat offset (x east, z south in Godot: -z is north).
static func compass(d: Vector2) -> String:
	if d.length() < 1.0:
		return "here"
	var a := fposmod(rad_to_deg(atan2(d.x, -d.y)), 360.0)
	var dirs: Array[String] = ["north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west"]
	return dirs[int(round(a / 45.0)) % 8]


## "120 m north-east" (or "here" within 8 m).
static func where_text(from: Vector3, to: Vector3) -> String:
	var d := Vector2(to.x - from.x, to.z - from.z)
	if d.length() < 8.0:
		return "right here"
	var m := d.length()
	var dist := ("%d m" % int(round(m / 10.0) * 10.0)) if m < 1000.0 else ("%.1f km" % (m / 1000.0))
	return "%s %s" % [dist, compass(d)]
