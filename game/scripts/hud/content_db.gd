extends Node
## The HUD's content list (hud-build, Oct 14, 2026). Autoload "UiContent". The "menu" in the restaurant picture:
## every spell, item and aura the HUD can show is one small JSON file, found by its folder:
##   res://data/hud/spells/*.json   res://data/hud/items/*.json   res://data/hud/auras/*.json
##   user://content/spells|items|auras/*.json   (extra content added at run time: the proof test writes here)
## plus the game's own abilities (res://data/abilities/abilities.json), read as spells with source "game".
## The HUD looks things up by id only, so a new data file shows on the bar, the tooltip and the cooldown with no
## code change. A file that is not valid JSON, or has no "id", is skipped and listed in `problems`.

signal reloaded

const KINDS: Array[String] = ["spells", "items", "auras"]
var roots: Array[String] = ["res://data/hud", "user://content"]   ## tests swap the second for their own folder
const GAME_ABILITIES := "res://data/abilities/abilities.json"

var defs: Dictionary = {"spells": {}, "items": {}, "auras": {}}
var problems: Array[String] = []
var _icons: Dictionary = {}


func _ready() -> void:
	reload()


func reload() -> void:
	defs = {"spells": {}, "items": {}, "auras": {}}
	problems.clear()
	_read_game_abilities()
	for root: String in roots:
		for kind: String in KINDS:
			_read_dir(root + "/" + kind, kind)
	reloaded.emit()


func _read_dir(dir_path: String, kind: String) -> void:
	var d := DirAccess.open(dir_path)
	if d == null:
		return
	var names: Array[String] = []
	for f: String in d.get_files():
		if f.get_extension().to_lower() == "json":
			names.append(f)
	names.sort()
	for f: String in names:
		var p := dir_path + "/" + f
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
		if not (parsed is Dictionary) or str((parsed as Dictionary).get("id", "")) == "":
			problems.append(p)
			continue
		var def: Dictionary = parsed
		def["source"] = "hud" if dir_path.begins_with("res://") else "added"
		def["file"] = p
		(defs[kind] as Dictionary)[str(def["id"])] = def


func _read_game_abilities() -> void:
	if not FileAccess.file_exists(GAME_ABILITIES):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(GAME_ABILITIES))
	if not (parsed is Dictionary):
		return
	var list: Array = (parsed as Dictionary).get("abilities", [])
	for a: Variant in list:
		if not (a is Dictionary):
			continue
		var ab: Dictionary = a
		var does: Dictionary = ab.get("does", {})
		var rng := str(ab.get("range", ""))
		var spell := {
			"id": str(ab.get("id", "")), "name": str(ab.get("name", "")), "icon": str(ab.get("icon", "")),
			"school": str(ab.get("skill", "")), "cast_time": 0.0, "cooldown": float(ab.get("cooldown_s", 0.0)),
			"gcd": false, "cost": {}, "range_text": {"melee": "Melee", "projectile": "Any distance", "reach": "Within reach", "self": "Self"}.get(rng, ""),
			"tooltip": "Coming in a later update." if str(does.get("kind", "")) == "later" else "",
			"values": {}, "source": "game", "file": GAME_ABILITIES, "unlock_level": int(ab.get("unlock_level", 1)),
		}
		if str(spell["id"]) != "":
			(defs["spells"] as Dictionary)[str(spell["id"])] = spell


func get_def(kind: String, id: String) -> Dictionary:
	var k := _kind(kind)
	if not defs.has(k):
		return {}
	return (defs[k] as Dictionary).get(id, {})


func has_def(kind: String, id: String) -> bool:
	return not get_def(kind, id).is_empty()


func ids(kind: String, source: String = "") -> Array[String]:
	var out: Array[String] = []
	var k := _kind(kind)
	if not defs.has(k):
		return out
	for id: String in (defs[k] as Dictionary).keys():
		if source == "" or str(((defs[k] as Dictionary)[id] as Dictionary).get("source", "")) == source:
			out.append(id)
	out.sort()
	return out


## "spell" / "item" / "aura" (a bar slot's type) or the folder names both work.
func _kind(kind: String) -> String:
	return kind if kind.ends_with("s") else kind + "s"


## The icon of a spell, item or aura (cached); null when the file is missing (the button then shows a letter).
func icon(kind: String, id: String) -> Texture2D:
	var path := str(get_def(kind, id).get("icon", ""))
	if path == "":
		return null
	if _icons.has(path):
		return _icons[path]
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = load(path) as Texture2D
	elif FileAccess.file_exists(path):
		var img := Image.load_from_file(ProjectSettings.globalize_path(path))
		if img:
			tex = ImageTexture.create_from_image(img)
	_icons[path] = tex
	return tex


## A tooltip template filled from the def's "values": "for {damage} damage" -> "for 28-34 damage".
func fill_text(def: Dictionary) -> String:
	var text := str(def.get("tooltip", def.get("desc", "")))
	var vals: Dictionary = def.get("values", {})
	for k: String in vals.keys():
		text = text.replace("{" + k + "}", str(vals[k]))
	return text
