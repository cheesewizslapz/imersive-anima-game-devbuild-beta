extends RefCounted
## Old body ids that now point at another body (merge v3.4, Oct 12, 2026). The card-painted Korvax and Gorran replaced
## the first two bodies; a roster entry or a save that names an old body wears the new one when it loads. The table is
## data: "aliases" in data/characters/index.json. Retired records stay on disk with status "retired" and are hidden
## from the picker grid, K cycling and the start screen.

const INDEX := "res://data/characters/index.json"

static var _table: Dictionary = {}
static var _read: bool = false


static func table() -> Dictionary:
	if not _read:
		_read = true
		_table = {}
		if FileAccess.file_exists(INDEX):
			var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(INDEX))
			if v is Dictionary and (v as Dictionary).get("aliases") is Dictionary:
				for k: Variant in (v as Dictionary)["aliases"]:
					_table[str(k)] = str((v as Dictionary)["aliases"][k])
	return _table


## The body to wear for an id: its alias when it has one (followed at most 4 steps), else the id itself.
static func resolve(id: String) -> String:
	var t := table()
	var out := id
	for _i in 4:
		if not t.has(out):
			break
		out = str(t[out])
	return out
