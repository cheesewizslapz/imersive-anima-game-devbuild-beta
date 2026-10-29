extends Node
## Class XP and level (first-playable S1, 2026-10-29). Cut down from v4.3 adventure_skills.gd (class track only).
## Data: res://data/campaign/xp_curves.json (track "class": cumulative XP per level) and class_level_book.json
## (per class and level: base_max_health, base_attack_rating, resource_max, signature_ids, available_tree_node_ids,
## point_grant). Both are verified copies of canon data/*.csv (see journal 2026-10-29-first-playable-overnight).
## XP is only added by receipt: a receipt key counts once, ever, and no multiplier applies.
## Warrior (CL01) at L10: HP 316, AR 48 (canon class_level_book.csv:2-11). Resolve is the Warrior resource, 0/100.
## Nothing here is drawn; the HUD (S4) reads it.

signal class_xp_gained(amount: int, receipt: String)
signal class_level_up(level: int)

const XP_CURVES := "res://data/campaign/xp_curves.json"
const LEVEL_BOOK := "res://data/campaign/class_level_book.json"
const DEFAULT_CLASS := "CL01"

var class_id: String = DEFAULT_CLASS
var xp: int = 0
var receipts: Dictionary = {}       ## receipt key -> amount paid
var resource: int = 0               ## Resolve for the Warrior; starts empty (canon 0/100)
var curve: PackedInt64Array = PackedInt64Array()   ## [L] = cumulative XP to be level L (index 0 unused)
var book: Dictionary = {}           ## class_id -> Array of rows indexed by level-1


func _init() -> void:
	name = "ClassProgress"
	_load()


func setup(_pilot: Node = null) -> void:
	pass


static func _json(path: String) -> Variant:
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(path)) != OK:
		push_error("ClassProgress: cannot parse " + path)
		return []
	return j.data


func _load() -> void:
	var rows: Array = []
	for r: Variant in _json(XP_CURVES):
		if r is Dictionary and str((r as Dictionary).get("track", "")) == "class":
			rows.append(r)
	curve.resize(rows.size() + 1)
	curve[0] = 0
	for r: Dictionary in rows:
		var lv := int(r["level"])
		if lv >= 1 and lv < curve.size():
			curve[lv] = int(r["cumulative_xp"])
	for r: Variant in _json(LEVEL_BOOK):
		var d: Dictionary = r
		var c := str(d.get("class_id", ""))
		if not book.has(c):
			book[c] = []
		(book[c] as Array).append(d)
	for c: String in book.keys():
		(book[c] as Array).sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["level"]) < int(b["level"]))


func cap() -> int:
	return curve.size() - 1


func xp_for_level(lv: int) -> int:
	return int(curve[clampi(lv, 1, cap())])


func level_for_xp(amount: int) -> int:
	var lv := 1
	for l: int in range(1, curve.size()):
		if amount >= curve[l]:
			lv = l
	return lv


func level() -> int:
	return level_for_xp(xp)


func xp_to_next() -> int:
	var lv := level()
	return 0 if lv >= cap() else xp_for_level(lv + 1) - xp


## Adds class XP once per receipt. Returns what was added (0 for a repeat receipt or a non-positive amount).
func add_xp(amount: int, receipt: String) -> int:
	if amount <= 0 or receipt == "" or receipts.has(receipt):
		return 0
	var before := level()
	receipts[receipt] = amount
	xp = mini(xp + amount, xp_for_level(cap()))
	class_xp_gained.emit(amount, receipt)
	for lv: int in range(before + 1, level() + 1):
		class_level_up.emit(lv)
	return amount


func row(lv: int = -1) -> Dictionary:
	var rows: Array = book.get(class_id, [])
	if rows.is_empty():
		return {}
	return rows[clampi((level() if lv < 0 else lv) - 1, 0, rows.size() - 1)]


func max_health(lv: int = -1) -> int:
	return int(row(lv).get("base_max_health", 0))


func attack_rating(lv: int = -1) -> int:
	return int(row(lv).get("base_attack_rating", 0))


func resource_max(lv: int = -1) -> int:
	return int(row(lv).get("resource_max", 0))


func add_resource(amount: int) -> int:
	resource = clampi(resource + amount, 0, resource_max())
	return resource


## Signature abilities learned by level (cumulative signature_ids up to lv).
func signatures(lv: int = -1) -> Array[String]:
	return _cumulative("signature_ids", lv)


## Tree nodes that are available to buy by level (still need a spent point: canon rule column).
func tree_nodes(lv: int = -1) -> Array[String]:
	return _cumulative("available_tree_node_ids", lv)


## Gear the class becomes eligible for by level (still needs acquisition: canon rule column).
func gear(lv: int = -1) -> Array[String]:
	return _cumulative("new_gear_ids", lv)


## Points earned by level (canon points_earned).
func points(lv: int = -1) -> int:
	return int(row(lv).get("points_earned", 0))


func _cumulative(field: String, lv: int) -> Array[String]:
	var out: Array[String] = []
	var top := level() if lv < 0 else lv
	for l: int in range(1, top + 1):
		for id: Variant in row(l).get(field, []):
			out.append(str(id))
	return out


func to_dict() -> Dictionary:
	return {"class_id": class_id, "xp": xp, "level": level(), "resource": resource, "receipts": receipts.duplicate(true)}


func from_dict(d: Dictionary) -> void:
	class_id = str(d.get("class_id", DEFAULT_CLASS))
	xp = maxi(int(d.get("xp", 0)), 0)
	resource = maxi(int(d.get("resource", 0)), 0)
	receipts = {}
	var r: Variant = d.get("receipts", {})
	if r is Dictionary:
		for k: Variant in r:
			receipts[str(k)] = int(r[k])
